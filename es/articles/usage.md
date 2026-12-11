# Guía de uso de opencis

## Instalación

Instala desde CRAN la versión publicada de `opencis`.

``` r

install.packages("opencis")
```

Para instalar la versión de desarrollo desde GitHub, usa `remotes`.

``` r

remotes::install_github("hmeleiro/opencis")
```

Desde R puedes abrir esta guía con
`vignette("usage-es", package = "opencis")` o la versión en inglés con
[`vignette("usage", package = "opencis")`](https://opencis.spainelectoralproject.com/es/articles/usage.md).

## Uso

### Buscar en la API pública del CIS

Usa
[`cis_search_surveys()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md)
para estudios,
[`cis_search_questions()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md)
para preguntas del catálogo y
[`cis_search_series()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md)
para series temporales. Las tres funciones envían una petición POST de
solo lectura con un cuerpo JSON y devuelven una lista de tres tibbles.

| Componente | Contenido |
|:---|:---|
| `results` | Una fila por estudio, pregunta o serie recuperados. |
| `pagination` | Página solicitada, tamaño de página, última página, total de coincidencias e información para reanudar la búsqueda. |
| `aggregations` | Recuentos por categoría taxonómica para todas las coincidencias. La tabla queda vacía si el CIS devuelve la consulta sin facetas. |

Escribe en las consultas los nombres de la API, como `datePublished` y
`sampleSize`. En R las columnas correspondientes son `date_published` y
`sample_size`. La [referencia del
CIS](https://www.cis.es/o/opendata/docs?lang=es) recoge la sintaxis y
los modelos de cada recurso.

#### Buscar texto con `search`

`search` utiliza una sintaxis al estilo de Lucene y busca en el texto
indexado de cada recurso. El CIS documenta los términos sin comillas
como alternativas por defecto. Usa comillas dobles para una frase, `+`
para exigir un término, `-` para excluirlo, `barom*` para buscar por
prefijo y `barometro~` para coincidencias aproximadas. Combina
expresiones con `AND`, `OR` y paréntesis.

Pasa la consulta como una cadena de R. El paquete se encarga de
codificar el JSON. El prefijo `*` de las consultas avanzadas pertenece a
la interfaz antigua del catálogo HTML. Los términos limitados a un campo
dependen de cómo haya indexado el CIS el recurso. En las pruebas en
vivo, `vivienda` y `"estado civil"` encontraron resultados, mientras que
`title:vivienda` y `text:"estado civil"` devolvieron cero en los
recursos correspondientes.

``` r

library(opencis)

cis_search_surveys(search = "+vivienda -alquiler", page_size = 5)$results
cis_search_questions(search = '"estado civil"', page_size = 5)$results
```

#### Restringir resultados con `filter`

`filter` es una expresión al estilo de OData que evalúa el servidor. Si
indicas también `search`, cada resultado debe satisfacer ambas
condiciones. Las comparaciones habituales son `eq`, `ne`, `gt`, `ge`,
`lt` y `le`. Usa `and`, `or` y `not` para combinar expresiones, y
paréntesis para agrupar alternativas.

| Filtro | Ejemplo | Significado |
|:---|:---|:---|
| Código público exacto | `code eq '3584'` | Escribe los códigos entre comillas simples aunque parezcan números. Haz lo mismo con los de preguntas y series, como `'2380/0/0058'` y `'E.1.03.04.054'`. |
| Intervalo de fechas | `datePublished ge 2024-01-01 and datePublished lt 2025-01-01` | Incluye todo 2024. El límite superior es el primer día fuera del intervalo. |
| Umbral numérico | `sampleSize ge 1000` | En una búsqueda de estudios, exige un tamaño muestral de al menos 1.000. Escribe el número sin comillas. |
| Texto en un campo | `contains(title,'vivienda')` | Busca texto en el título. En estudios también funciona `startswith(title,'Barometro')`. |
| Pertenencia a una categoría | `taxonomies eq '1000002'` | Selecciona los resultados asignados a la categoría de estudios cuantitativos. |

En estudios, `datePublished` es la fecha de publicación en el catálogo y
`dateBdeCreated` es la fecha del Banco de Datos que la interfaz de
compatibilidad muestra como fecha del estudio. Para el estudio 3411
fueron el 13 de julio y el 8 de junio de 2023, respectivamente. Elige el
campo de acuerdo con la fecha que quieras consultar.

``` r

studies <- cis_search_surveys(
  filter = paste(
    "datePublished ge 2024-01-01 and datePublished lt 2025-01-01",
    "and sampleSize ge 1000"
  ),
  fields = c("code", "title", "datePublished", "sampleSize"),
  sort = "datePublished:desc",
  page_size = 10
)
studies$results
```

El CIS indexa campos distintos en cada recurso. En las pruebas en vivo,
las preguntas admitieron `datePublished` como filtro aunque la respuesta
omitiera esa columna. El mismo endpoint rechazó
`contains(text,'estado civil')`. Para buscar enunciados, usa `search`.
Las series devuelven `date_start`, `date_end` y `points`, pero el
servidor rechazó los filtros sobre `dateStart`, `dateEnd` y `points`.
Para aplicar esos criterios, recupera los resultados relevantes y filtra
las columnas en R. En una consulta de estudios,
`endswith(title,'vivienda')` devolvió HTTP 400, aunque el CIS incluye
esa función en la especificación.

``` r

series <- cis_search_series(
  search = '"estado civil"',
  fields = c("code", "title", "dateEnd", "points"),
  all_pages = TRUE
)
if (series$pagination$complete) {
  subset(series$results, date_end >= as.Date("2024-01-01") & points >= 10)
}
```

#### Filtrar y contar categorías taxonómicas

Un vocabulario agrupa categorías. Por ejemplo, `surveyType` es el
vocabulario de tipos de estudio y `1000002` es el código de la categoría
de estudios cuantitativos.
[`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md)
lista los vocabularios y
[`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md)
devuelve los códigos, las etiquetas y los códigos de las categorías
padre. Puedes reutilizar estos códigos de texto entre idiomas.

``` r

cis_list_taxonomies()
cis_get_taxonomy("surveyType")
cis_get_taxonomy("scope")

# Estudios cuantitativos clasificados por el CIS en política o economía
cis_search_surveys(
  filter = paste(
    "taxonomies eq '1000002'",
    "and (taxonomies eq '7000001' or taxonomies eq '7000066')"
  ),
  fields = c("code", "title"),
  page_size = 5
)$results
```

Usa una expresión `taxonomies eq '<código>'` por categoría. Para aceptar
cualquiera de varias categorías, agrupa las alternativas con `or` entre
paréntesis. Combina condiciones o grupos separados con `and`. Escribe el
código de categoría en `filter` y el nombre del vocabulario en
`aggregations`.

`aggregations` pide al servidor un recuento por categoría de los
registros que coinciden con la consulta. Puedes solicitar uno o varios
vocabularios de esta lista:

- `surveyType`, `interviewType`, `scope`, `universe`, `subjectIndex`
- `collections`, `order`, `sex`, `descriptors`, `series`

El servidor puede ignorar nombres desconocidos sin avisar. La tabla
contiene una fila por categoría devuelta, con `vocabulary`,
`vocabulary_label`, `type`, `code`, `label` y `count`. El valor
`type = "terms"` indica un recuento por categoría. `count` cuenta
estudios, preguntas o series según el endpoint. Para obtener el árbol
completo, incluidas las categorías que no aparecen en los resultados,
usa
[`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md).

El servidor calcula los recuentos sobre todos los registros que cumplen
`search` y `filter`, antes de paginar. Basta con pedir `page_size = 1`
para obtenerlos. Si solicitas la misma faceta en varias páginas, cuenta
la respuesta una sola vez. Un estudio puede pertenecer a varias
categorías, de modo que la suma de `count` puede superar
`pagination$total_count`. Al añadir a `filter` el `code` de una fila de
la faceta, todos los recuentos se recalculan sobre el conjunto
restringido.

En una comprobación en vivo del año de publicación 2024, el catálogo
devolvió 62 estudios y las categorías de `subjectIndex` sumaron 312
asignaciones. Al cambiar la página y el tamaño de página, la tabla de
facetas fue idéntica.

``` r

year <- "datePublished ge 2024-01-01 and datePublished lt 2025-01-01"
facets <- cis_search_surveys(
  filter = year,
  aggregations = c("surveyType", "subjectIndex"),
  fields = "code",
  page_size = 1
)
facets$pagination$total_count
facets$aggregations

quantitative <- cis_search_surveys(
  filter = paste(year, "and taxonomies eq '1000002'"),
  aggregations = "subjectIndex",
  fields = "code",
  page_size = 1
)
quantitative$aggregations
```

#### Ordenar, seleccionar columnas y paginar

- `sort` admite criterios `campo:asc` y `campo:desc` separados por
  comas, como `"datePublished:desc,sampleSize:asc"`. Si se omite, la API
  ordena por relevancia. En las pruebas, `score:desc` y el orden de
  series por `dateStart` devolvieron HTTP 400. Para tres estudios
  seleccionados por código, `code:asc` y `code:desc` devolvieron el
  mismo orden, mientras que invertir el sentido de `datePublished`
  invirtió los resultados.
- `fields` selecciona columnas y `restrict_fields` las excluye.
  `nested_fields` pide relaciones, como `documents` de un estudio o
  `survey` de una pregunta. Se devuelven como columnas de listas que
  contienen tibbles. Si seleccionas campos explícitamente, incluye el
  nombre de la relación en ambos argumentos para conservarla. La
  selección de columnas mantiene el total de resultados y los recuentos
  por faceta.
- `page` empieza en 1 y `page_size` es 20 por defecto, con un máximo
  de 100. `all_pages = TRUE` recorre las páginas desde `page` y solicita
  las facetas en la primera llamada. Si falla una página posterior, la
  función avisa y devuelve las filas ya recuperadas con
  `pagination$complete = FALSE`. Para continuar usa
  `pagination$next_page` y la misma consulta, el mismo orden y el mismo
  tamaño de página. Una petición correcta de una sola página puede tener
  `complete = TRUE` y un valor en `next_page` si hay más resultados. Si
  falla la primera petición, la función devuelve un error.
- `language` controla los textos y etiquetas que el CIS tenga
  traducidos. El idioma predeterminado es `"es-ES"`. Los códigos de
  recursos y categorías permiten identificar el mismo registro en
  distintos idiomas.

``` r

attachments <- cis_search_surveys(
  filter = "code eq '3584'",
  fields = c("code", "documents"),
  nested_fields = "documents"
)
attachments$results$documents[[1]]
```

### Fuentes de datos y compatibilidad

| Funciones | Peticiones y fuente de datos |
|:---|:---|
| [`cis_search_surveys()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md), [`cis_search_questions()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md), [`cis_search_series()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md) | POST de solo lectura a la API pública del catálogo v1.0. |
| [`cis_get_survey()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md), [`cis_get_question()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md), [`cis_get_series()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md), [`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md), [`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md) | GET a la API pública del catálogo v1.0. |
| [`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey_metadata.md), [`cis_get_series_data()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_series_data.md) | Consulta del catálogo y GET al servicio oficial de datos v2 en la URL `dataURL`. La segunda función lee observaciones agregadas de series de una sola variable. |
| [`read_cis()`](https://opencis.spainelectoralproject.com/es/reference/read_cis.md), [`download_study()`](https://opencis.spainelectoralproject.com/es/reference/download_study.md) | Consulta de la API para localizar el estudio y descarga HTTPS directa del ZIP, normalmente tras leer la ficha web. Si falla la API por un motivo distinto de un 404, pueden recurrir al catálogo web para localizar la ficha. |
| [`browse_pdf()`](https://opencis.spainelectoralproject.com/es/reference/browse_pdf.md) | Consulta de la API para obtener el enlace y apertura del PDF público en el navegador. Si se busca por un nombre personalizado o falta un enlace único, recupera el ZIP y abre el archivo extraído. |
| [`get_metadata()`](https://opencis.spainelectoralproject.com/es/reference/get_metadata.md) | API del catálogo cuando sus campos permiten reproducir el formato histórico de `field` y `value`. En otros casos, lee la ficha HTML, por ejemplo para conservar la presentación de las referencias bibliográficas. |
| [`search_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_cis.md), [`search_all_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_all_cis.md) | API del catálogo para búsquedas ordinarias de estudios con los criterios de orden estándar. Catálogo HTML para consultas con `*`, búsquedas antiguas de preguntas y series y otros valores de ordenación. |
| [`get_data_dictionary()`](https://opencis.spainelectoralproject.com/es/reference/get_data_dictionary.md), [`cache_info()`](https://opencis.spainelectoralproject.com/es/reference/cache_info.md), [`clear_cache()`](https://opencis.spainelectoralproject.com/es/reference/clear_cache.md) | Operaciones locales sobre los datos ya cargados o sobre la caché. |

Para código nuevo, usa las funciones de la API. Las funciones antiguas
conservan las firmas y los resultados planos que esperan los scripts
existentes. Las búsquedas ordinarias de estudios ya usan la API, y los
resultados de series de la API incluyen código, fechas de inicio y fin,
número de puntos y URL de la serie.

Para preguntas, la API devuelve el enunciado y, si se solicita, el
estudio asociado. Omite la fecha y el enlace individual que figuraban en
la ficha del resultado del catálogo web. El catálogo antiguo también
tiene campos propios, como `surveyCodeNumber`. Estas diferencias de
cobertura siguen existiendo, aunque el lector del catálogo HTML devolvió
cero resultados en las búsquedas de preguntas, series y sintaxis
avanzada que probamos.

La API devuelve los resultados en `$results` y aplica su propio orden de
relevancia. Tras migrar una consulta, puede cambiar el primer resultado.

| Uso anterior | Equivalente en la API o migración |
|:---|:---|
| Buscar estudios con `q` | Pasa el texto a `cis_search_surveys(search = ...)` y usa `$results`. |
| Acotar las búsquedas ordinarias de estudios con `from` y `to` | Filtra por `dateBdeCreated` para usar la misma definición de fecha. Aplica `lt` al día siguiente de la fecha de fin inclusiva. |
| Buscar un resultado por código conocido | Usa [`cis_get_survey()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md), [`cis_get_question()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md) o [`cis_get_series()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md). |
| Buscar varios códigos concretos | Une expresiones como `code eq '2610' or code eq '2829'` en `filter`. |
| Recuperar todas las páginas | Indica `all_pages = TRUE` y comprueba `$pagination$complete`. |

### Leer los microdatos de un estudio en R

[`read_cis()`](https://opencis.spainelectoralproject.com/es/reference/read_cis.md)
localiza el estudio, descarga su ZIP público e importa el archivo SPSS
como un tibble etiquetado mediante `haven`.

``` r

df <- read_cis(3411)
print(df)
```

### Consultar el diccionario de variables

Después de cargar los datos con
[`read_cis()`](https://opencis.spainelectoralproject.com/es/reference/read_cis.md),
usa
[`get_data_dictionary()`](https://opencis.spainelectoralproject.com/es/reference/get_data_dictionary.md)
para obtener el nombre y la etiqueta de cada variable, junto con las
etiquetas de sus valores.

``` r

df <- read_cis(3328)
dict <- get_data_dictionary(df)
print(dict)

# Buscar una palabra en las etiquetas
dict[grepl("sexo", dict$label, ignore.case = TRUE), ]

# Ver las etiquetas de los valores de SEXO
dict$value_labels[[which(dict$variable == "SEXO")]]
```

### Consultar los metadatos de un estudio

Usa
[`cis_get_survey()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md)
para los metadatos del catálogo y
[`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey_metadata.md)
para las tablas de cuestionarios, variables y muestras.
[`get_metadata()`](https://opencis.spainelectoralproject.com/es/reference/get_metadata.md)
conserva el formato histórico de dos columnas (`field`, `value`) y
utiliza la API o la ficha HTML del estudio.

``` r

meta <- get_metadata(3328)
print(meta)
```

### Guardar el ZIP en disco

[`download_study()`](https://opencis.spainelectoralproject.com/es/reference/download_study.md)
guarda el ZIP en el directorio indicado para que puedas conservar los
archivos originales.

``` r

# Guardar en el directorio de trabajo
path <- download_study(3328)
cat("Guardado en", path, "\n")

# Guardar en un directorio concreto
path <- download_study(3328, destdir = "data/raw")
cat("Guardado en", path, "\n")
```

### Abrir el cuestionario o la ficha técnica

[`browse_pdf()`](https://opencis.spainelectoralproject.com/es/reference/browse_pdf.md)
abre el PDF público que identifica en la API. También puede extraer un
PDF del ZIP. Usa `wanted_file = "cues"` para el cuestionario, que es el
valor predeterminado, y `wanted_file = "ft"` para la ficha técnica.

``` r

browse_pdf(3328)
browse_pdf(3328, wanted_file = "ft")
```
