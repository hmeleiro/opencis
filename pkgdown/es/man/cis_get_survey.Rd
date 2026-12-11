\title{Consultar un estudio, una pregunta o una serie del CIS por código}
\arguments{
\item{code}{Código público del CIS. Usa cadenas de texto para los códigos de pregunta y serie, incluidas las barras, los puntos y los ceros iniciales.}

\item{fields, restrict_fields}{Vectores de nombres de campos de la API que se incluyen o excluyen. Usa el nombre del CIS, como \code{datePublished}. Si indicas una selección explícita de campos y quieres conservar una relación, incluye su nombre tanto en \code{fields} como en \code{nested_fields}.}

\item{nested_fields}{Vector de relaciones que se solicitan. Los estudios admiten \code{taxonomies}, \code{questions}, \code{documents}, \code{series} y \code{all}. Las preguntas admiten \code{taxonomies} y \code{survey}. Las series admiten \code{taxonomies} y \code{surveys}.}

\item{language}{Idioma de la respuesta del CIS. El valor predeterminado es \code{"es-ES"}. También admite \code{"en-US"}, \code{"fr-FR"}, \code{"ca-ES"}, \code{"eu-ES"} y \code{"gl-ES"}.}
}
\value{
Un tibble de una fila con nombres de columna en snake_case. Las relaciones solicitadas aparecen como columnas de listas que contienen tibbles. La API puede omitir las relaciones que queden fuera de la selección de campos.
}
\description{
Recupera el detalle de un estudio, una pregunta o una serie del catálogo del CIS a partir de su código público.
}
\seealso{
\code{\link[=cis_get_survey_metadata]{cis_get_survey_metadata()}}, \code{\link[=cis_get_series_data]{cis_get_series_data()}}
}
