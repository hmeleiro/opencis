# Paginar el catálogo del CIS con la interfaz de compatibilidad

Llama a
[`search_cis`](https://opencis.spainelectoralproject.com/es/reference/search_cis.md)
en cada página y reúne los resultados en un tibble. Cada página usa la
misma fuente que
[`search_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_cis.md).
Para código nuevo, usa `all_pages = TRUE` con las [funciones de búsqueda
de la API
pública](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md).

## Uso

``` r
search_all_cis(
  q = "",
  from = NULL,
  to = NULL,
  sort = "relevance",
  catalogo = "estudio",
  ...,
  start = 1
)
```

## Argumentos

- q:

  Cadena con una búsqueda simple o una consulta avanzada de Lucene. Las
  consultas avanzadas empiezan por `*`. Escribe el texto directamente y
  el paquete codificará la URL. Por defecto es una cadena vacía.

- from:

  Fecha inicial o `NULL`. Usa el formato `"YYYY-MM-DD"`.

- to:

  Fecha final o `NULL`. Usa el formato `"YYYY-MM-DD"`.

- sort:

  Orden de los resultados. Admite `"publishDate-"`, `"publishDate+"` y
  `"relevance"`, que es el valor predeterminado.

- catalogo:

  Tipo de catálogo. Los valores son `"estudio"`, `"pregunta"` y
  `"serie"`. Por defecto busca estudios.

- ...:

  Argumentos adicionales que se pasan a
  [`search_cis`](https://opencis.spainelectoralproject.com/es/reference/search_cis.md).

- start:

  Primera página que se recupera. El valor predeterminado es 1. Usa el
  atributo `next_page` para reanudar una búsqueda interrumpida con los
  mismos filtros.

## Valor

Un tibble con los resultados y el atributo lógico `complete`. Si falla
una petición HTTP, la función avisa y devuelve las filas ya recuperadas
con `complete = FALSE` y el atributo `next_page` para reanudar la
búsqueda.

## Detalles

En una sesión de R se espera por defecto al menos un segundo entre
peticiones al mismo origen. Puedes cambiar el intervalo en segundos con
`options(opencis.request_interval = 2)`. Una respuesta HTTP 429 se
reintenta hasta cinco veces. Se respeta `Retry-After` cuando existe o se
aplica una espera exponencial con variación aleatoria de hasta 60
segundos. Configura el límite con `options(opencis.max_retries = 8)`. El
valor cero desactiva los reintentos. Las respuestas en caché se
recuperan sin esperar ni usar la red.

La reanudación solo recupera las páginas restantes. Combínalas con las
filas que ya guardaste. Si el catálogo cambia entre peticiones, también
pueden cambiar las posiciones de los resultados. Las consultas avanzadas
de
[`search_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_cis.md)
se pasan en `q` y conservan la misma expresión en cada página.

## Ejemplos

``` r
if (interactive()) {
  all_studies <- search_all_cis(q = "postelectoral")
  print(nrow(all_studies))

  # Restringir los resultados a un intervalo de fechas
  studies <- search_all_cis(q = "ideologia", from = "2010-01-01", to = "2020-12-31")
  print(studies)
}
```
