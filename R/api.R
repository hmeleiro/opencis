cis_api_base <- "https://www.cis.es/o/opendata/v1.0"

cis_api_languages <- c("es-ES", "en-US", "fr-FR", "ca-ES", "eu-ES", "gl-ES")

cis_api_vocabularies <- c(
  "surveyType", "interviewType", "scope", "universe", "subjectIndex",
  "collections", "order", "sex", "descriptors", "series"
)

cis_api_error <- function(message, status = NA_integer_) {
  stop(structure(
    list(message = message, call = NULL, status = status),
    class = c("opencis_api_error", "error", "condition")
  ))
}

cis_api_send <- function(method, url, language, body) {
  headers <- httr::add_headers(Accept = "application/json", `Accept-Language` = language)
  if (method == "GET") {
    return(httr::GET(url, headers, httr::timeout(cis_request_timeout())))
  }
  httr::POST(url, headers, httr::content_type_json(),
             httr::timeout(cis_request_timeout()), body = charToRaw(body))
}

cis_api_request <- function(url, language, query = NULL, body = NULL) {
  if (!is.character(language) || length(language) != 1L ||
      !language %in% cis_api_languages) {
    stop("'language' must be one of: ", paste(cis_api_languages, collapse = ", "),
         call. = FALSE)
  }
  if (length(query)) url <- httr::modify_url(url, query = query)
  method <- if (is.null(body)) "GET" else "POST"
  payload <- if (is.null(body)) "" else as.character(jsonlite::toJSON(body, auto_unbox = TRUE))
  key <- paste("opencis-json", method, url, language, payload, sep = "\n")
  response <- cis_cache_get_response(url, key = key)
  cached <- !is.null(response)
  if (!cached) {
    response <- tryCatch(
      cis_request_with_retry(url, function() cis_api_send(method, url, language, payload)),
      error = function(e) cis_api_error(sprintf(
        "CIS API request failed for '%s': %s", url, conditionMessage(e)
      ))
    )
  }

  status <- httr::status_code(response)
  mime <- httr::headers(response)[["content-type"]]
  data <- if (length(mime) == 1L && grepl("json", mime, ignore.case = TRUE)) {
    tryCatch(jsonlite::fromJSON(httr::content(response, as = "text", encoding = "UTF-8"),
                               simplifyVector = FALSE),
             error = function(e) NULL)
  }
  if (status < 200L || status >= 300L) {
    detail <- if (is.list(data)) c(data$error, data$title, data$status)[1L]
    detail <- if (length(detail) && !is.na(detail)) paste0(" (", detail, ")") else ""
    cis_api_error(sprintf("CIS API returned HTTP %s%s for '%s'.", status, detail, url), status)
  }
  if (!is.list(data) || is.null(names(data))) {
    cis_api_error(sprintf("Expected a JSON object from the CIS API at '%s'.", url))
  }
  if (!cached) cis_cache_set_response(url, response, key = key, method = method)
  data
}

cis_api_code <- function(code) {
  if ((!is.character(code) && !is.numeric(code)) || length(code) != 1L ||
      is.na(code) || !nzchar(trimws(code))) {
    stop("'code' must be a non-empty CIS code.", call. = FALSE)
  }
  if (is.numeric(code) && (!is.finite(code) || code != floor(code) || code < 0)) {
    stop("Numeric CIS codes must be non-negative integers.", call. = FALSE)
  }
  if (is.numeric(code)) return(format(code, scientific = FALSE, trim = TRUE))
  trimws(code)
}

cis_api_text <- function(value, name, scalar = FALSE) {
  if (is.null(value)) return(NULL)
  if (!is.character(value) || anyNA(value) || (scalar && length(value) != 1L)) {
    stop("'", name, "' must contain character values.", call. = FALSE)
  }
  value
}

cis_api_nested <- function(resource, nested_fields) {
  allowed <- switch(resource,
    surveys = c("taxonomies", "questions", "documents", "series", "all"),
    questions = c("taxonomies", "survey"),
    series = c("taxonomies", "surveys")
  )
  nested_fields <- cis_api_text(nested_fields, "nested_fields")
  if (any(!nested_fields %in% allowed)) {
    stop("Invalid 'nested_fields' for ", resource, ". Use: ",
         paste(allowed, collapse = ", "), call. = FALSE)
  }
  nested_fields
}

