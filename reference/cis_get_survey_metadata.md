# Get metadata from a study's linked CIS data service

Get metadata from a study's linked CIS data service

## Usage

``` r
cis_get_survey_metadata(code, language = "es-ES")
```

## Arguments

- code:

  A public CIS code. Use character strings for question and series
  codes, including any slashes, dots, or leading zeros.

- language:

  Language of the CIS response. Defaults to `"es-ES"`. Other values are
  `"en-US"`, `"fr-FR"`, `"ca-ES"`, `"eu-ES"` and `"gl-ES"`.

## Value

A list of tibbles named `study`, `questionnaires`, `questions`,
`variables`, `samples` and `publications`. Questionnaire IDs link the
corresponding questions, variables and samples. This service supplies
metadata. Use
[`read_cis()`](https://opencis.spainelectoralproject.com/reference/read_cis.md)
for individual survey responses.
