# Registro de cambios

## opencis 0.1.4

Versión CRAN: 2026-10-01

### Mejoras

- Se documentó la sintaxis avanzada de Lucene del CIS que admiten
  [`search_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_cis.md)
  y
  [`search_all_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_all_cis.md).
  Incluye operadores booleanos, frases exactas, exclusiones, intervalos,
  ponderaciones y búsquedas por campo. Para pasar una consulta avanzada
  en `q`, empieza la expresión con `*`. El paquete se encarga de
  codificar la URL.

### Correcciones

- Se corrigió la lectura de resultados de preguntas y series temporales
  después de que el CIS cambiara el orden de sus metadatos. Los
  resultados de series incluyen ahora el campo numérico `data_points`
  del catálogo.
- Se añadieron pruebas de regresión para la lectura de preguntas y
  series y para conservar las expresiones avanzadas al construir las
  URL.

## opencis 0.1.3

### Mejoras

- Las peticiones GET al mismo origen se espacian por defecto al menos un
  segundo en cada sesión de R. Las respuestas HTTP 429 se reintentan
  hasta cinco veces. Se respeta `Retry-After` en segundos o como fecha
  HTTP, o se aplica una espera exponencial con variación aleatoria de
  hasta 60 segundos. Se puede configurar con `opencis.request_interval`
  y `opencis.max_retries`. Las respuestas en caché se recuperan sin
  esperar ni usar la red.
- [`search_all_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_all_cis.md)
  distingue un fallo de petición del final del catálogo. Si la búsqueda
  queda incompleta, avisa y devuelve las filas recuperadas con los
  atributos `complete = FALSE` y `next_page`. Puedes reanudarla con
  `start` y los mismos filtros. Una búsqueda completa tiene
  `complete = TRUE`.

### Correcciones

- [`search_cis()`](https://opencis.spainelectoralproject.com/es/reference/search_cis.md)
  deja de guardar los fallos en memoria, de modo que se puede volver a
  pedir la página. Las respuestas HTTP correctas mantienen la caché de
  disco.
- Se añadieron pruebas del límite de peticiones, el agotamiento de los
  reintentos, `Retry-After`, la verificación del CIS y la recuperación
  de búsquedas incompletas.

## opencis 0.1.2

Versión CRAN: 2026-09-07

### Novedades

- Se incorporó el manejo automático de la verificación del CIS basada en
  una prueba de trabajo. Las peticiones HTTP mantienen la sesión y el
  agente de usuario, conservan las cookies y reintentan la petición
  original después de la verificación.
- Se añadió una caché HTTP persistente para las respuestas correctas del
  CIS, incluidas las páginas del catálogo y de los estudios y las
  descargas ZIP. Por defecto, las entradas caducan a las 24 horas.
  Cuando se alcanza el límite de 512 MB, se eliminan primero las menos
  recientes.
- Se añadió
  [`cache_info()`](https://opencis.spainelectoralproject.com/es/reference/cache_info.md)
  para consultar el directorio, los límites de tamaño y caducidad, el
  número de entradas y el uso de la caché.

### Mejoras

- [`clear_cache()`](https://opencis.spainelectoralproject.com/es/reference/clear_cache.md)
  vacía los resultados en memoria y la caché HTTP persistente y reinicia
  las sesiones HTTP y sus cookies. Usa `clear_cache(disk = FALSE)` para
  conservar la caché de disco.
- La caché excluye las páginas de verificación, las respuestas HTTP
  fallidas y las cabeceras `Set-Cookie`.
- Se añadieron opciones para activar la caché, elegir el directorio y
  configurar la caducidad y el tamaño máximo con `opencis.cache`,
  `opencis.cache_dir`, `opencis.cache_max_age` y
  `opencis.cache_max_size`.
- Se añadieron pruebas de la verificación, la reutilización de sesiones,
  la caché de respuestas, las descargas binarias, el vaciado de la caché
  y la exclusión de respuestas y cabeceras que no deben almacenarse.
- Los ejemplos que requieren una conexión se ejecutan solo en sesiones
  interactivas. Las comprobaciones del paquete pueden ejecutarse aunque
  el CIS no esté disponible.
