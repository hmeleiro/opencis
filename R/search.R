#' Search the CIS catalogue with the compatibility interface
#'
#' Searches for studies, questions or series in the CIS catalogue. Ordinary
#' study queries use the public API and return up to 100 results per page.
#' For new scripts, use [cis_search_surveys()], [cis_search_questions()] or
#' [cis_search_series()].
#'
#' @param start Integer. The starting page for the search results. Default is 1, iterate to get more results.
#' @param q A single character string containing a simple search or an advanced
#'   Lucene query. Advanced queries must start with `*`; pass them as plain text
#'   because URL encoding is handled by the package. Default is an empty string.
#' @param from Date or NULL. The start date for filtering results. Default is NULL. The date format must be "YYYY-MM-DD".
#' @param to Date or NULL. The end date for filtering results. Default is NULL. The date format must be "YYYY-MM-DD".
#' @param sort String. The sorting order for the results ("publishDate-", "publishDate+", "relevance").
#' Default is "relevance".
#' @param catalogo String. The catalog type ("estudio", "pregunta", "serie"). Default is "estudio".
#' @param ... Additional parameters (not used).
#'
#' @return A data.frame with the search results.
#'
#' @details
#' The CIS catalog supports advanced Lucene queries when `q` starts with `*`.
#' These queries can use Boolean operators, exact phrases, exclusions, ranges,
#' term boosting, and field-specific searches. For example,
#' `*surveyCode:(2610 OR 2829 OR 2956)` searches for several study codes and
#' `*title_es_ES:(+barometro +2024 -sanitario)` combines required and excluded
#' title terms.
#'
#' Advanced queries are interpreted by the CIS server. Invalid syntax may
#' return no results, and relevance ordering can differ from a simple search.
#' For ordinary study queries, `from` and `to` are inclusive study dates.
#' `publishDate-` and `publishDate+` order by catalogue publication date.
#' Advanced catalogue queries, question and series searches, and requests
#' with nonstandard sort values use the HTML catalogue. The old question
#' parser expects the date and URL from the website's result card. The
#' public API's question record has no corresponding date or URL column.
#' Catalog fields and examples are documented at
#' <https://www.cis.es/es/estudios/catalogo>.
#' For the public API's search fields, filters and facet counts, see
#' [cis_search_surveys()], [cis_search_questions()] and [cis_search_series()].
#'
#' @export
#'
#' @example R/examples/search_cis.R
search_cis <- function(
  start = 1,
  q = "",
  from = NULL, # Date o NULL
  to = NULL, # Date o NULL
  sort = "relevance",
  catalogo = "estudio",
  ...
) {
  api_sorts <- c(`publishDate-` = "datePublished:desc", `publishDate+` = "datePublished:asc")
  if (identical(catalogo, "estudio") && is.character(q) && length(q) == 1L &&
      !is.na(q) && !startsWith(q, "*") && length(sort) == 1L &&
      sort %in% c("relevance", names(api_sorts))) {
    api_sort <- if (sort == "relevance") NULL else unname(api_sorts[sort])
    return(cis_search_study_compat(start, q, from, to, api_sort))
  }

  args <- as.list(environment(), all = TRUE)
  url <- do.call(cis_catalog_url_date, args)

  resp <- cis_get(url, required = FALSE, context = "searching CIS catalog")

  if (is.null(resp)) {
    return(NULL)
  }

  if (status_code(resp) == 200) {
    if (catalogo == "estudio") {
      out <- parse_study(resp)
    } else if (catalogo == "pregunta") {
      out <- parse_question(resp)
    } else if (catalogo == "serie") {
      out <- parse_serie(resp)
    } else {
      stop("Invalid catalogo value. Must be 'estudio', 'pregunta' or 'serie'.")
    }
  } else {
    return(NULL)
  }

  return(out)
}

# Successful HTTP responses are cached by cis_get(). Do not memoise NULL failures.

