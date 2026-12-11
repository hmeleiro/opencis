# Listar las rutas de archivos en un ZIP

Enumera el contenido de un ZIP y permite restringir el resultado a una
extensión.

## Uso

``` r
list_file_paths(zip_file, type = NULL)
```

## Argumentos

- zip_file:

  Ruta al archivo ZIP.

- type:

  Extensión por la que se filtran los archivos, como `"sav"` o `"pdf"`.
  Con `NULL` se incluyen todos los archivos.

## Valor

Un data frame con los archivos del ZIP.
