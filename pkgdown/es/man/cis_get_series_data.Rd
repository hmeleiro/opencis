\title{Importar observaciones de una serie temporal del CIS}
\arguments{
\item{code}{Código público del CIS. Usa una cadena de texto con sus puntos y ceros iniciales.}
\item{language}{Idioma de la respuesta del CIS. El valor predeterminado es \code{"es-ES"}. También admite \code{"en-US"}, \code{"fr-FR"}, \code{"ca-ES"}, \code{"eu-ES"} y \code{"gl-ES"}.}
}
\value{
Un tibble con una fila por medición y categoría de respuesta.
}
\description{
Importa las observaciones agregadas que ofrece el servicio de datos enlazado desde la ficha de una serie del CIS.
}
\details{
Admite series de una sola variable. Para las fechas mensuales se usa el primer día del mes y se conservan también la fecha y el valor originales. Las filas con \code{(N)} contienen el tamaño de la muestra.
}
