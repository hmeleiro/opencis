# Obtener los metadatos de un estudio desde el servicio de datos enlazado por el CIS

Recupera los metadatos estructurados del servicio de datos enlazado
desde la ficha de un estudio.

## Uso

``` r
cis_get_survey_metadata(code, language = "es-ES")
```

## Argumentos

- code:

  Código público del estudio en el catálogo del CIS.

- language:

  Idioma de la respuesta del CIS. El valor predeterminado es `"es-ES"`.
  También admite `"en-US"`, `"fr-FR"`, `"ca-ES"`, `"eu-ES"` y `"gl-ES"`.

## Valor

Una lista de tibbles con los nombres `study`, `questionnaires`,
`questions`, `variables`, `samples` y `publications`. Los
identificadores de cuestionario vinculan las preguntas, variables y
muestras correspondientes. Para leer las respuestas individuales, usa
[`read_cis()`](https://opencis.spainelectoralproject.com/es/reference/read_cis.md).
