\title{Consultar la caché HTTP de opencis}
\value{
Una lista con el estado de la caché, su directorio, sus límites, el número de entradas y su tamaño actual en bytes.
}
\description{
Muestra la configuración y el uso de la caché de disco. Está activada por defecto y conserva durante 24 horas las respuestas correctas del CIS.
}
\details{
Puedes configurarla con \code{opencis.cache}, \code{opencis.cache_dir}, \code{opencis.cache_max_age} en segundos y \code{opencis.cache_max_size} en bytes.
}
