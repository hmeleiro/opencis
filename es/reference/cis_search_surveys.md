# Buscar en la API pública del catálogo del CIS

Consulta estudios, preguntas o series en la API pública del catálogo del
CIS.

## Uso

``` r
cis_search_surveys(
  search = NULL,
  filter = NULL,
  sort = NULL,
  page = 1L,
  page_size = 20L,
  fields = NULL,
  restrict_fields = NULL,
  nested_fields = NULL,
  aggregations = NULL,
  language = "es-ES",
  all_pages = FALSE
)

cis_search_questions(
  search = NULL,
  filter = NULL,
  sort = NULL,
  page = 1L,
  page_size = 20L,
  fields = NULL,
  restrict_fields = NULL,
  nested_fields = NULL,
  aggregations = NULL,
  language = "es-ES",
  all_pages = FALSE
)

cis_search_series(
  search = NULL,
  filter = NULL,
  sort = NULL,
  page = 1L,
  page_size = 20L,
  fields = NULL,
  restrict_fields = NULL,
  nested_fields = NULL,
  aggregations = NULL,
  language = "es-ES",
  all_pages = FALSE
)
```

## Argumentos

- search:

  Consulta de texto opcional al estilo de Lucene. Usa comillas dobles
  para buscar frases, `+` para exigir términos y `-` para excluirlos.

- filter:

  Condición opcional al estilo de OData sobre campos indexados, por
  ejemplo `"code eq '3584'"`. Si indicas `search` y `filter`, cada
  resultado debe satisfacer ambos.

- sort:

  Orden opcional en formato `campo:asc` o `campo:desc`. Separa varios
  criterios con comas. Si omites el argumento, la API ordena por
  relevancia.

- page:

  Primera página que se solicita. La numeración empieza en 1.

- page_size:

  Tamaño de página, de 1 a 100.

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

- aggregations:

  Vector de nombres de vocabularios para contar resultados por
  categoría, por ejemplo `c("surveyType", "scope")`. Consulta los
  vocabularios disponibles con
  [`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md).

- language:

  Idioma de la respuesta del CIS. El valor predeterminado es `"es-ES"`.
  También admite `"en-US"`, `"fr-FR"`, `"ca-ES"`, `"eu-ES"` y `"gl-ES"`.

- all_pages:

  Si es `TRUE`, recupera todas las páginas desde `page`.

## Valor

Una lista con tres tibbles.

- `results` tiene una fila por registro recuperado. Las columnas usan
  nombres en snake_case. Las relaciones son columnas de listas que
  contienen tibbles.

- `pagination` indica la página solicitada, su tamaño, la última página
  y el número total de resultados en `total_count`. Con
  `all_pages = TRUE`, si falla una página posterior, la función avisa,
  devuelve las filas ya recuperadas e indica `complete = FALSE` y
  `next_page` para reintentar. En una consulta de una sola página,
  `complete` es verdadero aunque `next_page` indique que hay otra
  página.

- `aggregations` tiene una fila por vocabulario y categoría devueltos.
  `code` identifica la categoría, `label` contiene su etiqueta y `count`
  cuenta los registros coincidentes asignados a ella.

## Detalles

### Filtros

Pon los códigos públicos entre comillas simples aunque parezcan números.
Escribe sin comillas los umbrales numéricos. Para un año completo usa un
intervalo que incluya el inicio y excluya el primer día del año
siguiente, como
`"datePublished ge 2024-01-01 and datePublished lt 2025-01-01"`. En
estudios, `datePublished` es la fecha de publicación y `dateBdeCreated`
es la fecha del Banco de Datos. Combina comparaciones con `and`, `or` y
paréntesis.

La disponibilidad de un campo para ordenar o filtrar depende del índice.
Por ejemplo, el CIS rechaza filtros OData sobre `text` en preguntas y
sobre `dateStart`, `dateEnd` y `points` en series. Usa `search` para
buscar enunciados. Para las fechas y puntos de las series puedes filtrar
en R después de recuperar los resultados. La guía desarrolla la sintaxis
con más ejemplos.

### Recuentos por faceta

Las facetas cuentan todos los registros que cumplen `search` y `filter`,
con independencia de la página solicitada y de cuántas filas se
descarguen. Con `all_pages = TRUE`, el paquete solicita los recuentos en
la primera llamada. Un registro puede pertenecer a varias categorías, de
modo que la suma de los recuentos puede superar `total_count`. El CIS
puede ignorar nombres de vocabulario desconocidos.

Usa el nombre del vocabulario en `aggregations` y el código de la
categoría en `filter`, como en `"taxonomies eq '1000002'"`. Agrupa con
paréntesis las categorías alternativas unidas por `or`. Consulta los
códigos con
[`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md).

## Ver también

[`cis_get_survey()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md),
[`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md),
[Referencia de la API del
CIS](https://www.cis.es/o/opendata/docs?lang=es)

## Ejemplos

``` r
if (FALSE) { # \dontrun{
result <- cis_search_surveys(
  filter = "datePublished ge 2024-01-01 and datePublished lt 2025-01-01",
  fields = c("code", "title"),
  aggregations = c("surveyType", "subjectIndex"),
  page_size = 1
)
result$results
result$aggregations

cis_search_surveys(filter = "taxonomies eq '1000002'", page_size = 5)
cis_search_questions(search = '"estado civil"', page_size = 5)
} # }
```
