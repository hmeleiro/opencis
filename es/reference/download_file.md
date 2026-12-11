# Descargar el ZIP de un estudio a partir de la URL de su ficha

Localiza y descarga el ZIP de microdatos vinculado desde la ficha
pública del estudio.

## Uso

``` r
download_file(url, destfile = tempfile(fileext = ".zip"), study_code = NULL)
```

## Argumentos

- url:

  URL de la página del estudio en el CIS.

- destfile:

  Ruta donde se guarda el ZIP. Por defecto usa un archivo temporal.

- study_code:

  Código público opcional del estudio para identificar el ZIP.
