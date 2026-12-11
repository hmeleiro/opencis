\title{Abrir el cuestionario o la ficha técnica de un estudio del CIS}
\arguments{
\item{study_code}{Cadena de texto con el código del estudio.}
\item{wanted_file}{Palabra clave para buscar en el nombre del PDF. Usa \code{"cues"} para el cuestionario y \code{"ft"} para la ficha técnica. El valor predeterminado es \code{"cues"}.}
}
\value{
Abre el PDF en el navegador y devuelve \code{NULL} de forma invisible.
}
\description{
Abre un PDF asociado al estudio en el navegador predeterminado.
}
\details{
Usa el enlace público del PDF que ofrece la API cuando coincide un único documento. También puede abrir un PDF extraído del ZIP del estudio.
}
\examples{
if (interactive()) {
  # Abrir el cuestionario y la ficha técnica del estudio 3328
  browse_pdf("3328")
  browse_pdf("3328", wanted_file = "ft")
}
}
