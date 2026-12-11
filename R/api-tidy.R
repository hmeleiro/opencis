cis_api_schema <- list(
  surveys = c(
    code = "character", title = "character", summary = "character",
    datePublished = "date", dateBdeCreated = "datetime", datePreview = "date",
    methodology = "character", country = "character", sampleSize = "numeric",
    sampleMinAge = "integer", sampleMaxAge = "integer", surveyURL = "url",
    dataURL = "url", externalURL = "url", score = "numeric",
    authors = "characters", collections = "characters", orders = "characters",
    subjectIndexes = "characters", publications = "characters",
    documents = "documents", questions = "questions", series = "series",
    taxonomies = "taxonomies"
  ),
  questions = c(
    code = "character", title = "character", text = "character", dataURL = "url",
    score = "numeric", survey = "survey", taxonomies = "taxonomies"
  ),
  series = c(
    code = "character", title = "character", summary = "character",
    question = "character", sample = "character", note = "character",
    points = "integer", dateStart = "date", dateEnd = "date", seriesURL = "url",
    dataURL = "url", score = "numeric", stages = "characters",
    surveys = "surveys", taxonomies = "taxonomies"
  ),
  documents = c(
    name = "character", description = "character", downloadURL = "url",
    mimeType = "character", size = "numeric", version = "character",
    createdAt = "datetime", updatedAt = "datetime"
  ),
  vocabularies = c(code = "character", name = "character")
)

cis_api_relations <- c("documents", "questions", "series", "surveys", "survey", "taxonomies")

cis_api_snake_case <- function(x) {
  x <- gsub("([A-Z]+)([A-Z][a-z])", "\\1_\\2", x)
  tolower(gsub("([a-z0-9])([A-Z])", "\\1_\\2", x))
}

cis_api_scalar <- function(value) {
  if (length(value) == 1L && is.atomic(value)) as.character(value) else NA_character_
}

cis_api_column <- function(values, type) {
  if (type %in% cis_api_relations) {
    return(lapply(values, function(value) {
      switch(type,
        survey = cis_api_table("surveys", if (length(value)) list(value) else list()),
        taxonomies = cis_api_assignments(value$categorizations),
        cis_api_table(type, value)
      )
    }))
  }
  if (type == "characters") return(lapply(values, function(x) as.character(unlist(x))))
  if (type == "list") return(values)
  x <- vapply(values, cis_api_scalar, character(1))
  switch(type,
    character = x,
    url = replace(x, x %in% c("", "[]"), NA_character_),
    numeric = suppressWarnings(as.numeric(x)),
    integer = suppressWarnings(as.integer(x)),
    date = as.Date(substr(x, 1L, 10L), format = "%Y-%m-%d"),
    datetime = as.POSIXct(x, format = "%Y-%m-%dT%H:%M:%OS", tz = "UTC")
  )
}

cis_api_table <- function(resource, rows, fields = NULL, restrict_fields = NULL,
                          nested_fields = NULL) {
  schema <- cis_api_schema[[resource]]
  received <- unique(unlist(lapply(rows, names), use.names = FALSE))
  relations <- names(schema)[schema %in% cis_api_relations]
  requested <- if ("all" %in% nested_fields) relations else nested_fields
  # A projection on the server can also omit a requested relation.
  include <- union(setdiff(names(schema), relations), union(requested, received))
  if (length(fields)) include <- intersect(include, fields)
  include <- setdiff(include, restrict_fields)
  if (!length(include)) return(tibble::new_tibble(list(), nrow = length(rows)))
  columns <- lapply(include, function(field) {
    type <- if (field %in% names(schema)) schema[[field]] else "list"
    cis_api_column(lapply(rows, `[[`, field), type)
  })
  names(columns) <- cis_api_snake_case(include)
  tibble::as_tibble(columns)
}

cis_api_category_rows <- function(categories, vocabulary, vocabulary_name, parent, depth) {
  lapply(categories, function(category) {
    code <- cis_api_scalar(category$code)
    parent_code <- if (is.null(category$parentCode)) parent else as.character(category$parentCode)
    row <- tibble::tibble(
      vocabulary = vocabulary, vocabulary_name = vocabulary_name,
      code = code, parent_code = parent_code, name = cis_api_scalar(category$name),
      depth = depth
    )
    c(list(row), unlist(cis_api_category_rows(
      category$categories, vocabulary, vocabulary_name, code, depth + 1L
    ), recursive = FALSE))
  })
}

cis_api_category_template <- function() {
  tibble::tibble(vocabulary = character(), vocabulary_name = character(),
                 code = character(), parent_code = character(), name = character(),
                 depth = integer())
}

cis_api_categories <- function(categories, vocabulary, vocabulary_name = NULL) {
  rows <- cis_api_category_rows(categories, cis_api_scalar(vocabulary),
                                cis_api_scalar(vocabulary_name), NA_character_, 0L)
  purrr::list_rbind(unlist(rows, recursive = FALSE), ptype = cis_api_category_template())
}

cis_api_assignments <- function(categorizations) {
  categories <- lapply(categorizations, function(entry) {
    cis_api_categories(entry$categories, entry$vocabulary)
  })
  purrr::list_rbind(categories, ptype = cis_api_category_template())
}

cis_api_aggregations <- function(aggregations) {
  template <- tibble::tibble(
    vocabulary = character(), vocabulary_label = character(), type = character(),
    code = character(), label = character(), count = numeric()
  )
  result <- lapply(aggregations, function(aggregation) {
    buckets <- aggregation$aggregationBuckets
    if (!length(buckets)) return(template)
    tibble::tibble(
      vocabulary = cis_api_scalar(aggregation$name),
      vocabulary_label = cis_api_scalar(aggregation$label),
      type = cis_api_scalar(aggregation$type),
      code = vapply(buckets, function(x) cis_api_scalar(x$code), character(1)),
      label = vapply(buckets, function(x) cis_api_scalar(x$label), character(1)),
      count = cis_api_column(lapply(buckets, `[[`, "count"), "numeric")
    )
  })
  purrr::list_rbind(result, ptype = template)
}
