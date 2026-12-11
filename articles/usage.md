# How to use opencis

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

In R, use `vignette("usage-es", package = "opencis")` for the Spanish
guide.

## Usage

### Search the public CIS API

Use
[`cis_search_surveys()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md)
for studies,
[`cis_search_questions()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md)
for catalogue questions and
[`cis_search_series()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md)
for time series. All three send a read-only POST request with JSON and
return three tibbles in a named list.

| Component | What it contains |
|:---|:---|
| `results` | One row per study, question or series retrieved. |
| `pagination` | The requested page, page size, last page, total number of matches and resumption information. |
| `aggregations` | Counts by taxonomy category for all matches. Empty if no facet counts are returned. |

Use the API’s names in requests, such as `datePublished` and
`sampleSize`. The corresponding R columns are `date_published` and
`sample_size`. See the [CIS API
reference](https://www.cis.es/o/opendata/docs?lang=es) for the published
syntax and resource models.

#### Search for text with `search`

`search` is a Lucene-style query across the text indexed for the
resource. The CIS documents unquoted terms as alternatives by default,
double quotes for a phrase, `+` for a required term, `-` for an excluded
term, `barom*` for a prefix, and `barometro~` for approximate matching.
Use `AND`, `OR` and parentheses to combine expressions. Pass the query
directly as an R string. The package handles JSON encoding. There is no
leading `*` marker for advanced queries in this interface.
Field-qualified expressions are also documented by the CIS, but their
matches depend on the index. In the live checks, plain `vivienda` and
`"estado civil"` found results, whereas `title:vivienda` and
`text:"estado civil"` returned none for the corresponding resources.

``` r

library(opencis)

cis_search_surveys(search = "+vivienda -alquiler", page_size = 5)$results
cis_search_questions(search = '"estado civil"', page_size = 5)$results
```

#### Restrict matches with `filter`

`filter` is a single OData-style expression evaluated by the server.
When you supply both arguments, a result must match `search` and satisfy
`filter`. Common comparisons are `eq`, `ne`, `gt`, `ge`, `lt` and `le`.
Combine conditions with `and`, `or` and `not`, using parentheses to
group alternatives.

| Filter | Example | Meaning |
|:---|:---|:---|
| Exact public code | `code eq '3584'` | Use single quotes even for numeric-looking codes. Question and series codes also use strings, such as `'2380/0/0058'` and `'E.1.03.04.054'`. |
| Date range | `datePublished ge 2024-01-01 and datePublished lt 2025-01-01` | Includes all of 2024. The end is the first day outside the range. |
| Numeric threshold | `sampleSize ge 1000` | In a study search, keep samples with at least 1,000 observations. Use an unquoted number. |
| Text within a field | `contains(title,'vivienda')` | Search for text specifically in the title. `startswith(title,'Barometro')` is another supported study example. |
| Taxonomy membership | `taxonomies eq '1000002'` | Keep results assigned to the quantitative-study category. |

In study searches, `datePublished` is the catalogue publication date and
`dateBdeCreated` is the Banco de Datos date used as the study date by
the compatibility interface. For study 3411 these were 13 July 2023 and
8 June 2023, respectively. Use the date field that matches the question
you are asking.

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

The CIS indexes different fields for different resources. In live
checks, questions accepted `datePublished` as a filter without including
that field in the result row. The same endpoint rejected
`contains(text,'estado civil')`. Use `search` for question wording.
Series returned `date_start`, `date_end` and `points` but the server
rejected filters on `dateStart`, `dateEnd` and `points`. For those
criteria, retrieve the matching catalogue rows and filter the returned
columns in R. The server also returned HTTP 400 for
`endswith(title,'vivienda')` in a study search, although the CIS lists
that function in the specification.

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

#### Filter and count taxonomy categories

A vocabulary is a set of categories. For example, `surveyType` is the
study-type vocabulary and `1000002` is the category code for
quantitative studies. Use
[`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md)
to list vocabularies and
[`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md)
to retrieve category codes, labels and parent codes. Codes are strings
and can be reused across response languages.

``` r

cis_list_taxonomies()
cis_get_taxonomy("surveyType")
cis_get_taxonomy("scope")

# Quantitative studies that the CIS classifies as politics or economics
cis_search_surveys(
  filter = paste(
    "taxonomies eq '1000002'",
    "and (taxonomies eq '7000001' or taxonomies eq '7000066')"
  ),
  fields = c("code", "title"),
  page_size = 5
)$results
```

Use one `taxonomies eq '<code>'` for each category. To match any of
several categories, put the `or` alternatives in parentheses. Combine
separate category conditions or groups with `and`. Use the category’s
code in the filter and the vocabulary’s name in `aggregations`.

`aggregations` asks the server to count matching catalogue records by
category. Request one or more of `surveyType`, `interviewType`, `scope`,
`universe`, `subjectIndex`, `collections`, `order`, `sex`, `descriptors`
and `series`. Unknown vocabulary names can be silently ignored by the
server. Each output row is a category bucket with `vocabulary`,
`vocabulary_label`, `type`, `code`, `label` and `count`. Here
`type = "terms"` means a count by category, and `count` counts studies,
questions or series according to the endpoint being used. The response
contains the buckets returned by the CIS. Use
[`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md)
for the full category tree, including categories that did not appear in
the facet table.

