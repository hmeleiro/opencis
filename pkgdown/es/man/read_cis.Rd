\title{Importar los microdatos de un estudio del CIS}
\arguments{
\item{study_code}{Cadena de texto con el código del estudio.}
}
\value{
Un data frame con los datos del estudio.
}
\description{
Localiza el estudio en la API pública del CIS, descarga el ZIP de microdatos e importa el archivo SPSS conservando sus etiquetas y valores perdidos definidos por el usuario.
}
\examples{
if (interactive()) {
  # Leer un estudio por su código
  df <- read_cis("3328")
  print(df)

  # Buscar primero el código en el catálogo
  studies <- cis_search_surveys(search = "gastronomia")
  print(studies$results)
}
}