cis_api_get <- function(resource, code, fields, restrict_fields, nested_fields, language) {
  code <- cis_api_code(code)
  fields <- cis_api_text(fields, "fields")
  restrict_fields <- cis_api_text(restrict_fields, "restrict_fields")
  nested_fields <- cis_api_nested(resource, nested_fields)
  if (code %in% c(".", "..")) stop("Invalid CIS code.", call. = FALSE)
  path <- paste0(cis_api_base, "/", resource, "/", utils::URLencode(code, reserved = TRUE,
                                                                  repeated = TRUE))
  csv <- function(values) if (length(values)) paste(values, collapse = ",")
  query <- list(fields = csv(fields), restrictFields = csv(restrict_fields),
                nestedFields = csv(nested_fields))
  data <- cis_api_request(path, language, query = Filter(Negate(is.null), query))
  cis_api_table(resource, list(data), fields, restrict_fields, nested_fields)
}

cis_api_page <- function(value, name, limit = .Machine$integer.max) {
  if (!is.numeric(value) || length(value) != 1L || !is.finite(value) ||
      value != floor(value) || value < 1L || value > limit) {
    stop(sprintf("'%s' must be an integer between 1 and %s.", name, limit), call. = FALSE)
  }
  as.integer(value)
}

cis_api_search_page <- function(url, resource, language, body) {
  response <- cis_api_request(url, language, body = body)
  valid_number <- function(value) {
    is.numeric(value) && length(value) == 1L && is.finite(value) &&
      value >= 0 && value == floor(value)
  }
  paging <- response[c("page", "pageSize", "lastPage", "totalCount")]
  if (!all(vapply(paging, valid_number, logical(1))) ||
      response$page != body$page || !is.list(response[[resource]]) ||
      !all(vapply(response[[resource]], is.list, logical(1))) ||
      (!length(response[[resource]]) && response$totalCount > 0 &&
       response$page <= response$lastPage)) {
    cis_api_error("Unexpected pagination or result fields in the CIS API response.")
  }
  response
}

cis_api_search <- function(resource, search, filter, sort, page, page_size,
                           fields, restrict_fields, nested_fields, aggregations,
                           language, all_pages) {
  page <- cis_api_page(page, "page")
  page_size <- cis_api_page(page_size, "page_size", limit = 100L)
  if (!is.logical(all_pages) || length(all_pages) != 1L || is.na(all_pages)) {
    stop("'all_pages' must be TRUE or FALSE.", call. = FALSE)
  }
  fields <- cis_api_text(fields, "fields")
  restrict_fields <- cis_api_text(restrict_fields, "restrict_fields")
  nested_fields <- cis_api_nested(resource, nested_fields)
  aggregations <- cis_api_text(aggregations, "aggregations")
  body <- list(
    search = cis_api_text(search, "search", scalar = TRUE),
    filter = cis_api_text(filter, "filter", scalar = TRUE),
    sort = cis_api_text(sort, "sort", scalar = TRUE),
    page = page, pageSize = page_size,
    fields = if (length(fields)) as.list(fields),
    restrictFields = if (length(restrict_fields)) as.list(restrict_fields),
    nestedFields = if (length(nested_fields)) as.list(nested_fields),
    aggregations = if (length(aggregations)) as.list(aggregations)
  )
  body <- Filter(Negate(is.null), body)
  url <- paste0(cis_api_base, "/", resource, "/search")
  first <- cis_api_search_page(url, resource, language, body)
  pages <- list(first[[resource]])
  complete <- TRUE
  response <- first
  if (all_pages) {
    body$aggregations <- NULL
    while (body$page < response$lastPage) {
      body$page <- body$page + 1L
      response <- tryCatch(
        cis_api_search_page(url, resource, language, body),
        opencis_api_error = function(e) {
          warning(sprintf("Incomplete CIS API search at page %s: %s",
                          body$page, conditionMessage(e)), call. = FALSE)
          NULL
        }
      )
      if (is.null(response)) {
        complete <- FALSE
        break
      }
      pages[[length(pages) + 1L]] <- response[[resource]]
    }
  }
  next_page <- if (!complete) body$page else if (!all_pages && page < first$lastPage) {
    page + 1L
  } else NA_integer_
  list(
    results = cis_api_table(resource, unlist(pages, recursive = FALSE),
                            fields, restrict_fields, nested_fields),
    pagination = tibble::tibble(
      page = page, page_size = first$pageSize, last_page = first$lastPage,
      total_count = first$totalCount, complete = complete, next_page = next_page
    ),
    aggregations = cis_api_aggregations(first$aggregations)
  )
}