The counts apply to the entire set selected by `search` and `filter`
before pagination. Setting `page_size = 1` is enough to get the counts.
Count each facet response once, since requesting it on several pages
gives counts for the same query. One record can belong to multiple
categories, so adding bucket counts can exceed `pagination$total_count`.
To narrow a search after examining its facets, add the chosen bucket’s
`code` to `filter`. All facet counts then reflect the narrower
selection. In a live check for publication year 2024, the catalogue
returned 62 studies and the returned `subjectIndex` buckets summed to
312 category assignments. Changing the page and page size gave the same
facet table.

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

#### Order, project and paginate the results

- `sort` uses comma-separated `field:asc` or `field:desc` terms, such as
  `"datePublished:desc,sampleSize:asc"`. The API uses relevance when
  `sort` is omitted. In live checks `score:desc` and a series sort on
  `dateStart` returned HTTP 400. For three studies selected by code,
  `code:asc` and `code:desc` returned the same order, whereas changing
  the direction of `datePublished` reversed the result.
- `fields` selects columns and `restrict_fields` excludes them.
  `nested_fields` requests relationships such as study `documents` or
  the parent `survey` of a question. Relationships return as
  list-columns of tibbles. With an explicit `fields` selection, include
  the relationship in both arguments if you want to keep it. The
  selection of columns leaves the result total and facet counts
  unchanged.
- `page` starts at 1 and `page_size` defaults to 20 with a maximum of
  100. `all_pages = TRUE` continues from `page` to the last available
       page and requests the facets only on the first fetch. If a later
       fetch fails, the function warns and returns the collected rows
       with `pagination$complete = FALSE`. Resume with
       `pagination$next_page` and the same query, order and page size. A
       successful single-page request can have `complete = TRUE` and a
       `next_page` value when more pages are available. An error on the
       initial request raises an error.
- `language` affects translated labels and text when the CIS has a
  translation. The default is `"es-ES"`. Category and resource codes can
  still be used to match records across languages.

``` r

attachments <- cis_search_surveys(
  filter = "code eq '3584'",
  fields = c("code", "documents"),
  nested_fields = "documents"
)
attachments$results$documents[[1]]
```

### Data sources and compatibility