cis_search_study_compat <- function(start, q, from, to, sort) {
  filters <- character()
  if (!is.null(from)) {
    filters <- sprintf("dateBdeCreated ge %s", format(as.Date(from), "%Y-%m-%d"))
  }
  if (!is.null(to)) {
    filters <- c(filters, sprintf("dateBdeCreated lt %s", format(as.Date(to) + 1, "%Y-%m-%d")))
  }
  result <- tryCatch(
    cis_search_surveys(
      search = if (nzchar(q)) q,
      filter = if (length(filters)) paste(filters, collapse = " and "),
      sort = sort, page = start, page_size = 100L,
      fields = c("code", "title", "dateBdeCreated", "surveyURL")
    ),
    opencis_api_error = function(e) {
      warning(conditionMessage(e), call. = FALSE)
      NULL
    }
  )
  if (is.null(result)) return(NULL)
  data <- result$results
  out <- tibble(study = data$code, date = as.Date(data$date_bde_created, tz = "UTC"),
                title = data$title, url = data$survey_url)
  attr(out, "last_page") <- result$pagination$last_page
  out
}

#' Parse CIS study search results
#'
#' @param resp The HTTP response object from the CIS search.
#'
#' @return A tibble with the parsed studies information.
#'
#' @keywords internal
parse_study <- function(resp) {
  html <- content(resp, "parsed")
  a <-
    html %>%
    html_elements(".card-content") %>%
    html_element("a")

  titles <- html_attr(a, name = "title")
  urls <- html_attr(a, "href")

  card_info <- html %>%
    html_elements(".card-content") %>%
    html_element(".card-info")

  card_info <-
    map(card_info, function(x) {
      study <- html_elements(x, "li")[1]
      date <- html_elements(x, "li")[2]
      date <- html_text(date)
      date <- as.Date(date, "%d/%m/%Y")
      study <- html_text(study, trim = T)
      study <- gsub("^Estudio\\s+", "", study)
      tibble(study, date)
    }) %>%
    list_rbind()


  out <- tibble(
    title = titles,
    url = urls
  )
  out <- cbind(card_info, out)
  out <- as_tibble(out)
}

#' Parse CIS data series search results
#'
#' @param resp The HTTP response object from the CIS search.
#'
#' @return A tibble with the parsed data series information.
#'
#' @keywords internal
parse_serie <- function(resp) {
  html <- content(resp, "parsed")
  a <-
    html %>%
    html_elements(".card-content") %>%
    html_element("a")

  titles <- html_attr(a, name = "title")
  urls <- html_attr(a, "href")

  card_info <- html %>%
    html_elements(".card-content") %>%
    html_element(".card-info")

  card_info <-
    map(card_info, function(x) {
      serie <- html_elements(x, "li")[1]
      from <- html_elements(x, "li")[2]
      to <- html_elements(x, "li")[3]
      data_points <- html_elements(x, "li")[4]

      from <- html_text(from)
      from <- as.Date(from, "%d/%m/%Y")
      to <- html_text(to)
      to <- as.Date(to, "%d/%m/%Y")
      serie <- html_text(serie)
      serie <- gsub("^Serie\\s+", "", serie)
      data_points <- html_text(data_points)
      data_points <- gsub("Puntos ", "", data_points)
      data_points <- as.numeric(data_points)

      tibble(serie, from, to, data_points)
    }) %>%
    list_rbind()

  out <- tibble(
    title = titles,
    url = urls
  )
  out <- cbind(card_info, out)
  out <- as_tibble(out)
}


