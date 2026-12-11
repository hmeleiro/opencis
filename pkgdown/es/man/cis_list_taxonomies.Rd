\title{Consultar los vocabularios y las categorías de las taxonomías del CIS}
\arguments{
\item{language}{Idioma de la respuesta del CIS. El valor predeterminado es \code{"es-ES"}. También admite \code{"en-US"}, \code{"fr-FR"}, \code{"ca-ES"}, \code{"eu-ES"} y \code{"gl-ES"}.}
\item{vocabulary}{Código público de un vocabulario devuelto por \code{cis_list_taxonomies()}.}
}
\value{
\code{cis_list_taxonomies()} devuelve un tibble con una fila por vocabulario. \code{cis_get_taxonomy()} devuelve un tibble con una fila por categoría, con los códigos y nombres del vocabulario y la categoría, el código de la categoría padre y la profundidad, que es cero en la raíz.
}
\description{
Enumera los vocabularios públicos del CIS o consulta la jerarquía de categorías de un vocabulario.
}
