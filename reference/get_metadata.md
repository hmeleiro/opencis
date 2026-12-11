# Get metadata of a CIS study

Retrieves the technical metadata of a CIS study, including study dates,
type, country, author, and thematic indices. Uses the public API where
the catalogue fields reproduce this output. Otherwise reads the study's
HTML page, for example to preserve the site's formatting for publication
references. Use
[`cis_get_survey()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md)
for catalogue fields and
[`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey_metadata.md)
for structured questionnaires, variables and samples from the linked
data service.

## Usage

``` r
get_metadata(study_code)
```

## Arguments

- study_code:

  A string with the study code.

## Value

A tibble with two columns: `field` and `value`.

## Examples

``` r
if (interactive()) {
# Get metadata for study 3328
meta <- get_metadata("3328")
print(meta)

# Access a specific field
meta$value[meta$field == "Tipo de estudio"]
}
```
