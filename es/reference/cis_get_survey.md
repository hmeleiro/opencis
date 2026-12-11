# Consultar un estudio, una pregunta o una serie del CIS por código

Recupera el detalle de un estudio, una pregunta o una serie del catálogo
del CIS a partir de su código público.

## Uso

``` r
cis_get_survey(
  code,
  fields = NULL,
  restrict_fields = NULL,
  nested_fields = NULL,
  language = "es-ES"
)

cis_get_question(
  code,
  fields = NULL,
  restrict_fields = NULL,
  nested_fields = NULL,
  language = "es-ES"
)

cis_get_series(
  code,
  fields = NULL,
  restrict_fields = NULL,
  nested_fields = NULL,
  language = "es-ES"
)
```

## Argumentos

- code:

  Código público del CIS. Usa cadenas de texto para los códigos de
  pregunta y serie, incluidas las barras, los puntos y los ceros
  iniciales.

- fields, restrict_fields:

  Vectores de nombres de campos de la API que se incluyen o excluyen.
  Usa el nombre del CIS, como `datePublished`. Si indicas una selección
  explícita de campos y quieres conservar una relación, incluye su
  nombre tanto en `fields` como en `nested_fields`.

- nested_fields:

  Vector de relaciones que se solicitan. Los estudios admiten
  `taxonomies`, `questions`, `documents`, `series` y `all`. Las
  preguntas admiten `taxonomies` y `survey`. Las series admiten
  `taxonomies` y `surveys`.

- language:

  Idioma de la respuesta del CIS. El valor predeterminado es `"es-ES"`.
  También admite `"en-US"`, `"fr-FR"`, `"ca-ES"`, `"eu-ES"` y `"gl-ES"`.

## Valor

Un tibble de una fila con nombres de columna en snake_case. Las
relaciones solicitadas aparecen como columnas de listas que contienen
tibbles. La API puede omitir las relaciones que queden fuera de la
selección de campos.

## Ver también

[`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey_metadata.md),
[`cis_get_series_data()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_series_data.md)