#' Parse CIS question search results
#'
#' @param resp The HTTP response object from the CIS search.
#'
#' @return A tibble with the parsed data series information.
#'
#' @keywords internal
parse_question <- function(resp) {
  html <- content(resp, "parsed")

  card_content <-
    html %>%
    html_elements(".card-content")

  a <- card_content %>%
    html_element("a")

  titles <- html_attr(a, name = "title")
  urls <- html_attr(a, "href")

  card_info <- html %>%
    html_elements(".card-content") %>%
    html_element(".card-info")

  card_info <-
    map(card_info, function(x) {
      question <- html_elements(x, "li")[1]
      date <- html_elements(x, "li")[2]
      date <- html_text(date)
      date <- as.Date(date, "%d/%m/%Y")
      question <- html_text(question)
      question <- gsub("^Pregunta\\s+", "", question)
      tibble(question, date)
    }) %>%
    list_rbind()

  out <- tibble(
    title = titles,
    url = urls
  )
  out <- cbind(card_info, out)
  out <- as_tibble(out)
}


#' Get the URL of a CIS study
#'
#' Retrieves the URL of a specific CIS study using its study ID.
#'
#' @param study_code A string with the study ID.
#' @param detail Study detail already retrieved from the public API, when available.
#'
#' @return A string with the URL of the study, or NULL if not found.
#'
#' @keywords internal
get_study_url <- function(study_code, detail = cis_study_detail(study_code)) {
  url <- detail$survey_url
  if (length(url) == 1L && !is.na(url) && nzchar(url)) return(url)
  url <- cis_catalog_url_date(q = study_code)
  resp <- cis_get(url, context = "searching CIS catalogue")
  studies <- if (!is.null(resp)) parse_study(resp)

  if (is.null(studies)) {
    message("Could not retrieve study index.")
    return(NULL)
  }

  if (nrow(studies) == 0) {
    message("No study found.")
    return(NULL)
  }


  match_study <- studies[studies$study == study_code, ]

  if (nrow(match_study) > 1) {
    message("More than one study found. Returning the first one.")
    return(match_study$url[1])
  }

  if (nrow(match_study) == 0) {
    message("No study found.")
    return(NULL)
  }

  return(match_study$url)
}


#' Build CIS catalog URL with date range
#'
#' Constructs a URL for querying the CIS catalog with optional date range filters.
#'
#' @param start Integer. The starting page for the search results. Default is 1, iterate to get more results.
#' @param q A single character string containing a simple search or an advanced
#'   Lucene query. Advanced queries must start with `*`; pass them as plain text
#'   because URL encoding is handled by the package. Default is an empty string.
#' @param from Date or NULL. The start date for filtering results. Default is NULL
#' @param to Date or NULL. The end date for filtering results. Default is NULL.
#' @param sort String. The sorting order for the results ("publishDate-", "publishDate+", "relevance").
#' Default is "relevance".
#' @param catalogo String. The catalog type ("estudio", "pregunta", "serie"). Default is "estudio".
#' @param ... Additional parameters (not used).
#'
#' @return A string representing the constructed URL.
#'
#' @keywords internal
cis_catalog_url_date <- function(
  start = 1,
  q = "",
  from = NULL, # Date o NULL
  to = NULL, # Date o NULL
  sort = "relevance",
  catalogo = "estudio",
  ...
) {
  if (sort == "relevance") {
    sort <- ""
  }

  base <- "https://www.cis.es/es/estudios/catalogo"

  # Construir from / fromDate
  if (!is.null(from)) {
    from <- as.Date(from)
    stopifnot(inherits(from, "Date"))
    from_str <- format(from, "%Y-%m-%d")
    from_range <- sprintf("[%s000000 now]", format(from, "%Y%m%d"))
    fromDate_val <- from_str
  } else {
    from_range <- ""
    fromDate_val <- ""
  }

  # Construir to / toDate
  if (!is.null(to)) {
    to <- as.Date(to)
    stopifnot(inherits(to, "Date"))
    to_str <- format(to, "%Y-%m-%d")
    # Aquí puedes ajustar la lógica según cómo quieras el rango.
    # Ejemplo: desde hace 100 años hasta 'to' a las 23:59:59
    to_range <- sprintf("[now-100y %s235959]", format(to, "%Y%m%d"))
    toDate_val <- to_str
  } else {
    # Sin límite explícito: mismo comportamiento raro/flexible que usan ellos
    to_range <- "[now-100y ]"
    toDate_val <- ""
  }

  params <- list(
    start     = start,
    q         = q,
    fromDate  = fromDate_val,
    from      = from_range,
    toDate    = toDate_val,
    to        = to_range,
    sort      = sort,
    catalogo  = catalogo
  )

  modify_url(base, query = params)
}