#' Search the public CIS catalogue API
#'
#' @param search Optional Lucene-style text query. Use double quotes within the
#'   query for phrases, `+` for required terms and `-` for excluded terms.
#' @param filter Optional OData-style condition on indexed fields, e.g.
#'   `"code eq '3584'"`. A result must satisfy both `search` and `filter`
#'   when both are supplied.
#' @param sort Optional comma-separated order in `field:asc` or `field:desc`
#'   form. The API uses relevance when this argument is omitted.
#' @param page First page to request (one-based).
#' @param page_size Page size, from 1 to 100.
#' @param fields,restrict_fields Character vectors of public API field names to
#'   keep or exclude. Use the CIS spelling, such as `datePublished`.
#'   For a requested relation, include its name in `fields` as well as
#'   `nested_fields` when you supply an explicit selection.
#' @param nested_fields Character vector of relations to request. Studies
#'   support `taxonomies`, `questions`, `documents`, `series` and `all`.
#'   Questions support `taxonomies` and `survey`. Series support `taxonomies`
#'   and `surveys`.
#' @param aggregations Character vector of vocabulary names for which to count
#'   matching records by category, e.g. `c("surveyType", "scope")`. See
#'   [cis_list_taxonomies()] for the available vocabularies.
#' @param language Language of the CIS response. Defaults to `"es-ES"`.
#'   Other values are `"en-US"`, `"fr-FR"`, `"ca-ES"`, `"eu-ES"` and `"gl-ES"`.
#' @param all_pages Fetch all pages from `page` when `TRUE`.
#'
#' @return A named list of three tibbles.
#'   - `results` contains one row per retrieved record. Columns use
#'     snake_case and relations are list-columns of tibbles.
#'   - `pagination` gives the requested page, page size, last page and
#'     `total_count` across the full query. With `all_pages = TRUE`, the
#'     function warns if a later page fails, returns the rows already collected,
#'     and sets `complete = FALSE` and `next_page` to the page to retry.
#'     On a successful single-page request, `complete` is true even when
#'     `next_page` indicates another page is available.
#'   - `aggregations` contains one row per returned vocabulary and category.
#'     `code` identifies the category, `label` names it and `count` counts
#'     matching records assigned to it.
#'
#' @details
#' ## Filters
#'
#' Put public codes in single quotes even when they look numeric. Use
#' unquoted numbers for numeric thresholds. For a full calendar year, use
#' a half-open date interval such as
#' `"datePublished ge 2024-01-01 and datePublished lt 2025-01-01"`.
#' In study searches, `datePublished` is the publication date and
#' `dateBdeCreated` is the Banco de Datos date. Combine comparisons with
#' `and`, `or` and parentheses.
#'
#' A result field can be unavailable for filtering or sorting. For example,
#' the CIS rejects OData filters on `text` for questions and on
#' `dateStart`, `dateEnd` and `points` for series. Use `search`
#' for question wording. Series dates and points can be filtered in R after
#' retrieval. See the usage vignette for the syntax and more examples.
#'
#' ## Facet counts
#'
#' Facets count all records that match `search` and `filter`, regardless of
#' the requested page or number of rows downloaded. With `all_pages = TRUE`,
#' the package requests counts on the first fetch only. A record can belong
#' to several categories, so adding counts can exceed `total_count`.
#' Unknown vocabulary names can be ignored by the CIS.
#'
#' Use the vocabulary name in `aggregations` and the category code in
#' `filter`, such as `"taxonomies eq '1000002'"`. Use parentheses around
#' alternative category conditions joined with `or`. See
#' [cis_get_taxonomy()] to look up valid category codes.
#'
#' @seealso [cis_get_survey()], [cis_list_taxonomies()],
#'   [CIS API reference](https://www.cis.es/o/opendata/docs?lang=es)
#' @examples
#' \dontrun{
#' result <- cis_search_surveys(
#'   filter = "datePublished ge 2024-01-01 and datePublished lt 2025-01-01",
#'   fields = c("code", "title"),
#'   aggregations = c("surveyType", "subjectIndex"),
#'   page_size = 1
#' )
#' result$results
#' result$aggregations
#'
#' cis_search_surveys(filter = "taxonomies eq '1000002'", page_size = 5)
#' cis_search_questions(search = '"estado civil"', page_size = 5)
#' }
#' @export
cis_search_surveys <- function(search = NULL, filter = NULL, sort = NULL, page = 1L,
                               page_size = 20L, fields = NULL, restrict_fields = NULL,
                               nested_fields = NULL, aggregations = NULL,
                               language = "es-ES", all_pages = FALSE) {
  cis_api_search("surveys", search, filter, sort, page, page_size, fields,
                 restrict_fields, nested_fields, aggregations, language, all_pages)
}

