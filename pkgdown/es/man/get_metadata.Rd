\title{Obtener metadatos de un estudio del CIS en el formato de compatibilidad}
\arguments{
\item{study_code}{Cadena de texto con el código del estudio.}
}
\value{
Un tibble con dos columnas, \code{field} y \code{value}.
}
\description{
Recupera las fechas, el tipo de estudio, el país, la autoría y los índices temáticos. Usa la API cuando los campos del catálogo permiten reproducir este formato. En otros casos lee la ficha HTML, por ejemplo para conservar la presentación de las referencias bibliográficas. Usa \code{\link[=cis_get_survey]{cis_get_survey()}} para los campos del catálogo y \code{\link[=cis_get_survey_metadata]{cis_get_survey_metadata()}} para recuperar cuestionarios, variables y muestras en tablas.
}
\examples{
if (interactive()) {
  meta <- get_metadata("3328")
  print(meta)

  # Consultar un campo concreto
  meta$value[meta$field == "Tipo de estudio"]
}
}
