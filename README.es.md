# opencis <img src="man/figures/logo.png" align="right" height="139" alt="" />

[Read in English](README.md)

<!-- badges: start -->
[![Versión en CRAN](https://www.r-pkg.org/badges/version/opencis)](https://CRAN.R-project.org/package=opencis)
[![Comprobaciones del paquete](https://github.com/hmeleiro/opencis/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/hmeleiro/opencis/actions/workflows/R-CMD-check.yaml)
[![Licencia GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![Spain Electoral Project](https://img.shields.io/badge/Spain%20Electoral-Project-red?style=flat-square)](https://spainelectoralproject.com)
<!-- badges: end -->

Busca e importa datos del Centro de Investigaciones Sociológicas (CIS) desde R.
El paquete permite consultar estudios, preguntas, series y taxonomías del
catálogo e importar los microdatos de los estudios.

## Instalación

Instala la versión publicada desde CRAN.

```r
install.packages("opencis")
```

Para instalar la versión de desarrollo desde GitHub, usa `remotes`.

```r
remotes::install_github("hmeleiro/opencis")
```

## Uso

### Buscar con la API pública del CIS

```r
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

- `search` busca texto. `filter` restringe los resultados por código, fecha,
  tamaño muestral o categoría taxonómica, según el recurso.
- `aggregations` devuelve recuentos por categoría para todos los resultados
  que coinciden con la consulta. El ejemplo recupera cinco estudios y
  devuelve los recuentos por tipo y ámbito de todos los estudios coincidentes.
- `cis_search_questions()` y `cis_search_series()` comparten la misma
  interfaz. En la consulta usa nombres del CIS como `datePublished`.
  La columna correspondiente en R es `date_published`.

La [guía de uso](vignettes/usage-es.Rmd) explica los operadores, las fechas,
las facetas, la selección de campos, la paginación y las diferencias entre
recursos. El CIS publica la [especificación de la API](https://www.cis.es/o/opendata/docs?lang=es).

### Consultar fichas y descargar datos

```r
cis_get_survey("3584", nested_fields = "documents")$documents[[1]]
cis_get_question("2380/0/0058", nested_fields = "survey")
cis_get_taxonomy("subjectIndex")

data <- read_cis("3584")
dictionary <- get_data_dictionary(data)
study_metadata <- cis_get_survey_metadata("3584")
series_values <- cis_get_series_data("E.1.03.04.054")
```

`read_cis()` lee el archivo SPSS del ZIP público y conserva sus etiquetas
y los valores perdidos definidos por el usuario. Usa `download_study()`
para guardar el ZIP en disco.

### De dónde obtiene los datos cada función

| Funciones | Fuente de datos |
|:---|:---|
| `cis_search_surveys()`, `cis_search_questions()`, `cis_search_series()`, `cis_get_survey()`, `cis_get_question()`, `cis_get_series()`, `cis_list_taxonomies()`, `cis_get_taxonomy()` | API pública del catálogo v1.0. |
| `cis_get_survey_metadata()`, `cis_get_series_data()` | API del catálogo y servicio oficial de datos v2 enlazado desde la ficha. |
| `read_cis()`, `download_study()` | Consulta del catálogo y descarga directa del ZIP público, normalmente a través de la ficha del estudio. |
| `browse_pdf()` | Abre el enlace público al PDF que proporciona la API si está disponible. También puede abrir un PDF extraído del ZIP. |
| `search_cis()`, `search_all_cis()` | API para las búsquedas ordinarias de estudios con el orden estándar. Catálogo HTML para las rutas de compatibilidad restantes, incluidas las consultas con `*` y las búsquedas de preguntas y series. |
| `get_metadata()` | API si puede reproducir la salida histórica de dos columnas. En otros casos, ficha HTML del estudio. |
| `get_data_dictionary()`, `cache_info()`, `clear_cache()` | Operaciones locales. |

Para código nuevo usa las funciones de la API. Las funciones de compatibilidad
conservan las firmas y los formatos de salida de los scripts existentes.
La guía explica las diferencias y cómo migrar las consultas.
