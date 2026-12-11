# Importar los microdatos de un estudio del CIS

Localiza el estudio en la API pública del CIS, descarga el ZIP de
microdatos e importa el archivo SPSS conservando sus etiquetas y valores
perdidos definidos por el usuario.

## Uso

``` r
read_cis(study_code)
```

## Argumentos

- study_code:

  Cadena de texto con el código del estudio.

## Valor

Un data frame con los datos del estudio.

## Ejemplos

``` r
if (interactive()) {
  # Leer un estudio por su código
  df <- read_cis("3328")
  print(df)

  # Buscar primero el código en el catálogo
  studies <- cis_search_surveys(search = "gastronomia")
  print(studies$results)
}
```
