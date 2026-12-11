\title{Construir una URL del catálogo HTML del CIS con un intervalo de fechas}
\arguments{
\item{start}{Primera página que se solicita. El valor predeterminado es 1.}
\item{q}{Consulta simple o consulta avanzada de Lucene que comienza por \code{*}. El paquete codifica el texto para la URL.}
\item{from}{Fecha inicial o \code{NULL}.}
\item{to}{Fecha final o \code{NULL}.}
\item{sort}{Orden de los resultados. Por defecto es \code{"relevance"}.}
\item{catalogo}{Tipo de catálogo, \code{"estudio"}, \code{"pregunta"} o \code{"serie"}.}
\item{...}{Argumentos adicionales, sin uso.}
}
\value{
Cadena de texto con la URL construida.
}
\description{
Construye la URL de una consulta al catálogo HTML del CIS con filtros opcionales por fecha.
}
