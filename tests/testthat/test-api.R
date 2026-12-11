test_that("catalogue POSTs keep filters, projections, facets and partial pagination", {
  bodies <- list()
  old <- options(opencis.cache = FALSE, opencis.request_interval = 0)
  on.exit(options(old))
  local_mocked_bindings(
    cis_api_send = function(method, url, language, body) {
      expect_identical(method, "POST")
      expect_match(url, "/surveys/search$")
      expect_identical(language, "ca-ES")
      body <- jsonlite::fromJSON(body, simplifyVector = FALSE)
      bodies[[length(bodies) + 1L]] <<- body
      if (body$page == 2) return(api_response(url, list(error = "temporary"), 503L))
      api_response(url, list(
        page = 1L, pageSize = 1L, lastPage = 2L, totalCount = 2L,
        surveys = list(list(code = "0001", title = "A", datePublished = "2026-12-10T07:00:00Z")),
        aggregations = list(list(
          name = "scope", label = "scope", type = "terms",
          aggregationBuckets = list(list(code = "8000001", label = "Nacional", count = 2L))
        ))
      ))
    },
    .package = "opencis"
  )
  expect_warning(
    out <- cis_search_surveys(
      search = "+barometer", filter = "code ne '0010'", sort = "datePublished:desc",
      page_size = 1L, fields = c("code", "title", "datePublished"),
      restrict_fields = "title", aggregations = "scope", language = "ca-ES",
      all_pages = TRUE
    ),
    "Incomplete CIS API search at page 2"
  )
  expect_identical(bodies[[1]]$aggregations, list("scope"))
  expect_identical(bodies[[1]]$restrictFields, list("title"))
  expect_identical(bodies[[1]]$search, "+barometer")
  expect_identical(bodies[[1]]$filter, "code ne '0010'")
  expect_identical(bodies[[1]]$sort, "datePublished:desc")
  expect_null(bodies[[2]]$aggregations)
  expect_named(out$results, c("code", "date_published"))
  expect_identical(out$results$code, "0001")
  expect_identical(out$results$date_published, as.Date("2026-12-10"))
  expect_false(out$pagination$complete)
  expect_equal(out$pagination$next_page, 2L)
  expect_equal(out$aggregations$count, 2)
})

test_that("question and series search dispatch and empty projections stay typed", {
  seen <- character()
  local_mocked_bindings(
    cis_api_request = function(url, language, query = NULL, body = NULL) {
      resource <- strsplit(url, "/", fixed = TRUE)[[1]][7]
      seen <<- c(seen, resource)
      result <- list(page = body$page, pageSize = body$pageSize, lastPage = 0L, totalCount = 0L)
      result[[resource]] <- list()
      result
    },
    .package = "opencis"
  )
  expect_identical(cis_search_questions(fields = "code")$results$code, character())
  out <- cis_search_series(fields = "dateEnd", all_pages = TRUE)
  expect_s3_class(out$results$date_end, "Date")
  expect_true(out$pagination$complete)
  expect_equal(out$pagination$last_page, 0)
  expect_identical(seen, c("questions", "series"))
  expect_error(cis_search_series(page_size = 101), "page_size")
})

test_that("detail URLs preserve question codes and relations are tibbles", {
  local_mocked_bindings(
    cis_api_request = function(url, language, query = NULL, body = NULL) {
      if (grepl("/questions/", url)) {
        expect_match(url, "/2380%2F0%2F00a8$")
        expect_identical(query$nestedFields, "survey")
        return(list(code = "2380/0/00a8", survey = list(code = "2380")))
      }
      if (grepl("/series/", url)) {
        expect_match(url, "/series/0015$")
        return(list(code = "0015", points = 3L))
      }
      expect_match(url, "/surveys/3584$")
      list(code = "3584", dateBdeCreated = "2023-06-08T06:00:00Z", documents = list(
        list(name = "MD3584.zip", mimeType = "text/html",
             downloadURL = "https://www.cis.es/estudios/test?showModal=true",
             createdAt = "2026-12-10T07:00:00Z")
      ))
    },
    .package = "opencis"
  )
  expect_identical(cis_get_question("2380/0/00a8", nested_fields = "survey")$survey[[1]]$code,
                   "2380")
  expect_identical(cis_get_series("0015")$code, "0015")
  out <- cis_get_survey(3584, nested_fields = "documents")
  expect_identical(attr(out$date_bde_created, "tzone"), "UTC")
  expect_identical(out$documents[[1]]$mime_type, "text/html")
  expect_error(cis_get_series("0015", nested_fields = "documents"), "Invalid 'nested_fields'")
})

test_that("the taxonomy endpoints retain category hierarchy", {
  local_mocked_bindings(
    cis_api_request = function(url, language, ...) {
      if (endsWith(url, "/taxonomies")) {
        return(list(vocabularies = list(list(code = "scope", name = "Geography"))))
      }
      list(code = "scope", name = "Geography", categories = list(list(
        code = "01", name = "Place", categories = list(list(code = "02", name = "Area"))
      )))
    },
    .package = "opencis"
  )
  expect_identical(cis_list_taxonomies()$code, "scope")
  out <- cis_get_taxonomy("scope")
  expect_identical(out$code, c("01", "02"))
  expect_identical(out$parent_code, c(NA_character_, "01"))
  expect_identical(out$depth, c(0L, 1L))
})

test_that("the shared API transport caches by JSON body and language, and retries 429", {
  dir <- tempfile()
  old <- options(opencis.cache = TRUE, opencis.cache_dir = dir,
                 opencis.request_interval = 0)
  on.exit({
    clear_cache()
    options(old)
    unlink(dir, recursive = TRUE)
  })
  calls <- 0L
  local_mocked_bindings(
    cis_api_send = function(method, url, language, body) {
      calls <<- calls + 1L
      if (calls == 1L) return(api_response(url, list(error = "rate"), 429L, retry_after = "1"))
      api_response(url, list(call = calls))
    },
    cis_http_sleep = function(seconds) NULL,
    .package = "opencis"
  )
  url <- "https://www.cis.es/o/opendata/v1.0/surveys/search"
  req <- opencis:::cis_api_request
  expect_equal(suppressMessages(req(url, "es-ES", body = list(page = 1L)))$call, 2)
  expect_equal(req(url, "es-ES", body = list(page = 1L))$call, 2)
  expect_equal(req(url, "es-ES", body = list(page = 2L))$call, 3)
  expect_equal(req(url, "fr-FR", body = list(page = 1L))$call, 4)
  expect_equal(req(url, "es-ES")$call, 5)
})

test_that("API errors and successful non-JSON responses are distinct", {
  old <- options(opencis.cache = FALSE, opencis.request_interval = 0)
  on.exit(options(old))
  local_mocked_bindings(
    cis_api_send = function(method, url, language, body) {
      if (endsWith(url, "/404")) return(api_response(url, list(status = "NOT_FOUND"), 404L))
      if (endsWith(url, "/400")) return(api_response(url, list(error = "bad filter"), 400L))
      api_response(url, "<html>unexpected</html>", mime = "text/html")
    },
    .package = "opencis"
  )
  expect_error(cis_get_survey(404), "HTTP 404 .*NOT_FOUND", class = "opencis_api_error")
  expect_error(cis_get_survey(400), "HTTP 400 .*bad filter", class = "opencis_api_error")
  expect_error(cis_get_survey(123), "Expected a JSON object", class = "opencis_api_error")
})
