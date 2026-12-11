# Download and read a CIS study from a given URL

Download and read a CIS study from a given URL

## Usage

``` r
download_file(url, destfile = tempfile(fileext = ".zip"), study_code = NULL)
```

## Arguments

- url:

  A string with the URL of the CIS study page.

- destfile:

  A string with the path where the ZIP file will be saved. Defaults to a
  temporary file.

- study_code:

  Optional public study code used to identify its archive.
