# Consultar los vocabularios y las categorías de las taxonomías del CIS

Enumera los vocabularios públicos del CIS o consulta la jerarquía de
categorías de un vocabulario.

## Uso

``` r
cis_list_taxonomies(language = "es-ES")

cis_get_taxonomy(vocabulary, language = "es-ES")
```

## Argumentos

- language:

  Idioma de la respuesta del CIS. El valor predeterminado es `"es-ES"`.
  También admite `"en-US"`, `"fr-FR"`, `"ca-ES"`, `"eu-ES"` y `"gl-ES"`.

- vocabulary:

  Código público de un vocabulario devuelto por `cis_list_taxonomies()`.

## Valor

`cis_list_taxonomies()` devuelve un tibble con una fila por vocabulario.
`cis_get_taxonomy()` devuelve un tibble con una fila por categoría, con
los códigos y nombres del vocabulario y la categoría, el código de la
categoría padre y la profundidad, que es cero en la raíz.
