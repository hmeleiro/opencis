# Vaciar la caché de sesión de opencis

Borra la caché en memoria de
[`read_cis`](https://opencis.spainelectoralproject.com/es/reference/read_cis.md),
la caché HTTP de disco y las sesiones HTTP con sus cookies. La siguiente
consulta puede obtener datos nuevos o iniciar una nueva verificación del
CIS.

## Uso

``` r
clear_cache(disk = TRUE)
```

## Argumentos

- disk:

  Valor lógico. Con `TRUE`, el valor predeterminado, borra también las
  entradas de la caché HTTP de disco. Usa `FALSE` para conservar las
  respuestas entre sesiones.

## Valor

`NULL`, de forma invisible.
