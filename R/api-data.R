cis_linked_ficha <- function(url, resource, language) {
  pattern <- paste0("^https://www\\.cis\\.es/ws/v2/api/cis/", resource, "/[0-9]+$")
  if (length(url) != 1L || is.na(url) || !grepl(pattern, url)) {
    cis_api_error("No official data URL is available for this CIS resource.")
  }
  data <- cis_api_request(url, language)
  if (!isTRUE(data$success) || !is.list(data$ficha)) {
    cis_api_error("The linked CIS data service did not return a ficha.")
  }
  data$ficha
}

cis_ficha_table <- function(rows, fields) {
  fields <- union(fields, unique(unlist(lapply(rows, names), use.names = FALSE)))
  columns <- lapply(fields, function(field) {
    values <- lapply(rows, `[[`, field)
    if (any(lengths(values) > 1L) || any(vapply(values, is.list, logical(1)))) {
      return(lapply(values, unlist))
    }
    x <- vapply(values, cis_api_scalar, character(1))
    if (grepl("^fecha", field)) return(as.Date(trimws(x), "%d-%m-%Y"))
    if (startsWith(field, "tiene_")) return(as.logical(x))
    x
  })
  names(columns) <- cis_api_snake_case(fields)
  tibble::as_tibble(columns)
}

#' Get metadata from a study's linked CIS data service
#'
#' @inheritParams cis_get_survey
#' @return A list of tibbles named `study`, `questionnaires`, `questions`,
#'   `variables`, `samples` and `publications`. Questionnaire IDs link
#'   the corresponding questions, variables and samples. This service supplies
#'   metadata. Use [read_cis()] for individual survey responses.
#' @export
cis_get_survey_metadata <- function(code, language = "es-ES") {
  detail <- cis_get_survey(code, fields = c("code", "dataURL"), language = language)
  ficha <- cis_linked_ficha(detail$data_url, "estudio", language)
  if (!is.list(ficha$estudio)) cis_api_error("The CIS ficha is missing study metadata.")
  study_code <- cis_api_scalar(ficha$estudio$codigo)
  collect <- function(field) {
    rows <- lapply(ficha$cuestionarios, function(questionnaire) {
      lapply(questionnaire[[field]], function(record) {
        record$questionnaire_id <- questionnaire$id
        record
      })
    })
    unlist(rows, recursive = FALSE)
  }
  questionnaires <- lapply(ficha$cuestionarios, function(x) {
    x[c("preguntas", "variables")] <- NULL
    names(x)[names(x) == "id"] <- "questionnaire_id"
    x
  })
  samples <- lapply(ficha$muestras, function(x) {
    names(x)[names(x) == "id_cuestionario"] <- "questionnaire_id"
    x
  })
  publications <- vapply(ficha$publicaciones, cis_api_scalar, character(1))
  list(
    study = cis_ficha_table(list(ficha$estudio), c("id", "codigo", "titulo", "fecha")),
    questionnaires = cis_ficha_table(questionnaires, c("questionnaire_id", "numero", "titulo")),
    questions = cis_ficha_table(collect("preguntas"), c("questionnaire_id", "id", "codigo", "titulo")),
    variables = cis_ficha_table(collect("variables"), c("questionnaire_id", "id", "codigo", "titulo")),
    samples = cis_ficha_table(samples, c("questionnaire_id", "id", "numero", "titulo")),
    publications = tibble::tibble(study_code = rep(study_code, length(publications)),
                                  publication = publications)
  )
}

#' Import observations from a CIS time series
#'
#' @inheritParams cis_get_survey
#' @details Supports single-variable series in the CIS linked data service.
#'   A monthly date is represented by the first of the month. The original
#'   date and value are also available. Rows marked `(N)` are sample counts.
#' @return A tibble with one row per measurement and response category.
#' @export
cis_get_series_data <- function(code, language = "es-ES") {
  detail <- cis_get_series(code, fields = c("code", "dataURL"), language = language)
  ficha <- cis_linked_ficha(detail$data_url, "serie", language)
  if (isTRUE(ficha$multiVariable)) {
    cis_api_error("Multi-variable CIS series are not supported by cis_get_series_data().")
  }
  categories <- vapply(ficha$filas, cis_api_scalar, character(1))
  template <- tibble::tibble(
    series_code = character(), measurement = integer(), study = character(),
    study_id = character(), question_id = character(), variable_id = character(),
    question_code = character(), date = as.Date(character()), date_raw = character(),
    category = character(), category_index = integer(), value = numeric(),
    value_raw = character(), is_sample_count = logical()
  )
  rows <- lapply(seq_along(ficha$serie_temporal), function(i) {
    point <- ficha$serie_temporal[[i]]
    values <- vapply(point$datos, cis_api_scalar, character(1))
    if (length(values) != length(categories)) {
      cis_api_error(sprintf("CIS series '%s' has mismatched categories and values at measurement %s.",
                            detail$code, i))
    }
    if (!length(categories)) return(template)
    date_raw <- cis_api_scalar(point$fecha)
    date_text <- if (!is.na(date_raw) && grepl("^[0-9]{2}-[0-9]{4}$", date_raw)) {
      paste0("01-", date_raw)
    } else date_raw
    is_count <- grepl("^\\s*\\(N\\)\\s*$", categories, ignore.case = TRUE)
    numbers <- trimws(values)
    numbers[is_count] <- sub("^\\((.*)\\)$", "\\1", numbers[is_count])
    tibble::tibble(
      series_code = detail$code, measurement = i, study = cis_api_scalar(point$estudio),
      study_id = cis_api_scalar(point$idEstudio), question_id = cis_api_scalar(point$idPregunta),
      variable_id = cis_api_scalar(point$idVariable), question_code = cis_api_scalar(point$codigo),
      date = as.Date(date_text, "%d-%m-%Y"), date_raw = date_raw,
      category = categories, category_index = seq_along(categories),
      value = suppressWarnings(as.numeric(sub(",", ".", numbers, fixed = TRUE))),
      value_raw = values, is_sample_count = is_count
    )
  })
  purrr::list_rbind(rows, ptype = template)
}
