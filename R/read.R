#' Import a CIS study
#'
#' Locate a study through the public CIS API, download its public microdata ZIP,
#' and import the SPSS file with its labels and user-defined missing values.
#'
#' @param study_code A string with the study code.
#'
#' @importFrom haven read_sav
#' @importFrom utils unzip
#'
#' @return A data.frame with the study data.
#'
#' @export
#'
#' @example R/examples/read_cis.R
read_cis <- function(study_code) {
  zip_path <- cis_download_study_zip(study_code)
  on.exit(unlink(zip_path))
  read_sav_from_zip(zip_path)
}

read_cis <- memoise::memoise(read_cis)


#' Download and read a CIS study from a given URL
#'
#' @param url A string with the URL of the CIS study page.
#' @param destfile A string with the path where the ZIP file will be saved.
#'   Defaults to a temporary file.
#' @param study_code Optional public study code used to identify its archive.
#'
#' @keywords internal
download_file <- function(url, destfile = tempfile(fileext = ".zip"), study_code = NULL) {
  resp_html <- cis_get(url, required = TRUE, context = "downloading study page")
  html <- content(resp_html, as = "text", encoding = "UTF-8")

  zip_url <- if (is.null(study_code)) find_url(html) else cis_public_zip_url(html, study_code)
  if (length(zip_url) == 0) {
    if (!is.null(study_code)) {
      stop("No public microdata ZIP found for CIS study '", study_code, "'.", call. = FALSE)
    }
    stop("No ZIP URL found on the study page. The page structure may have changed.", call. = FALSE)
  }
  cis_download_zip(zip_url, destfile)
}

cis_study_detail <- function(study_code, nested_fields = NULL) {
  tryCatch(
    cis_get_survey(study_code, nested_fields = nested_fields),
    opencis_api_error = function(e) {
      if (identical(e$status, 404L)) {
        stop("CIS study '", study_code, "' not found.", call. = FALSE)
      }
      NULL
    }
  )
}

cis_public_zip_url <- function(html, study_code) {
  archive <- paste0("MD", study_code, ".zip")
  matches <- function(urls) {
    !is.na(urls) & startsWith(urls, "https://www.cis.es/documents/") &
      vapply(strsplit(urls, "[/?#]"), function(parts) {
        tolower(archive) %in% tolower(parts)
      }, logical(1))
  }
  page <- rvest::read_html(html, encoding = "UTF-8")
  urls <- rvest::html_attr(rvest::html_elements(page, "data-file[url]"), "url")
  public <- unique(urls[matches(urls)])
  if (length(public)) return(public)
  fallback <- find_url(html, allow_uuid = TRUE)
  fallback[matches(fallback)]
}

cis_download_study_zip <- function(study_code, destfile = tempfile(fileext = ".zip"),
                                   detail = cis_study_detail(study_code, "documents")) {
  study_code <- cis_api_code(study_code)
  docs <- detail$documents[[1L]]
  if (!is.null(docs) && nrow(docs) > 0L) {
    archive <- paste0("MD", study_code)
    names <- tolower(sub("\\.zip$", "", docs$name, ignore.case = TRUE))
    direct <- docs$download_url[
      names %in% tolower(archive) &
        docs$mime_type %in% c("application/zip", "application/x-zip-compressed",
                             "application/octet-stream") &
        startsWith(docs$download_url, "https://www.cis.es/documents/")
    ]
    direct <- unique(direct[!is.na(direct)])
    if (length(direct) == 1L) return(cis_download_zip(direct, destfile))
  }
  page <- get_study_url(study_code, detail)
  if (is.null(page)) {
    stop("Could not locate the public page for CIS study '", study_code, "'.", call. = FALSE)
  }
  download_file(page, destfile, study_code)
}

cis_download_zip <- function(url, destfile) {
  if (length(url) != 1L) stop("Found more than one candidate CIS archive.", call. = FALSE)
  temporary <- tempfile(tmpdir = dirname(destfile), fileext = ".zip")
  on.exit(unlink(temporary))
  cis_get(url, write_disk(temporary, overwrite = TRUE), required = TRUE,
          context = "downloading study ZIP")
  files <- tryCatch(utils::unzip(temporary, list = TRUE), warning = function(e) NULL,
                    error = function(e) NULL)
  if (is.null(files) || nrow(files) == 0L) {
    stop("The CIS download is not a readable ZIP archive: ", url, call. = FALSE)
  }
  if (!suppressWarnings(file.rename(temporary, destfile)) &&
      !file.copy(temporary, destfile, overwrite = TRUE)) {
    stop("Could not save the CIS ZIP to '", destfile, "'.", call. = FALSE)
  }
  destfile
}