| Functions | Requests and data source |
|:---|:---|
| [`cis_search_surveys()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md), [`cis_search_questions()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md), [`cis_search_series()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md) | Read-only POST requests to the public catalogue API v1.0. |
| [`cis_get_survey()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md), [`cis_get_question()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md), [`cis_get_series()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md), [`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md), [`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md) | GET requests to the public catalogue API v1.0. |
| [`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey_metadata.md), [`cis_get_series_data()`](https://opencis.spainelectoralproject.com/reference/cis_get_series_data.md) | Catalogue API lookup, then a GET to the official v2 data service at the returned `dataURL`. The latter reads aggregate observations for single-variable series. |
| [`read_cis()`](https://opencis.spainelectoralproject.com/reference/read_cis.md), [`download_study()`](https://opencis.spainelectoralproject.com/reference/download_study.md) | Catalogue API for study details, then a direct HTTPS download of the public ZIP. Usually the package reads the study page to locate the ZIP. It can use the web catalogue to locate the page when the API lookup fails for reasons other than a 404. |
| [`browse_pdf()`](https://opencis.spainelectoralproject.com/reference/browse_pdf.md) | Catalogue API for the document link and the browser opens the public PDF. For a custom filename keyword, or when there is no unique matching PDF link, the function retrieves the ZIP and opens the extracted file locally. |
| [`get_metadata()`](https://opencis.spainelectoralproject.com/reference/get_metadata.md) | Catalogue API when the fields can be mapped to the historical `field` and `value` format. Otherwise reads the study’s HTML page, for example to preserve how the website displays publication references. |
| [`search_cis()`](https://opencis.spainelectoralproject.com/reference/search_cis.md), [`search_all_cis()`](https://opencis.spainelectoralproject.com/reference/search_all_cis.md) | Catalogue API for ordinary study queries with the standard sorts. Advanced queries starting with `*`, legacy question and series searches, and nonstandard sort values use the HTML catalogue. |
| [`get_data_dictionary()`](https://opencis.spainelectoralproject.com/reference/get_data_dictionary.md), [`cache_info()`](https://opencis.spainelectoralproject.com/reference/cache_info.md), [`clear_cache()`](https://opencis.spainelectoralproject.com/reference/clear_cache.md) | Local operations on data already loaded or on the cache. |

The API is the primary interface for new searches. The compatibility
search functions preserve the signatures and flat result layouts used in
existing scripts. The ordinary study path already uses the API, and
series results from the API provide code, start and end dates, point
count and page URL. For questions, the API provides the wording and
optionally the parent study, but omits the old result card’s individual
question URL and date. The legacy catalogue also has web-specific fields
such as `surveyCodeNumber`. These are gaps in equivalence even though
the HTML parser returned no cards for the question, series and advanced
searches tested.

For new code, use API field names and typed category or resource codes.
The API returns `$results` and supplies its own relevance order. In
particular, changing interfaces can change which result is first.

| Previous use | API equivalent or migration |
|:---|:---|
| Search for studies with `q` | Pass the terms to `cis_search_surveys(search = ...)` and use `$results`. |
| Limit ordinary study searches with `from` and `to` | Filter `dateBdeCreated` for the same date meaning. Use `lt` with the day after an inclusive end date. |
| Look up a single result by known code | Use [`cis_get_survey()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md), [`cis_get_question()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md) or [`cis_get_series()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md). |
| Match several explicit codes | Join expressions such as `code eq '2610' or code eq '2829'` in `filter`. |
| Retrieve every page | Set `all_pages = TRUE` and check `$pagination$complete`. |

### Reading study data into R

[`read_cis()`](https://opencis.spainelectoralproject.com/reference/read_cis.md)
locates the study and downloads its public ZIP, then imports the SPSS
file into R as a labelled tibble via `haven`.

``` r

df <- read_cis(3411)
print(df)
```

------------------------------------------------------------------------

### Exploring variables: the data dictionary

After loading a study with
[`read_cis()`](https://opencis.spainelectoralproject.com/reference/read_cis.md),
use
[`get_data_dictionary()`](https://opencis.spainelectoralproject.com/reference/get_data_dictionary.md)
to obtain a tidy tibble with every variable name, its label and its
value labels:

``` r

df   <- read_cis(3328)
dict <- get_data_dictionary(df)
print(dict)

# Find variables whose label contains a keyword
dict[grepl("sexo", dict$label, ignore.case = TRUE), ]

# Inspect value labels for a specific variable
dict$value_labels[[which(dict$variable == "SEXO")]]
```

------------------------------------------------------------------------

### Getting study metadata

Use
[`cis_get_survey()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md)
for catalogue metadata and
[`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey_metadata.md)
for structured questionnaire, variable and sample tables. The
compatibility function
[`get_metadata()`](https://opencis.spainelectoralproject.com/reference/get_metadata.md)
returns the familiar two-column tibble (`field`, `value`) using the API
or the HTML study page.

``` r

meta <- get_metadata(3328)
print(meta)
```

------------------------------------------------------------------------

### Downloading the ZIP file to disk

If you want to keep the raw data files instead of reading them into a
temporary directory, use
[`download_study()`](https://opencis.spainelectoralproject.com/reference/download_study.md).
It saves the ZIP archive to any local folder:

``` r

# Save to the current working directory
path <- download_study(3328)
cat("Saved to:", path, "\n")

# Save to a specific folder
path <- download_study(3328, destdir = "data/raw")
cat("Saved to:", path, "\n")
```

------------------------------------------------------------------------

### Browsing the questionnaire and technical sheet

[`browse_pdf()`](https://opencis.spainelectoralproject.com/reference/browse_pdf.md)
opens the public PDF from the API when it identifies a unique link. It
can also extract and open a PDF bundled inside the study ZIP. The
standard keywords are

- **Questionnaire** (`wanted_file = "cues"`, default)
- **Technical sheet** (`wanted_file = "ft"`)

``` r

# Open the questionnaire for study 3328
browse_pdf(3328)

# Open the technical sheet
browse_pdf(3328, wanted_file = "ft")
```
