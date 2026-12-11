# Buscar en el catálogo del CIS con la interfaz de compatibilidad

Busca estudios, preguntas o series en el catálogo del CIS. Las consultas
ordinarias de estudios usan la API pública y devuelven hasta 100
resultados por página. Para código nuevo usa
[`cis_search_surveys()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md),
[`cis_search_questions()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md)
o
[`cis_search_series()`](https://opencis.spainelectoralproject.com/es/reference/cis_search_surveys.md).

## Uso

``` r
search_cis(
  start = 1,
  q = "",
  from = NULL,
  to = NULL,
  sort = "relevance",
  catalogo = "estudio",
  ...
)
```

## Argumentos

- start:

  Número entero de la primera página. El valor predeterminado es 1.
  Increméntalo para obtener más resultados.

- q:

  Cadena con una búsqueda simple o una consulta avanzada de Lucene. Las
  consultas avanzadas empiezan por `*`. Escribe el texto directamente y
  el paquete codificará la URL. Por defecto es una cadena vacía.

- from:

  Fecha inicial o `NULL`. Usa el formato `"YYYY-MM-DD"`.

- to:

  Fecha final o `NULL`. Usa el formato `"YYYY-MM-DD"`.

- sort:

  Orden de los resultados. Admite `"publishDate-"`, `"publishDate+"` y
  `"relevance"`, que es el valor predeterminado.

- catalogo:

  Tipo de catálogo. Los valores son `"estudio"`, `"pregunta"` y
  `"serie"`. Por defecto busca estudios.

- ...:

  Argumentos adicionales, sin uso.

## Valor

Un data frame con los resultados de la búsqueda.

## Detalles

El catálogo admite consultas avanzadas de Lucene cuando `q` empieza por
`*`. Puedes usar operadores booleanos, frases exactas, exclusiones,
intervalos, ponderaciones y búsquedas por campo. Por ejemplo,
`*surveyCode:(2610 OR 2829 OR 2956)` busca varios códigos de estudio y
`*title_es_ES:(+barometro +2024 -sanitario)` combina términos
obligatorios y excluidos en el título.

El servidor del CIS interpreta las consultas avanzadas. Una expresión no
válida puede devolver cero resultados y el orden por relevancia puede
diferir del de una búsqueda simple. En las consultas ordinarias de
estudios, `from` y `to` son fechas de estudio inclusivas. `publishDate-`
y `publishDate+` ordenan por fecha de publicación en el catálogo.

Las expresiones avanzadas, las búsquedas de preguntas y series y las
solicitudes con otros valores de ordenación usan el catálogo HTML. El
lector de preguntas de esta interfaz espera la fecha y la URL de la
tarjeta del resultado. El registro de pregunta de la API pública carece
de esas columnas. El CIS documenta los campos del catálogo en
<https://www.cis.es/es/estudios/catalogo>.

## Ejemplos

``` r
if (interactive()) {
  # Buscar estudios por texto y fecha
  studies <- search_cis(q = "postelectoral", from = "2011-01-01", to = "2020-01-01")
  print(studies)

  # Buscar varios códigos con la sintaxis del catálogo web
  studies <- search_cis(q = "*surveyCode:(2610 OR 2829 OR 2956)")
  print(studies)
}
```
