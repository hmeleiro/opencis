# Obtener metadatos de un estudio del CIS en el formato de compatibilidad

Recupera las fechas, el tipo de estudio, el país, la autoría y los
índices temáticos. Usa la API cuando los campos del catálogo permiten
reproducir este formato. En otros casos lee la ficha HTML, por ejemplo
para conservar la presentación de las referencias bibliográficas. Usa
[`cis_get_survey()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md)
para los campos del catálogo y
[`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey_metadata.md)
para recuperar cuestionarios, variables y muestras en tablas.

## Uso

``` r
get_metadata(study_code)
```

## Argumentos

- study_code:

  Cadena de texto con el código del estudio.

## Valor

Un tibble con dos columnas, `field` y `value`.

## Ejemplos

``` r
if (interactive()) {
  meta <- get_metadata("3328")
  print(meta)

  # Consultar un campo concreto
  meta$value[meta$field == "Tipo de estudio"]
}
```