#' @rdname cis_search_surveys
#' @export
cis_search_questions <- function(search = NULL, filter = NULL, sort = NULL, page = 1L,
                                 page_size = 20L, fields = NULL, restrict_fields = NULL,
                                 nested_fields = NULL, aggregations = NULL,
                                 language = "es-ES", all_pages = FALSE) {
  cis_api_search("questions", search, filter, sort, page, page_size, fields,
                 restrict_fields, nested_fields, aggregations, language, all_pages)
}

#' @rdname cis_search_surveys
#' @export
cis_search_series <- function(search = NULL, filter = NULL, sort = NULL, page = 1L,
                              page_size = 20L, fields = NULL, restrict_fields = NULL,
                              nested_fields = NULL, aggregations = NULL,
                              language = "es-ES", all_pages = FALSE) {
  cis_api_search("series", search, filter, sort, page, page_size, fields,
                 restrict_fields, nested_fields, aggregations, language, all_pages)
}

#' Look up a CIS study, question or series by public code
#'
#' @param code A public CIS code. Use character strings for question and
#'   series codes, including any slashes, dots, or leading zeros.
#' @inheritParams cis_search_surveys
#' @return A one-row tibble with snake_case column names. Requested relations
#'   appear as list-columns of tibbles. The CIS API can suppress relations
#'   when a field projection excludes them.
#' @seealso [cis_get_survey_metadata()], [cis_get_series_data()]
#' @export
cis_get_survey <- function(code, fields = NULL, restrict_fields = NULL,
                           nested_fields = NULL, language = "es-ES") {
  cis_api_get("surveys", code, fields, restrict_fields, nested_fields, language)
}

#' @rdname cis_get_survey
#' @export
cis_get_question <- function(code, fields = NULL, restrict_fields = NULL,
                             nested_fields = NULL, language = "es-ES") {
  cis_api_get("questions", code, fields, restrict_fields, nested_fields, language)
}

#' @rdname cis_get_survey
#' @export
cis_get_series <- function(code, fields = NULL, restrict_fields = NULL,
                           nested_fields = NULL, language = "es-ES") {
  cis_api_get("series", code, fields, restrict_fields, nested_fields, language)
}

#' List CIS taxonomy vocabularies and categories
#'
#' @param vocabulary Public code from `cis_list_taxonomies()`.
#' @inheritParams cis_search_surveys
#' @return A tibble with one row per vocabulary for `cis_list_taxonomies()`,
#'   or one row per category for `cis_get_taxonomy()`. Category rows contain
#'   vocabulary code and name, category code and name, parent code, and
#'   depth (zero at the root).
#' @export
cis_list_taxonomies <- function(language = "es-ES") {
  data <- cis_api_request(paste0(cis_api_base, "/taxonomies"), language)
  if (!is.list(data$vocabularies)) cis_api_error("CIS API response is missing vocabularies.")
  cis_api_table("vocabularies", data$vocabularies)
}

#' @rdname cis_list_taxonomies
#' @export
cis_get_taxonomy <- function(vocabulary, language = "es-ES") {
  if (length(vocabulary) != 1L || !vocabulary %in% cis_api_vocabularies) {
    stop("'vocabulary' must be a public CIS vocabulary code. See cis_list_taxonomies().",
         call. = FALSE)
  }
  data <- cis_api_request(paste0(cis_api_base, "/taxonomies/", vocabulary), language)
  cis_api_categories(data$categories, data$code, data$name)
}
