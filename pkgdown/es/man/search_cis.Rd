\title{Buscar en el catálogo del CIS con la interfaz de compatibilidad}
\arguments{
\item{start}{Número entero de la primera página. El valor predeterminado es 1. Increméntalo para obtener más resultados.}
\item{q}{Cadena con una búsqueda simple o una consulta avanzada de Lucene. Las consultas avanzadas empiezan por \code{*}. Escribe el texto directamente y el paquete codificará la URL. Por defecto es una cadena vacía.}
\item{from}{Fecha inicial o \code{NULL}. Usa el formato \code{"YYYY-MM-DD"}.}
\item{to}{Fecha final o \code{NULL}. Usa el formato \code{"YYYY-MM-DD"}.}
\item{sort}{Orden de los resultados. Admite \code{"publishDate-"}, \code{"publishDate+"} y \code{"relevance"}, que es el valor predeterminado.}
\item{catalogo}{Tipo de catálogo. Los valores son \code{"estudio"}, \code{"pregunta"} y \code{"serie"}. Por defecto busca estudios.}
\item{...}{Argumentos adicionales, sin uso.}
}
\value{
Un data frame con los resultados de la búsqueda.
}
\description{
Busca estudios, preguntas o series en el catálogo del CIS. Las consultas ordinarias de estudios usan la API pública y devuelven hasta 100 resultados por página. Para código nuevo usa \code{\link[=cis_search_surveys]{cis_search_surveys()}}, \code{\link[=cis_search_questions]{cis_search_questions()}} o \code{\link[=cis_search_series]{cis_search_series()}}.
}
\details{
El catálogo admite consultas avanzadas de Lucene cuando \code{q} empieza por \code{*}. Puedes usar operadores booleanos, frases exactas, exclusiones, intervalos, ponderaciones y búsquedas por campo. Por ejemplo, \verb{*surveyCode:(2610 OR 2829 OR 2956)} busca varios códigos de estudio y \verb{*title_es_ES:(+barometro +2024 -sanitario)} combina términos obligatorios y excluidos en el título.

El servidor del CIS interpreta las consultas avanzadas. Una expresión no válida puede devolver cero resultados y el orden por relevancia puede diferir del de una búsqueda simple. En las consultas ordinarias de estudios, \code{from} y \code{to} son fechas de estudio inclusivas. \verb{publishDate-} y \verb{publishDate+} ordenan por fecha de publicación en el catálogo.

Las expresiones avanzadas, las búsquedas de preguntas y series y las solicitudes con otros valores de ordenación usan el catálogo HTML. El lector de preguntas de esta interfaz espera la fecha y la URL de la tarjeta del resultado. El registro de pregunta de la API pública carece de esas columnas. El CIS documenta los campos del catálogo en \url{https://www.cis.es/es/estudios/catalogo}.
}
\examples{
if (interactive()) {
  # Buscar estudios por texto y fecha
  studies <- search_cis(q = "postelectoral", from = "2011-01-01", to = "2020-01-01")
  print(studies)

  # Buscar varios códigos con la sintaxis del catálogo web
  studies <- search_cis(q = "*surveyCode:(2610 OR 2829 OR 2956)")
  print(studies)
}
}
