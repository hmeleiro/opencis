# Índice del paquete

## Public CIS API

- [`cis_search_surveys()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md)
  [`cis_search_questions()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md)
  [`cis_search_series()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md)
  : Buscar en la API pública del catálogo del CIS
- [`cis_get_survey()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md)
  [`cis_get_question()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md)
  [`cis_get_series()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey.md)
  : Consultar un estudio, una pregunta o una serie del CIS por código
- [`cis_list_taxonomies()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md)
  [`cis_get_taxonomy()`](https://opencis.spainelectoralproject.com/es/reference/cis_list_taxonomies.md)
  : Consultar los vocabularios y las categorías de las taxonomías del
  CIS
- [`cis_get_survey_metadata()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_survey_metadata.md)
  : Obtener los metadatos de un estudio desde el servicio de datos
  enlazado por el CIS
- [`cis_get_series_data()`](https://opencis.spainelectoralproject.com/es/reference/cis_get_series_data.md)
  : Importar observaciones de una serie temporal del CIS

## Import data

Functions to import CIS study data into R.

- [`read_cis()`](https://opencis.spainelectoralproject.com/es/reference/read_cis.md)
  : Importar los microdatos de un estudio del CIS
- [`download_study()`](https://opencis.spainelectoralproject.com/es/reference/download_study.md)
  : Guardar en disco el ZIP de un estudio del CIS
- [`get_data_dictionary()`](https://opencis.spainelectoralproject.com/es/reference/get_data_dictionary.md)
  : Extraer el diccionario de variables de un estudio del CIS
- [`browse_pdf()`](https://opencis.spainelectoralproject.com/es/reference/browse_pdf.md)
  : Abrir el cuestionario o la ficha técnica de un estudio del CIS

## Compatibility interface

Functions that retain the signatures and output layouts used in existing
scripts.

- [`search_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_cis.md)
  : Buscar en el catálogo del CIS con la interfaz de compatibilidad
- [`search_all_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_all_cis.md)
  : Paginar el catálogo del CIS con la interfaz de compatibilidad
- [`get_metadata()`](https://opencis.spainelectoralproject.com/es/reference/get_metadata.md)
  : Obtener metadatos de un estudio del CIS en el formato de
  compatibilidad

## Utilities

Helper functions for cache management.

- [`cache_info()`](https://opencis.spainelectoralproject.com/es/reference/cache_info.md)
  : Consultar la caché HTTP de opencis
- [`clear_cache()`](https://opencis.spainelectoralproject.com/es/reference/clear_cache.md)
  : Vaciar la caché de sesión de opencis
