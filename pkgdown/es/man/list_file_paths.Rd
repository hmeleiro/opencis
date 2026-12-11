\title{Listar las rutas de archivos en un ZIP}
\arguments{
\item{zip_file}{Ruta al archivo ZIP.}
\item{type}{Extensión por la que se filtran los archivos, como \code{"sav"} o \code{"pdf"}. Con \code{NULL} se incluyen todos los archivos.}
}
\value{
Un data frame con los archivos del ZIP.
}
\description{
Enumera el contenido de un ZIP y permite restringir el resultado a una extensión.
}
