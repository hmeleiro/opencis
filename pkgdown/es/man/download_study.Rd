\title{Guardar en disco el ZIP de un estudio del CIS}
\arguments{
\item{study_code}{Cadena de texto con el código del estudio.}
\item{destdir}{Ruta del directorio donde se guardará el ZIP. Por defecto es el directorio de trabajo.}
}
\value{
Ruta del ZIP guardado, devuelta de forma invisible.
}
\description{
Localiza el estudio con la API del catálogo y descarga el ZIP desde la web pública del CIS. Guarda los archivos originales en el directorio indicado.
}
\examples{
if (interactive()) {
  # Guardar el ZIP en un directorio temporal
  path <- download_study("3328", destdir = tempdir())
  cat("Guardado en", path, "\n")
}
}
