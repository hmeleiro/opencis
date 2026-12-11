\title{Localizar en el HTML la URL del ZIP de microdatos de un estudio}
\arguments{
\item{html}{Cadena con el contenido HTML en el que se busca.}
\item{ids}{Vector opcional con los dos segmentos numéricos de la URL. Por ejemplo, \code{c("3411", "3411")} corresponde a \code{https://www.cis.es/documents/3411/3411/MD3411.zip}. Con \code{NULL} se busca cualquier URL de microdatos que encaje.}
\item{allow_uuid}{Valor lógico que permite incluir el UUID en la URL. El valor predeterminado es \code{FALSE}.}
}
\value{
Vector de texto con las URL únicas encontradas.
}
\description{
Busca en el contenido HTML enlaces al ZIP de microdatos de un estudio del CIS.
}
