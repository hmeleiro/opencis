# Obtener la URL de un estudio del CIS

Localiza la ficha pública del estudio a partir de su código.

## Uso

``` r
get_study_url(study_code, detail = cis_study_detail(study_code))
```

## Argumentos

- study_code:

  Cadena de texto con el código del estudio.

- detail:

  Detalle del estudio ya recuperado de la API pública, si está
  disponible.

## Valor

La URL del estudio, o `NULL` si no se encuentra en el catálogo web.