#' Paginate the CIS catalogue with the compatibility interface
#'
#' Calls \code{\link{search_cis}} repeatedly, incrementing the page index until
#' no more results are returned, and returns all results in a single tibble.
#' Each page uses the same source as [search_cis()]. For new scripts use
#' `all_pages = TRUE` with the [public API search functions][cis_search_surveys].
#'
#' @param q A single character string containing a simple search or an advanced
#'   Lucene query. Advanced queries must start with `*`; pass them as plain text
#'   because URL encoding is handled by the package. Default is an empty string.
#' @param from Date or NULL. The start date for filtering results. Default is NULL.
#'   The date format must be "YYYY-MM-DD".
#' @param to Date or NULL. The end date for filtering results. Default is NULL.
#'   The date format must be "YYYY-MM-DD".
#' @param sort String. The sorting order for the results
#'   (\code{"publishDate-"}, \code{"publishDate+"}, \code{"relevance"}).
#'   Default is \code{"relevance"}.
#' @param catalogo String. The catalog type (\code{"estudio"}, \code{"pregunta"},
#'   \code{"serie"}). Default is \code{"estudio"}.
#' @param ... Additional parameters passed to \code{\link{search_cis}}.
#' @param start Integer. First page to retrieve, default 1. Use the returned
#'   \code{next_page} attribute to resume an interrupted search with the same filters.
#'
#' @return A tibble with search results and a logical \code{complete} attribute.
#'   On HTTP failure, warns and returns the collected rows with
#'   \code{complete = FALSE} and a \code{next_page} attribute for resuming.
#' @details Network requests are spaced by at least one second per origin
#'   within the R session. Configure this with \code{options(opencis.request_interval = 2)}
#'   (seconds). HTTP 429 responses are retried up to five times, respecting
#'   \code{Retry-After} or using exponential backoff with jitter (up to 60 seconds).
#'   Set \code{options(opencis.max_retries = 8)} to change the retry limit; zero
#'   disables retries. Cached responses do not wait or use the network.
#'   Resuming retrieves only the remaining pages; combine them with the saved rows.
#'   Page positions may change if the remote catalog changes between calls.
#'
#'   Advanced Lucene queries supported by [search_cis()] can also be supplied
#'   through `q`; the same expression is retained across every requested page.
#'
#' @export
#'
#' @example R/examples/search_all_cis.R
search_all_cis <- function(
  q = "",
  from = NULL,
  to = NULL,
  sort = "relevance",
  catalogo = "estudio",
  ...,
  start = 1
) {
  if (!is.numeric(start) || length(start) != 1 || !is.finite(start) ||
    start < 1 || start != floor(start)) {
    stop("'start' must be a positive integer.", call. = FALSE)
  }
  all_results <- list()
  page <- start
  complete <- TRUE

  repeat {
    results <- search_cis(
      start    = page,
      q        = q,
      from     = from,
      to       = to,
      sort     = sort,
      catalogo = catalogo,
      ...
    )

    if (is.null(results)) {
      complete <- FALSE
      warning(sprintf(
        "Incomplete CIS search: page %s failed. Resume with start = %s and the same filters.",
        page, page
      ), call. = FALSE)
      break
    }
    if (nrow(results) == 0) break

    all_results[[length(all_results) + 1L]] <- results
    last_page <- attr(results, "last_page", exact = TRUE)
    if (!is.null(last_page) && page >= last_page) break
    page <- page + 1
  }

  out <- if (length(all_results) == 0) tibble() else list_rbind(all_results)
  attr(out, "last_page") <- NULL
  attr(out, "complete") <- complete
  if (!complete) attr(out, "next_page") <- page
  out
}


