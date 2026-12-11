# Import a CIS study

Locate a study through the public CIS API, download its public microdata
ZIP, and import the SPSS file with its labels and user-defined missing
values.

## Usage

``` r
read_cis(study_code)
```

## Arguments

- study_code:

  A string with the study code.

## Value

A data.frame with the study data.

## Examples

``` r
if (interactive()) {
# If you know the study code you can just read it into R
df <- read_cis("3328")
print(df)

# If you dont know the study code, you can search for a study using search_cis() function:
studies <- search_cis(q = "gastronomia")
print(studies)

df <- read_cis(studies$study[1])
print(df)
}
```
