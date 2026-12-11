# Construir una URL del catálogo HTML del CIS con un intervalo de fechas

Construye la URL de una consulta al catálogo HTML del CIS con filtros
opcionales por fecha.

## Uso

``` r
cis_catalog_url_date(
  start = 1,
  q = "",
  from = NULL,
  to = NULL,
  sort = "relevance",
  catalogo = "estudio",
  ...
)
```

## Argumentos

- start:

  Primera página que se solicita. El valor predeterminado es 1.

- q:

  Consulta simple o consulta avanzada de Lucene que comienza por `*`. El
  paquete codifica el texto para la URL.

- from:

  Fecha inicial o `NULL`.

- to:

  Fecha final o `NULL`.

- sort:

  Orden de los resultados. Por defecto es `"relevance"`.

- catalogo:

  Tipo de catálogo, `"estudio"`, `"pregunta"` o `"serie"`.

- ...:

  Argumentos adicionales, sin uso.

## Valor

Cadena de texto con la URL construida.
