# Import observations from a CIS time series

Import observations from a CIS time series

## Usage

``` r
cis_get_series_data(code, language = "es-ES")
```

## Arguments

- code:

  A public CIS code. Use character strings for question and series
  codes, including any slashes, dots, or leading zeros.

- language:

  Language of the CIS response. Defaults to `"es-ES"`. Other values are
  `"en-US"`, `"fr-FR"`, `"ca-ES"`, `"eu-ES"` and `"gl-ES"`.

## Value

A tibble with one row per measurement and response category.

## Details

Supports single-variable series in the CIS linked data service. A
monthly date is represented by the first of the month. The original date
and value are also available. Rows marked `(N)` are sample counts.
