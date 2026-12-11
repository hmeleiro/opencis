# Extraer el diccionario de variables de un estudio del CIS

Extrae las etiquetas de las variables y de sus valores tal como las
carga `haven`.

## Uso

``` r
get_data_dictionary(data)
```

## Argumentos

- data:

  Data frame leído de un archivo `.sav` del CIS, normalmente el
  resultado de
  [`read_cis`](https://opencis.spainelectoralproject.com/es/reference/read_cis.md).

## Valor

Un tibble con una fila por variable.

- variable:

  Nombre de la variable.

- label:

  Etiqueta de la variable, o `NA` si carece de ella.

- value_labels:

  Columna de listas con el vector numérico nombrado de etiquetas de
  valores, o `NULL` para variables sin etiquetas.

## Ejemplos

``` r
# Crear datos de ejemplo con etiquetas
df <- data.frame(
  SEXO = haven::labelled(c(1, 2, 1), labels = c(Hombre = 1, Mujer = 2)),
  EDAD = c(34, 51, 29)
)
attr(df$SEXO, "label") <- "Sexo"
attr(df$EDAD, "label") <- "Edad"

dict <- get_data_dictionary(df)
print(dict)
#> # A tibble: 2 × 3
#>   variable label value_labels
#>   <chr>    <chr> <named list>
#> 1 SEXO     Sexo  <dbl [2]>   
#> 2 EDAD     Edad  <NULL>      

# Buscar variables por etiqueta y consultar las etiquetas de SEXO
dict[grepl("sexo", dict$label, ignore.case = TRUE), ]
#> # A tibble: 1 × 3
#>   variable label value_labels
#>   <chr>    <chr> <named list>
#> 1 SEXO     Sexo  <dbl [2]>   
sex_var <- match("SEXO", dict$variable)
if (!is.na(sex_var)) {
  dict$value_labels[[sex_var]]
}
#> Hombre  Mujer 
#>      1      2 
```
