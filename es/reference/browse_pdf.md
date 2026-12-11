# Abrir el cuestionario o la ficha técnica de un estudio del CIS

Abre un PDF asociado al estudio en el navegador predeterminado.

## Uso

``` r
browse_pdf(study_code, wanted_file = "cues")
```

## Argumentos

- study_code:

  Cadena de texto con el código del estudio.

- wanted_file:

  Palabra clave para buscar en el nombre del PDF. Usa `"cues"` para el
  cuestionario y `"ft"` para la ficha técnica. El valor predeterminado
  es `"cues"`.

## Valor

Abre el PDF en el navegador y devuelve `NULL` de forma invisible.

## Detalles

Usa el enlace público del PDF que ofrece la API cuando coincide un único
documento. También puede abrir un PDF extraído del ZIP del estudio.

## Ejemplos

``` r
if (interactive()) {
  # Abrir el cuestionario y la ficha técnica del estudio 3328
  browse_pdf("3328")
  browse_pdf("3328", wanted_file = "ft")
}
```
