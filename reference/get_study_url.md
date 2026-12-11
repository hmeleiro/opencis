# Get the URL of a CIS study

Retrieves the URL of a specific CIS study using its study ID.

## Usage

``` r
get_study_url(study_code, detail = cis_study_detail(study_code))
```

## Arguments

- study_code:

  A string with the study ID.

- detail:

  Study detail already retrieved from the public API, when available.

## Value

A string with the URL of the study, or NULL if not found.
