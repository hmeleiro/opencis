# Package index

## Public CIS API

- [`cis_search_surveys()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md)
  [`cis_search_questions()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md)
  [`cis_search_series()`](https://opencis.spainelectoralproject.com/reference/cis_search_surveys.md)
  : Search the public CIS catalogue API
- [`cis_get_survey()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md)
  [`cis_get_question()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md)
  [`cis_get_series()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey.md)
  : Look up a CIS study, question or series by public code
- [`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md)
  [`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/reference/cis_list_taxonomies.md)
  : List CIS taxonomy vocabularies and categories
- [`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/reference/cis_get_survey_metadata.md)
  : Get metadata from a study's linked CIS data service
- [`cis_get_series_data()`](https://opencis.spainelectoralproject.com/reference/cis_get_series_data.md)
  : Import observations from a CIS time series

## Import data

Functions to import CIS study data into R.

- [`read_cis()`](https://opencis.spainelectoralproject.com/reference/read_cis.md)
  : Import a CIS study
- [`download_study()`](https://opencis.spainelectoralproject.com/reference/download_study.md)
  : Download a CIS study ZIP file to disk
- [`get_data_dictionary()`](https://opencis.spainelectoralproject.com/reference/get_data_dictionary.md)
  : Extract a data dictionary from a CIS study data frame
- [`browse_pdf()`](https://opencis.spainelectoralproject.com/reference/browse_pdf.md)
  : Open the questionnaire PDF of a CIS study

## Compatibility interface

Functions that retain the signatures and output layouts used in existing
scripts.

- [`search_cis()`](https://opencis.spainelectoralproject.com/reference/search_cis.md)
  : Search the CIS catalogue with the compatibility interface
- [`search_all_cis()`](https://opencis.spainelectoralproject.com/reference/search_all_cis.md)
  : Paginate the CIS catalogue with the compatibility interface
- [`get_metadata()`](https://opencis.spainelectoralproject.com/reference/get_metadata.md)
  : Get metadata of a CIS study

## Utilities

Helper functions for cache management.

- [`cache_info()`](https://opencis.spainelectoralproject.com/reference/cache_info.md)
  : Inspect the opencis HTTP cache
- [`clear_cache()`](https://opencis.spainelectoralproject.com/reference/clear_cache.md)
  : Clear the opencis session cache
