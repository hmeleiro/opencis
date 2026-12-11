# Consultar la caché HTTP de opencis

Muestra la configuración y el uso de la caché de disco. Está activada
por defecto y conserva durante 24 horas las respuestas correctas del
CIS.

## Uso

``` r
cache_info()
```

## Valor

Una lista con el estado de la caché, su directorio, sus límites, el
número de entradas y su tamaño actual en bytes.

## Detalles

Puedes configurarla con `opencis.cache`, `opencis.cache_dir`,
`opencis.cache_max_age` en segundos y `opencis.cache_max_size` en bytes.
