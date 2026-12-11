# opencis

Search and import data directly to R from the Spanish Sociological
Research Center (CIS). The CIS is a public institution that conducts
electoral and sociological research studies on the Spanish society. The
CIS has a large database of surveys that can be accessed through its
website. The package includes functions to search for surveys, survey
questions and timeseries, and import the data directly to R.

## Installation

You can install the released version of `opencis` from CRAN:

``` r

install.packages("opencis")
```

You can install the development version from GitHub using the `remotes`
package:

``` r

remotes::install_github("hmeleiro/opencis")
```

## Usage

### Search with the public CIS API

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

- `search` finds text. `filter` restricts the matches by code, date,
  sample size or taxonomy category, depending on the resource.
- `aggregations` returns counts by category for the whole matching set.
  The example gets five study rows and counts by study type and scope
  for all matching studies.
- [`cis_search_questions()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md)
  and
  [`cis_search_series()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md)
  use the same search interface. In requests, use the CIS spelling such
  as `datePublished`. The corresponding R column is `date_published`.

The [usage
guide](https://opencis.spainelectoralproject.com/vignettes/usage.Rmd)
explains the operators, date fields, facets, projections, pagination and
differences between resources. See the [CIS API
reference](https://www.cis.es/o/opendata/docs?lang=es) for the published
API contract.

### Retrieve details and data

``` r

cis_get_survey("3584", nested_fields = "documents")$documents[[1]]
cis_get_question("2380/0/0058", nested_fields = "survey")
cis_get_taxonomy("subjectIndex")

data <- read_cis("3584")
dictionary <- get_data_dictionary(data)
study_metadata <- cis_get_survey_metadata("3584")
series_values <- cis_get_series_data("E.1.03.04.054")
```

[`read_cis()`](https://opencis.spainelectoralproject.com/reference/read_cis.md)
reads the public ZIP’s SPSS file and preserves labels and user-defined
missing values. Use
[`download_study()`](https://opencis.spainelectoralproject.com/reference/download_study.md)
to save the ZIP to disk.

### Where the functions get their data

| Functions | Source |
|:---|:---|
| [`cis_search_surveys()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md), [`cis_search_questions()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md), [`cis_search_series()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md), [`cis_get_survey()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md), [`cis_get_question()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md), [`cis_get_series()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md), [`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md), [`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md) | Public catalogue API v1.0. |
| [`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey_metadata.md), [`cis_get_series_data()`](https://opencis.spainelectoralproject.com/reference/cis_get_series_data.md) | Catalogue API followed by the linked official v2 data service. |
| [`read_cis()`](https://opencis.spainelectoralproject.com/reference/read_cis.md), [`download_study()`](https://opencis.spainelectoralproject.com/reference/download_study.md) | Catalogue lookup and direct download of the public ZIP, usually via the study page. |
| [`browse_pdf()`](https://opencis.spainelectoralproject.com/reference/browse_pdf.md) | Opens the API’s public PDF link when available. Can also open a PDF extracted from the downloaded ZIP. |
| [`search_cis()`](https://opencis.spainelectoralproject.com/reference/search_cis.md), [`search_all_cis()`](https://opencis.spainelectoralproject.com/reference/search_all_cis.md) | API for ordinary study searches with standard sorts. HTML catalogue for the other legacy routes, including `*` queries and question and series searches. |
| [`get_metadata()`](https://opencis.spainelectoralproject.com/reference/get_metadata.md) | API when it can reproduce the legacy two-column result, otherwise the HTML study page. |
| [`get_data_dictionary()`](https://opencis.spainelectoralproject.com/reference/get_data_dictionary.md), [`cache_info()`](https://opencis.spainelectoralproject.com/reference/cache_info.md), [`clear_cache()`](https://opencis.spainelectoralproject.com/reference/clear_cache.md) | Local operations. |

For new searches, use the API functions above. The compatibility
functions preserve existing call signatures and result layouts. The
usage guide describes the remaining differences and how to migrate
existing queries.
