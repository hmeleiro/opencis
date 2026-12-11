# Guardar en disco el ZIP de un estudio del CIS

Localiza el estudio con la API del catálogo y descarga el ZIP desde la
web pública del CIS. Guarda los archivos originales en el directorio
indicado.

## Uso

``` r
download_study(study_code, destdir = ".")
```

## Argumentos

- study_code:

  Cadena de texto con el código del estudio.

- destdir:

  Ruta del directorio donde se guardará el ZIP. Por defecto es el
  directorio de trabajo.

## Valor

Ruta del ZIP guardado, devuelta de forma invisible.

## Ejemplos

``` r
if (interactive()) {
  # Guardar el ZIP en un directorio temporal
  path <- download_study("3328", destdir = tempdir())
  cat("Guardado en", path, "\n")
}
```
