# Localizar en el HTML la URL del ZIP de microdatos de un estudio

Busca en el contenido HTML enlaces al ZIP de microdatos de un estudio
del CIS.

## Uso

``` r
find_url(html, ids = NULL, allow_uuid = FALSE)
```

## Argumentos

- html:

  Cadena con el contenido HTML en el que se busca.

- ids:

  Vector opcional con los dos segmentos numéricos de la URL. Por
  ejemplo, `c("3411", "3411")` corresponde a
  `https://www.cis.es/documents/3411/3411/MD3411.zip`. Con `NULL` se
  busca cualquier URL de microdatos que encaje.

- allow_uuid:

  Valor lógico que permite incluir el UUID en la URL. El valor
  predeterminado es `FALSE`.

## Valor

Vector de texto con las URL únicas encontradas.
