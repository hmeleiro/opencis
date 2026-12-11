test_that("the linked study service retains questionnaire keys in tidy tables", {
  local_mocked_bindings(
    cis_api_request = function(url, language, query = NULL, body = NULL) {
      if (grepl("/surveys/", url)) {
        return(list(code = "3411", dataURL = "https://www.cis.es/ws/v2/api/cis/estudio/14724"))
      }
      expect_match(url, "/estudio/14724$")
      list(success = TRUE, ficha = list(
        estudio = list(id = 14724, codigo = 3411, titulo = "Example", fecha = "08-06-2023"),
        cuestionarios = list(list(id = 17768, numero = "0", preguntas = list(list(
          id = 1, codigo = "0001", titulo = "Question"
        )), variables = list(list(id = 2, codigo = "P1")))),
        muestras = list(list(id = 3, id_cuestionario = 17768, tiene_pond = TRUE))
      ))
    },
    .package = "opencis"
  )
  data <- cis_get_survey_metadata(3411)
  expect_identical(data$study$fecha, as.Date("2023-06-08"))
  expect_identical(data$questions$codigo, "0001")
  expect_identical(data$questions$questionnaire_id, data$questionnaires$questionnaire_id)
  expect_identical(data$variables$questionnaire_id, data$samples$questionnaire_id)
  expect_true(data$samples$tiene_pond)
  expect_equal(nrow(data$publications), 0)
})

test_that("linked series values are long, preserve source values and validate lengths", {
  bad <- FALSE
  local_mocked_bindings(
    cis_api_request = function(url, language, query = NULL, body = NULL) {
      if (grepl("/series/", url)) {
        return(list(code = "E.1.03.04.054",
                    dataURL = "https://www.cis.es/ws/v2/api/cis/serie/18180"))
      }
      expect_match(url, "/serie/18180$")
      list(success = TRUE, ficha = list(
        multiVariable = FALSE, filas = list("One", "Two", "(N)"),
        serie_temporal = list(list(
          estudio = "2752/0-0", fecha = "02-2008", codigo = "[P59]",
          idEstudio = "9200", datos = if (bad) list("57,2") else list("57,2", "-", "(1973)")
        ))
      ))
    },
    .package = "opencis"
  )
  out <- cis_get_series_data("E.1.03.04.054")
  expect_identical(out$date, rep(as.Date("2008-02-01"), 3))
  expect_identical(out$value_raw, c("57,2", "-", "(1973)"))
  expect_identical(out$value, c(57.2, NA_real_, 1973))
  expect_identical(out$is_sample_count, c(FALSE, FALSE, TRUE))
  bad <- TRUE
  expect_error(cis_get_series_data("E.1.03.04.054"), "mismatched categories and values")
})