#' Find CIS study data URL in HTML content
#'
#' Searches for the URL of the CIS study data ZIP file within the provided HTML content.
#'
#' @param html A character string containing the HTML content to search.
#' @param ids An optional vector of two strings representing the numeric subroutes of the URL
#'           (e.g., c("3411", "3411") for "https://www.cis.es/documents/3411/3411/MD3411.zip").
#'           If NULL, the function searches for any valid CIS study data URL.
#' @param allow_uuid A boolean indicating whether to allow UUIDs in the URL.
#'                  Defaults to FALSE.
#'
#' @return A character vector of unique URLs found in the HTML content.
#'
#' @keywords internal
find_url <- function(html,
                     ids = NULL, # subrutas numéricas
                     allow_uuid = FALSE) {
  stopifnot(is.character(html), length(html) == 1)

  base_pat <- if (is.null(ids)) {
    "https://www\\.cis\\.es/documents/\\d+/\\d+/"
  } else {
    sprintf("https://www\\.cis\\.es/documents/%s/%s/", ids[1], ids[2])
  }

  md_part <- "MD\\d+\\.zip"
  uuid_part <- if (allow_uuid) "(?:/[A-Za-z0-9-]+)?" else ""

  pat <- paste0(base_pat, md_part, uuid_part)

  out <- unlist(str_extract_all(html, pat))
  unique(out[!is.na(out) & nzchar(out)])
}


#' Read a SAV file from a ZIP archive
#'
#' Extracts and reads the SPSS (.sav) data file contained in a ZIP archive.
#'
#' @param zip_path A string with the path to the ZIP file.
#'
#' @return A data.frame with the data read from the .sav file.
#'
#' @keywords internal
read_sav_from_zip <- function(zip_path) {
  sav_file <- list_file_paths(zip_path, type = "sav")

  if (nrow(sav_file) == 1) {
    out_dir <- tempfile()
    dir.create(out_dir)
    on.exit(unlink(out_dir, recursive = TRUE))
    sav_path <- unzip(zip_path, files = sav_file$Name, exdir = out_dir, junkpaths = TRUE)

    data <- read_sav(sav_path, user_na = TRUE)
    return(data)
  } else if (nrow(sav_file) > 1) {
    stop("Found more than one sav file in zip file.")
  } else {
    stop("No sav file found.")
  }
}


#' List file paths inside a ZIP archive
#'
#' Returns a data.frame with the files contained in a ZIP archive,
#' optionally filtered by file extension.
#'
#' @param zip_file A string with the path to the ZIP file.
#' @param type A string with the file extension to filter by (e.g. \code{"sav"}, \code{"pdf"}).
#'   If \code{NULL} (default), all files are returned.
#'
#' @return A data.frame with the files in the ZIP archive.
#'
#' @keywords internal
list_file_paths <- function(zip_file, type = NULL) {
  files_in_zip <- unzip(zip_file, list = TRUE)

  if (is.null(type)) {
    return(files_in_zip)
  }

  files_type <- files_in_zip[grepl(sprintf("\\.%s$", type), files_in_zip$Name,
                                   ignore.case = TRUE), ]
  return(files_type)
}


