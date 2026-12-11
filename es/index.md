# opencis

Busca e importa datos del Centro de Investigaciones Sociológicas (CIS)
desde R. El paquete permite consultar estudios, preguntas, series y
taxonomías del catálogo e importar los microdatos de los estudios.

## Instalación

Instala la versión publicada desde CRAN.

``` r

install.packages("opencis")
```

Para instalar la versión de desarrollo desde GitHub, usa `remotes`.

``` r

remotes::install_github("hmeleiro/opencis")
```

## Uso

### Buscar con la API pública del CIS

``` r

library(opencis)

studies <- cis_search_surveys(
  search = "barometro",
  filter = "datePublished ge 2024-01-01 and datePublished lt 2025-01-01",
  sort = "datePublished:desc",
  fields = c("code", "title", "datePublished"),
  aggregations = c("surveyType", "scope"),
  page_size = 5
)

studies$results
studies$pagination
studies$aggregations
```

- `search` busca texto. `filter` restringe los resultados por código,
  fecha, tamaño muestral o categoría taxonómica, según el recurso.
- `aggregations` devuelve recuentos por categoría para todos los
  resultados que coinciden con la consulta. El ejemplo recupera cinco
  estudios y devuelve los recuentos por tipo y ámbito de todos los
  estudios coincidentes.
- [`cis_search_questions()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md)
  y
  [`cis_search_series()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md)
  comparten la misma interfaz. En la consulta usa nombres del CIS como
  `datePublished`. La columna correspondiente en R es `date_published`.

La [guía de
uso](https://opencis.spainelectoralproject.com/es/articles/usage.md)
explica los operadores, las fechas, las facetas, la selección de campos,
la paginación y las diferencias entre recursos. El CIS publica la
[especificación de la API](https://www.cis.es/o/opendata/docs?lang=es).

### Consultar fichas y descargar datos

``` r

cis_get_survey("3584", nested_fields = "documents")$documents[[1]]
cis_get_question("2380/0/0058", nested_fields = "survey")
cis_get_taxonomy("subjectIndex")

data <- read_cis("3584")
dictionary <- get_data_dictionary(data)
study_metadata <- cis_get_survey_metadata("3584")
series_values <- cis_get_series_data("E.1.03.04.054")
```

[`read_cis()`](https://opencis.spainelectoralproject.com/es/reference/read_cis.md)
lee el archivo SPSS del ZIP público y conserva sus etiquetas y los
valores perdidos definidos por el usuario. Usa
[`download_study()`](https://opencis.spainelectoralproject.com/es/reference/download_study.md)
para guardar el ZIP en disco.

### De dónde obtiene los datos cada función

| Funciones | Fuente de datos |
|:---|:---|
| [`cis_search_surveys()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md), [`cis_search_questions()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md), [`cis_search_series()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md), [`cis_get_survey()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md), [`cis_get_question()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md), [`cis_get_series()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md), [`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md), [`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md) | API pública del catálogo v1.0. |
| [`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey_metadata.md), [`cis_get_series_data()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_series_data.md) | API del catálogo y servicio oficial de datos v2 enlazado desde la ficha. |
| [`read_cis()`](https://opencis.spainelectoralproject.com/es/reference/read_cis.md), [`download_study()`](https://opencis.spainelectoralproject.com/es/reference/download_study.md) | Consulta del catálogo y descarga directa del ZIP público, normalmente a través de la ficha del estudio. |
| [`browse_pdf()`](https://opencis.spainelectoralproject.com/es/reference/browse_pdf.md) | Abre el enlace público al PDF que proporciona la API si está disponible. También puede abrir un PDF extraído del ZIP. |
| [`search_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_cis.md), [`search_all_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_all_cis.md) | API para las búsquedas ordinarias de estudios con el orden estándar. Catálogo HTML para las rutas de compatibilidad restantes, incluidas las consultas con `*` y las búsquedas de preguntas y series. |
| [`get_metadata()`](https://opencis.spainelectoralproject.com/es/reference/get_metadata.md) | API si puede reproducir la salida histórica de dos columnas. En otros casos, ficha HTML del estudio. |
| [`get_data_dictionary()`](https://opencis.spainelectoralproject.com/es/reference/get_data_dictionary.md), [`cache_info()`](https://opencis.spainelectoralproject.com/es/reference/cache_info.md), [`clear_cache()`](https://opencis.spainelectoralproject.com/es/reference/clear_cache.md) | Operaciones locales. |

Para código nuevo usa las funciones de la API. Las funciones de
compatibilidad conservan las firmas y los formatos de salida de los
scripts existentes. La guía explica las diferencias y cómo migrar las
consultas.
