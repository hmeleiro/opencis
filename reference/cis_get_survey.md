# Look up a CIS study, question or series by public code

Look up a CIS study, question or series by public code

## Usage

``` r
cis_get_survey(
  code,
  fields = NULL,
  restrict_fields = NULL,
  nested_fields = NULL,
  language = "es-ES"
)

cis_get_question(
  code,
  fields = NULL,
  restrict_fields = NULL,
  nested_fields = NULL,
  language = "es-ES"
)

cis_get_series(
  code,
  fields = NULL,
  restrict_fields = NULL,
  nested_fields = NULL,
  language = "es-ES"
)
```

## Arguments

- code:

  A public CIS code. Use character strings for question and series
  codes, including any slashes, dots, or leading zeros.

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

- language:

  Language of the CIS response. Defaults to `"es-ES"`. Other values are
  `"en-US"`, `"fr-FR"`, `"ca-ES"`, `"eu-ES"` and `"gl-ES"`.

## Value

A one-row tibble with snake_case column names. Requested relations
appear as list-columns of tibbles. The CIS API can suppress relations
when a field projection excludes them.

## See also

[`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey_metadata.md),
[`cis_get_series_data()`](https://opencis.spainelectoralproject.com/reference/cis_get_series_data.md)
