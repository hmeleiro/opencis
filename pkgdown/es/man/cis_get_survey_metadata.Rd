\title{Obtener los metadatos de un estudio desde el servicio de datos enlazado por el CIS}
\arguments{
\item{code}{Código público del estudio en el catálogo del CIS.}
\item{language}{Idioma de la respuesta del CIS. El valor predeterminado es \code{"es-ES"}. También admite \code{"en-US"}, \code{"fr-FR"}, \code{"ca-ES"}, \code{"eu-ES"} y \code{"gl-ES"}.}
}
\value{
Una lista de tibbles con los nombres \code{study}, \code{questionnaires}, \code{questions}, \code{variables}, \code{samples} y \code{publications}. Los identificadores de cuestionario vinculan las preguntas, variables y muestras correspondientes. Para leer las respuestas individuales, usa \code{\link[=read_cis]{read_cis()}}.
}
\description{
Recupera los metadatos estructurados del servicio de datos enlazado desde la ficha de un estudio.
}
