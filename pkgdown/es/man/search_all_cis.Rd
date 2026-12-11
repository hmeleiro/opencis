\title{Paginar el catálogo del CIS con la interfaz de compatibilidad}
\arguments{
\item{q}{Cadena con una búsqueda simple o una consulta avanzada de Lucene. Las consultas avanzadas empiezan por \code{*}. Escribe el texto directamente y el paquete codificará la URL. Por defecto es una cadena vacía.}
\item{from}{Fecha inicial o \code{NULL}. Usa el formato \code{"YYYY-MM-DD"}.}
\item{to}{Fecha final o \code{NULL}. Usa el formato \code{"YYYY-MM-DD"}.}
\item{sort}{Orden de los resultados. Admite \code{"publishDate-"}, \code{"publishDate+"} y \code{"relevance"}, que es el valor predeterminado.}
\item{catalogo}{Tipo de catálogo. Los valores son \code{"estudio"}, \code{"pregunta"} y \code{"serie"}. Por defecto busca estudios.}
\item{...}{Argumentos adicionales que se pasan a \code{\link{search_cis}}.}
\item{start}{Primera página que se recupera. El valor predeterminado es 1. Usa el atributo \code{next_page} para reanudar una búsqueda interrumpida con los mismos filtros.}
}
\value{
Un tibble con los resultados y el atributo lógico \code{complete}. Si falla una petición HTTP, la función avisa y devuelve las filas ya recuperadas con \code{complete = FALSE} y el atributo \code{next_page} para reanudar la búsqueda.
}
\description{
Llama a \code{\link{search_cis}} en cada página y reúne los resultados en un tibble. Cada página usa la misma fuente que \code{search_cis()}. Para código nuevo, usa \code{all_pages = TRUE} con las \link[=cis_search_surveys]{funciones de búsqueda de la API pública}.
}
\details{
En una sesión de R se espera por defecto al menos un segundo entre peticiones al mismo origen. Puedes cambiar el intervalo en segundos con \code{options(opencis.request_interval = 2)}. Una respuesta HTTP 429 se reintenta hasta cinco veces. Se respeta \code{Retry-After} cuando existe o se aplica una espera exponencial con variación aleatoria de hasta 60 segundos. Configura el límite con \code{options(opencis.max_retries = 8)}. El valor cero desactiva los reintentos. Las respuestas en caché se recuperan sin esperar ni usar la red.

La reanudación solo recupera las páginas restantes. Combínalas con las filas que ya guardaste. Si el catálogo cambia entre peticiones, también pueden cambiar las posiciones de los resultados. Las consultas avanzadas de \code{\link[=search_cis]{search_cis()}} se pasan en \code{q} y conservan la misma expresión en cada página.
}
\examples{
if (interactive()) {
  all_studies <- search_all_cis(q = "postelectoral")
  print(nrow(all_studies))

  # Restringir los resultados a un intervalo de fechas
  studies <- search_all_cis(q = "ideologia", from = "2010-01-01", to = "2020-12-31")
  print(studies)
}
}
