\title{Vaciar la caché de sesión de opencis}
\arguments{
\item{disk}{Valor lógico. Con \code{TRUE}, el valor predeterminado, borra también las entradas de la caché HTTP de disco. Usa \code{FALSE} para conservar las respuestas entre sesiones.}
}
\value{
\code{NULL}, de forma invisible.
}
\description{
Borra la caché en memoria de \code{\link{read_cis}}, la caché HTTP de disco y las sesiones HTTP con sus cookies. La siguiente consulta puede obtener datos nuevos o iniciar una nueva verificación del CIS.
}
