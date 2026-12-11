\title{Extraer el diccionario de variables de un estudio del CIS}
\arguments{
\item{data}{Data frame leído de un archivo \code{.sav} del CIS, normalmente el resultado de \code{\link{read_cis}}.}
}
\value{
Un tibble con una fila por variable.
\describe{
\item{variable}{Nombre de la variable.}
\item{label}{Etiqueta de la variable, o \code{NA} si carece de ella.}
\item{value_labels}{Columna de listas con el vector numérico nombrado de etiquetas de valores, o \code{NULL} para variables sin etiquetas.}
}
}
\description{
Extrae las etiquetas de las variables y de sus valores tal como las carga \code{haven}.
}
\examples{
# Crear datos de ejemplo con etiquetas
df <- data.frame(
  SEXO = haven::labelled(c(1, 2, 1), labels = c(Hombre = 1, Mujer = 2)),
  EDAD = c(34, 51, 29)
)
attr(df$SEXO, "label") <- "Sexo"
attr(df$EDAD, "label") <- "Edad"

dict <- get_data_dictionary(df)
print(dict)

# Buscar variables por etiqueta y consultar las etiquetas de SEXO
dict[grepl("sexo", dict$label, ignore.case = TRUE), ]
sex_var <- match("SEXO", dict$variable)
if (!is.na(sex_var)) {
  dict$value_labels[[sex_var]]
}
}
