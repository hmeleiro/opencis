# Search the public CIS catalogue API

Search the public CIS catalogue API

## Usage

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

## Arguments

- search:

  Optional Lucene-style text query. Use double quotes within the query
  for phrases, `+` for required terms and `-` for excluded terms.

- filter:

  Optional OData-style condition on indexed fields, e.g.
  `"code eq '3584'"`. A result must satisfy both `search` and `filter`
  when both are supplied.

- sort:

  Optional comma-separated order in `field:asc` or `field:desc` form.
  The API uses relevance when this argument is omitted.

- page:

  First page to request (one-based).

- page_size:

  Page size, from 1 to 100.

- fields, restrict_fields:

  Character vectors of public API field names to keep or exclude. Use
  the CIS spelling, such as `datePublished`. For a requested relation,
  include its name in `fields` as well as `nested_fields` when you
  supply an explicit selection.

- nested_fields:

  Character vector of relations to request. Studies support
  `taxonomies`, `questions`, `documents`, `series` and `all`. Questions
  support `taxonomies` and `survey`. Series support `taxonomies` and
  `surveys`.

- aggregations:

  Character vector of vocabulary names for which to count matching
  records by category, e.g. `c("surveyType", "scope")`. See
  [`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md)
  for the available vocabularies.

- language:

  Language of the CIS response. Defaults to `"es-ES"`. Other values are
  `"en-US"`, `"fr-FR"`, `"ca-ES"`, `"eu-ES"` and `"gl-ES"`.

- all_pages:

  Fetch all pages from `page` when `TRUE`.

## Value

A named list of three tibbles.

- `results` contains one row per retrieved record. Columns use
  snake_case and relations are list-columns of tibbles.

- `pagination` gives the requested page, page size, last page and
  `total_count` across the full query. With `all_pages = TRUE`, the
  function warns if a later page fails, returns the rows already
  collected, and sets `complete = FALSE` and `next_page` to the page to
  retry. On a successful single-page request, `complete` is true even
  when `next_page` indicates another page is available.

- `aggregations` contains one row per returned vocabulary and category.
  `code` identifies the category, `label` names it and `count` counts
  matching records assigned to it.

## Details

### Filters

Put public codes in single quotes even when they look numeric. Use
unquoted numbers for numeric thresholds. For a full calendar year, use a
half-open date interval such as
`"datePublished ge 2024-01-01 and datePublished lt 2025-01-01"`. In
study searches, `datePublished` is the publication date and
`dateBdeCreated` is the Banco de Datos date. Combine comparisons with
`and`, `or` and parentheses.

A result field can be unavailable for filtering or sorting. For example,
the CIS rejects OData filters on `text` for questions and on
`dateStart`, `dateEnd` and `points` for series. Use `search` for
question wording. Series dates and points can be filtered in R after
retrieval. See the usage vignette for the syntax and more examples.

### Facet counts

Facets count all records that match `search` and `filter`, regardless of
the requested page or number of rows downloaded. With
`all_pages = TRUE`, the package requests counts on the first fetch only.
A record can belong to several categories, so adding counts can exceed
`total_count`. Unknown vocabulary names can be ignored by the CIS.

Use the vocabulary name in `aggregations` and the category code in
`filter`, such as `"taxonomies eq '1000002'"`. Use parentheses around
alternative category conditions joined with `or`. See
[`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md)
to look up valid category codes.

## See also

[`cis_get_survey()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md),
[`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md),
[CIS API reference](https://www.cis.es/o/opendata/docs?lang=es)

## Examples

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
