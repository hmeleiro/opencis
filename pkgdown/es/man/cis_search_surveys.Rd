\title{Buscar en la API pública del catálogo del CIS}
\arguments{
\item{search}{Consulta de texto opcional al estilo de Lucene. Usa comillas dobles para buscar frases, \code{+} para exigir términos y \code{-} para excluirlos.}

\item{filter}{Condición opcional al estilo de OData sobre campos indexados, por ejemplo \code{"code eq '3584'"}. Si indicas \code{search} y \code{filter}, cada resultado debe satisfacer ambos.}

\item{sort}{Orden opcional en formato \code{campo:asc} o \code{campo:desc}. Separa varios criterios con comas. Si omites el argumento, la API ordena por relevancia.}

\item{page}{Primera página que se solicita. La numeración empieza en 1.}

\item{page_size}{Tamaño de página, de 1 a 100.}

\item{fields, restrict_fields}{Vectores de nombres de campos de la API que se incluyen o excluyen. Usa el nombre del CIS, como \code{datePublished}. Si indicas una selección explícita de campos y quieres conservar una relación, incluye su nombre tanto en \code{fields} como en \code{nested_fields}.}

\item{nested_fields}{Vector de relaciones que se solicitan. Los estudios admiten \code{taxonomies}, \code{questions}, \code{documents}, \code{series} y \code{all}. Las preguntas admiten \code{taxonomies} y \code{survey}. Las series admiten \code{taxonomies} y \code{surveys}.}

\item{aggregations}{Vector de nombres de vocabularios para contar resultados por categoría, por ejemplo \code{c("surveyType", "scope")}. Consulta los vocabularios disponibles con \code{\link[=cis_list_taxonomies]{cis_list_taxonomies()}}.}

\item{language}{Idioma de la respuesta del CIS. El valor predeterminado es \code{"es-ES"}. También admite \code{"en-US"}, \code{"fr-FR"}, \code{"ca-ES"}, \code{"eu-ES"} y \code{"gl-ES"}.}

\item{all_pages}{Si es \code{TRUE}, recupera todas las páginas desde \code{page}.}
}
\value{
Una lista con tres tibbles.
\itemize{
\item \code{results} tiene una fila por registro recuperado. Las columnas usan nombres en snake_case. Las relaciones son columnas de listas que contienen tibbles.
\item \code{pagination} indica la página solicitada, su tamaño, la última página y el número total de resultados en \code{total_count}. Con \code{all_pages = TRUE}, si falla una página posterior, la función avisa, devuelve las filas ya recuperadas e indica \code{complete = FALSE} y \code{next_page} para reintentar. En una consulta de una sola página, \code{complete} es verdadero aunque \code{next_page} indique que hay otra página.
\item \code{aggregations} tiene una fila por vocabulario y categoría devueltos. \code{code} identifica la categoría, \code{label} contiene su etiqueta y \code{count} cuenta los registros coincidentes asignados a ella.
}
}
\description{
Consulta estudios, preguntas o series en la API pública del catálogo del CIS.
}
\details{
\subsection{Filtros}{
Pon los códigos públicos entre comillas simples aunque parezcan números. Escribe sin comillas los umbrales numéricos. Para un año completo usa un intervalo que incluya el inicio y excluya el primer día del año siguiente, como \code{"datePublished ge 2024-01-01 and datePublished lt 2025-01-01"}. En estudios, \code{datePublished} es la fecha de publicación y \code{dateBdeCreated} es la fecha del Banco de Datos. Combina comparaciones con \code{and}, \code{or} y paréntesis.

La disponibilidad de un campo para ordenar o filtrar depende del índice. Por ejemplo, el CIS rechaza filtros OData sobre \code{text} en preguntas y sobre \code{dateStart}, \code{dateEnd} y \code{points} en series. Usa \code{search} para buscar enunciados. Para las fechas y puntos de las series puedes filtrar en R después de recuperar los resultados. La guía desarrolla la sintaxis con más ejemplos.
}

\subsection{Recuentos por faceta}{
Las facetas cuentan todos los registros que cumplen \code{search} y \code{filter}, con independencia de la página solicitada y de cuántas filas se descarguen. Con \code{all_pages = TRUE}, el paquete solicita los recuentos en la primera llamada. Un registro puede pertenecer a varias categorías, de modo que la suma de los recuentos puede superar \code{total_count}. El CIS puede ignorar nombres de vocabulario desconocidos.

Usa el nombre del vocabulario en \code{aggregations} y el código de la categoría en \code{filter}, como en \code{"taxonomies eq '1000002'"}. Agrupa con paréntesis las categorías alternativas unidas por \code{or}. Consulta los códigos con \code{\link[=cis_get_taxonomy]{cis_get_taxonomy()}}.
}
}
\examples{
\dontrun{
result <- cis_search_surveys(
  filter = "datePublished ge 2024-01-01 and datePublished lt 2025-01-01",
  fields = c("code", "title"),
  aggregations = c("surveyType", "subjectIndex"),
  page_size = 1
)
result$results
result$aggregations

cis_search_surveys(filter = "taxonomies eq '1000002'", page_size = 5)
cis_search_questions(search = '"estado civil"', page_size = 5)
}
}
\seealso{
\code{\link[=cis_get_survey]{cis_get_survey()}}, \code{\link[=cis_list_taxonomies]{cis_list_taxonomies()}},
\href{https://www.cis.es/o/opendata/docs?lang=es}{Referencia de la API del CIS}
}
