# Importar observaciones de una serie temporal del CIS

Importa las observaciones agregadas que ofrece el servicio de datos
enlazado desde la ficha de una serie del CIS.

## Uso

``` r
cis_get_series_data(code, language = "es-ES")
```

## Argumentos

- code:

  Código público del CIS. Usa una cadena de texto con sus puntos y ceros
  iniciales.

- language:

  Idioma de la respuesta del CIS. El valor predeterminado es `"es-ES"`.
  También admite `"en-US"`, `"fr-FR"`, `"ca-ES"`, `"eu-ES"` y `"gl-ES"`.

## Valor

Un tibble con una fila por medición y categoría de respuesta.

## Detalles

Admite series de una sola variable. Para las fechas mensuales se usa el
primer día del mes y se conservan también la fecha y el valor
originales. Las filas con `(N)` contienen el tamaño de la muestra.
