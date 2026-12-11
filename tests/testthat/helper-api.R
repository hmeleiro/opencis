api_response <- function(url, data, status = 200L, mime = "application/json",
                         retry_after = NULL) {
  body <- if (is.character(data)) data else jsonlite::toJSON(data, auto_unbox = TRUE)
  structure(list(
    url = url, status_code = status, content = charToRaw(enc2utf8(body)),
    headers = structure(c(`content-type` = mime, `retry-after` = retry_after),
                        class = c("insensitive", "character"))
  ), class = "response")
}