#' Get metadata of a CIS study
#'
#' Retrieves the technical metadata of a CIS study,
#' including study dates, type, country, author, and thematic indices.
#' Uses the public API where the catalogue fields reproduce this output.
#' Otherwise reads the study's HTML page, for example to preserve the site's
#' formatting for publication references. Use [cis_get_survey()] for catalogue
#' fields and [cis_get_survey_metadata()] for structured questionnaires,
#' variables and samples from the linked data service.
#'
#' @param study_code A string with the study code.
#'
#' @return A tibble with two columns: \code{field} and \code{value}.
#'
#' @export
#'
#' @example R/examples/get_metadata.R
get_metadata <- function(study_code) {
  detail <- cis_study_detail(study_code)
  metadata <- cis_metadata_from_api(detail)
  if (!is.null(metadata)) return(metadata)

  url <- get_study_url(study_code, detail)
  if (is.null(url)) {
    stop("Could not locate the public page for CIS study '", study_code, "'.", call. = FALSE)
  }
  url <- sub("^https://www\\.cis\\.es/estudios/", "https://www.cis.es/es/estudios/", url)
  resp <- cis_get(url, required = TRUE, context = "retrieving study metadata")
  html <- content(resp, "parsed")
  cis_metadata_from_html(html)
}

cis_metadata_from_api <- function(detail) {
  if (is.null(detail)) return(NULL)
  dates <- c(as.Date(detail$date_bde_created, tz = "UTC"), detail$date_preview,
             detail$date_published)
  study_fields <- c(detail$code, detail$methodology, detail$country)
  authors <- detail$authors[[1L]]
  orders <- detail$orders[[1L]]
  collections <- detail$collections[[1L]]
  subjects <- detail$subject_indexes[[1L]]
  # In the HTML, publication references and empty fields have their own formatting.
  if (anyNA(dates) || anyNA(study_fields) || any(!nzchar(study_fields)) ||
      length(authors) != 1L || length(orders) != 1L || !length(collections) ||
      !length(subjects) || length(detail$publications[[1L]]) ||
      anyNA(c(authors, orders, collections, subjects)) ||
      any(grepl("sin colecci", collections, ignore.case = TRUE))) {
    return(NULL)
  }
  tibble(
    field = c("Fecha de estudio", "Fecha de avance", "Fecha de publicaci\u00f3n",
              "C\u00f3digo", "Tipo de estudio", "Pa\u00eds", "Autor", "Encargo",
              "Colecciones", "\u00cdndices tem\u00e1ticos", "Publicaci\u00f3n"),
    value = c(format(dates, "%d/%m/%Y"), study_fields, authors, orders,
              sprintf("Ver (%s)", length(collections)), paste(subjects, collapse = "; "), "-")
  )
}

cis_metadata_from_html <- function(html) {
  # --- Date fields (.jdt-study-dates__item) ---
  date_labels <- trimws(html_text(html_elements(html, ".jdt-study-dates__label")))
  date_values <- trimws(html_text(html_elements(html, ".jdt-study-dates__date")))

  # --- Info items: each .last-container has a bold label + plain value ---
  info_items <- html_elements(html, ".jdt-detalle .last-container")
  info_labels <- character(0)
  info_values <- character(0)

  for (item in info_items) {
    ps <- html_elements(item, "p")
    if (length(ps) < 2) next
    label <- trimws(html_text(ps[[1]]))
    # For items with a list (e.g. "Indices tematicos"), prefer the list text
    lis <- html_elements(item, "li")
    if (length(lis) > 0) {
      value <- paste(trimws(html_text(lis)), collapse = "; ")
    } else {
      value <- trimws(html_text(ps[[2]]))
    }
    info_labels <- c(info_labels, label)
    info_values <- c(info_values, value)
  }

  tibble(
    field = c(date_labels, info_labels),
    value = c(date_values, info_values)
  )
}