#' Open the questionnaire PDF of a CIS study
#'
#' Opens a PDF document from a CIS study in the default browser.
#'
#' Uses the public API's PDF link when available. CIS study ZIP files
#' typically contain two PDF documents:
#' \itemize{
#'   \item The \strong{questionnaire} (cuestionario): use \code{wanted_file = "cues"}.
#'   \item The \strong{technical sheet} (ficha técnica): use \code{wanted_file = "ft"}.
#' }
#'
#' @param study_code A string with the study code.
#' @param wanted_file A keyword used to match the PDF filename inside the ZIP.
#'   Use \code{"cues"} (default) for the questionnaire or \code{"ft"} for the
#'   technical sheet.
#'
#' @return Called for its side effect of opening the PDF in the browser.
#'   Returns \code{NULL} invisibly.
#'
#' @export
#'
#' @example R/examples/browse_pdf.R
browse_pdf <- function(study_code, wanted_file = "cues") {
  detail <- cis_study_detail(study_code, "documents")
  docs <- detail$documents[[1L]]
  kind <- switch(tolower(wanted_file), cues = "^cues|cuestionario", ft = "^ft|ficha t.cnica")
  if (!is.null(kind) && !is.null(docs)) {
    links <- unique(docs$download_url[
      docs$mime_type %in% "application/pdf" & !is.na(docs$download_url) &
        (grepl(kind, docs$name, ignore.case = TRUE) |
         grepl(kind, docs$description, ignore.case = TRUE))
    ])
    if (length(links) == 1L) {
      browseURL(links)
      return(invisible(NULL))
    }
  }
  zip_path <- cis_download_study_zip(study_code, detail = detail)
  on.exit(unlink(zip_path))

  pdf_files <- list_file_paths(zip_path, "pdf")

  pdf_file <- pdf_files[grepl(wanted_file, pdf_files$Name, ignore.case = TRUE), ]

  if (nrow(pdf_file) == 1) {
    out_dir <- tempdir()
    pdf_path <- unzip(zip_path, files = pdf_file$Name, exdir = out_dir, junkpaths = TRUE)
    browseURL(pdf_path)
  } else if (nrow(pdf_file) > 1) {
    stop(sprintf("Found more than one pdf file in zip file with keyword '%s'.", wanted_file))
  } else {
    stop(sprintf("No pdf file found in zip file with keyword '%s'.", wanted_file))
  }

  invisible(NULL)
}


#' Download a CIS study ZIP file to disk
#'
#' Downloads the data ZIP file for a CIS study to a specified directory,
#' instead of a temporary folder. Useful for projects that need to keep
#' the raw data files.
#' Uses the catalogue API to locate the study and downloads the ZIP directly
#' from the public CIS website.
#'
#' @param study_code A string with the study code.
#' @param destdir A string with the directory where the ZIP file will be saved.
#'   Defaults to the current working directory.
#'
#' @return The path to the saved ZIP file, invisibly.
#'
#' @export
#'
#' @example R/examples/download_study.R
download_study <- function(study_code, destdir = ".") {
  study_code <- cis_api_code(study_code)
  if (!grepl("^[0-9]+$", study_code)) stop("Invalid CIS study code.", call. = FALSE)
  if (!dir.exists(destdir)) {
    stop("Directory does not exist: ", destdir)
  }

  destfile <- file.path(destdir, paste0("MD", study_code, ".zip"))
  path <- cis_download_study_zip(study_code, destfile)

  invisible(normalizePath(path))
}


#' Extract a data dictionary from a CIS study data frame
#'
#' Returns a tibble listing each variable in the data along with its
#' variable label and value labels, as loaded by \code{haven}.
#'
#' @param data A data.frame loaded from a CIS \code{.sav} file,
#'   typically the output of \code{\link{read_cis}}.
#'
#' @return A tibble with columns:
#'   \describe{
#'     \item{variable}{Variable name.}
#'     \item{label}{Variable label, or \code{NA} if none.}
#'     \item{value_labels}{A named numeric vector of value labels,
#'       or \code{NULL} for unlabelled variables (list-column).}
#'   }
#'
#' @export
#'
#' @example R/examples/get_data_dictionary.R
get_data_dictionary <- function(data) {
  if (!is.data.frame(data)) stop("'data' must be a data.frame.")

  vl <- lapply(data, function(x) attr(x, "label"))
  vv <- lapply(data, function(x) attr(x, "labels"))

  normalize_label <- function(x) {
    if (is.null(x) || length(x) == 0) {
      return(NA_character_)
    }

    x <- as.character(x)
    x <- x[!is.na(x) & nzchar(x)]

    if (length(x) == 0) {
      return(NA_character_)
    }
    x[[1]]
  }

  tibble(
    variable     = names(data),
    label        = vapply(vl, normalize_label, character(1)),
    value_labels = vv
  )
}
