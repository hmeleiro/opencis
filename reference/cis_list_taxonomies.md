# List CIS taxonomy vocabularies and categories

List CIS taxonomy vocabularies and categories

## Usage

``` r
cis_list_taxonomies(language = "es-ES")

cis_get_taxonomy(vocabulary, language = "es-ES")
```

## Arguments

- language:

  Language of the CIS response. Defaults to `"es-ES"`. Other values are
  `"en-US"`, `"fr-FR"`, `"ca-ES"`, `"eu-ES"` and `"gl-ES"`.

- vocabulary:

  Public code from `cis_list_taxonomies()`.

## Value

A tibble with one row per vocabulary for `cis_list_taxonomies()`, or one
row per category for `cis_get_taxonomy()`. Category rows contain
vocabulary code and name, category code and name, parent code, and depth
(zero at the root).
