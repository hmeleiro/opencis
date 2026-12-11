test_that("ordinary study searches retain the legacy columns and use inclusive study dates", {
  pages <- integer()
  local_mocked_bindings(
    cis_search_surveys = function(search, filter, sort, page, page_size, fields) {
      expect_identical(search, "preelectoral")
      expect_identical(filter, "dateBdeCreated ge 2023-06-08 and dateBdeCreated lt 2023-06-09")
      expect_identical(sort, "datePublished:desc")
      expect_equal(page_size, 100)
      pages <<- c(pages, page)
      list(
        results = tibble::tibble(
          code = as.character(3410 + page), title = "Preelectoral",
          date_bde_created = as.POSIXct("2023-06-08 06:00:00", tz = "UTC"),
          survey_url = "https://www.cis.es/estudios/test"
        ),
        pagination = tibble::tibble(last_page = 2L)
      )
    },
    .package = "opencis"
  )
  studies <- search_all_cis(q = "preelectoral", from = "2023-06-08", to = "2023-06-08",
                            sort = "publishDate-")
  expect_named(studies, c("study", "date", "title", "url"))
  expect_identical(studies$date, rep(as.Date("2023-06-08"), 2))
  expect_equal(pages, c(1, 2))
  expect_true(attr(studies, "complete"))
})

test_that("the study detail locates the public, versioned ZIP in the HTML ficha", {
  expected <- "https://www.cis.es/documents/20117/1557326/MD3328.zip/abc?version=1.0&t=42"
  html <- paste0(
    '<data-file url="https://www.cis.es/documents/17/18/MD1000.zip"></data-file>',
    '<data-file url="', sub("&", "&amp;", expected, fixed = TRUE), '"></data-file>'
  )
  local_mocked_bindings(
    cis_get_survey = function(code, nested_fields) {
      expect_identical(code, "3328")
      expect_identical(nested_fields, "documents")
      tibble::tibble(
        survey_url = "https://www.cis.es/estudios/test",
        documents = list(tibble::tibble(
          name = "MD3328", mime_type = "text/html",
          download_url = "https://www.cis.es/estudios/test?showModal=true"
        ))
      )
    },
    cis_get = function(url, ...) {
      expect_identical(url, "https://www.cis.es/estudios/test")
      api_response(url, html, mime = "text/html")
    },
    cis_download_zip = function(url, destfile) {
      expect_identical(url, expected)
      file.create(destfile)
      destfile
    },
    .package = "opencis"
  )
  destdir <- tempfile()
  dir.create(destdir)
  on.exit(unlink(destdir, recursive = TRUE), add = TRUE)
  expect_match(download_study(3328, destdir), "MD3328.zip$")
})

test_that("an absent study, an absent archive and a bad archive report different errors", {
  local_mocked_bindings(
    cis_get_survey = function(code, nested_fields) {
      if (code == "1234") opencis:::cis_api_error("missing", 404L)
      tibble::tibble(
        survey_url = "https://www.cis.es/estudios/test",
        documents = list(tibble::tibble(name = "CL11011.zip", mime_type = "text/html",
                                        download_url = "https://www.cis.es/estudios/test"))
      )
    },
    cis_get = function(url, ...) {
      path <- opencis:::cis_write_disk_path(list(...))
      if (!is.null(path)) writeLines("<html>Not a ZIP</html>", path)
      api_response(url, "<html>No archive</html>", mime = "text/html")
    },
    .package = "opencis"
  )
  expect_error(read_cis(1234), "study '1234' not found")
  expect_error(read_cis(11011), "No public microdata ZIP")
  path <- tempfile()
  on.exit(unlink(path), add = TRUE)
  writeLines("previous archive", path)
  expect_error(opencis:::cis_download_zip("https://www.cis.es/zip", path), "not a readable ZIP")
  expect_identical(readLines(path), "previous archive")
})

test_that("compatibility metadata and PDF paths use available API fields", {
  detail <- opencis:::cis_api_table("surveys", list(list(
    code = "3411", dateBdeCreated = "2023-06-08T06:00:00Z",
    datePreview = "2023-07-05T00:00:00Z", datePublished = "2023-07-13T06:00:00Z",
    country = "Spain", methodology = "Cuantitativo", authors = list("CIS"),
    orders = list("CIS"), collections = list("Elections", "Polls"),
    subjectIndexes = list("A", "B"), publications = list(), documents = list(
      list(name = "cues3411", mimeType = "application/pdf",
           downloadURL = "https://www.cis.es/documents/test.pdf")
    )
  )))
  opened <- NULL
  local_mocked_bindings(
    cis_get_survey = function(...) detail,
    browseURL = function(url) opened <<- url,
    .package = "opencis"
  )
  out <- get_metadata(3411)
  expect_named(out, c("field", "value"))
  expect_identical(out$value[1:3], c("08/06/2023", "05/07/2023", "13/07/2023"))
  expect_identical(out$value[9:11], c("Ver (2)", "A; B", "-"))
  expect_null(browse_pdf(3411))
  expect_identical(opened, "https://www.cis.es/documents/test.pdf")
  detail$publications[[1]] <- "A publication"
  expect_null(opencis:::cis_metadata_from_api(detail))
})
