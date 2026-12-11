# Bilingual documentation

From the package root, run `Rscript pkgdown/build-bilingual.R` to build both
languages in `docs/`. The GitHub Pages workflow runs the same command.

| Content | English | Español |
|---|---|---|
| Home | `README.md` | `README.es.md` |
| Guide | `vignettes/usage.Rmd` | `vignettes/usage-es.Rmd` |
| Changelog | `NEWS.md` | `NEWS.es.md` |
| Reference | Roxygen comments in `R/` and generated `man/*.Rd` | `pkgdown/es/man/*.Rd` |

Keep the Spanish reference filename the same as the English topic. Translate
the title, argument descriptions, results, details and examples. The build
inherits topic names, aliases and function signatures from the English Rd
files and checks that every topic and argument has a Spanish counterpart.

## Compilación local

Ejecuta `Rscript pkgdown/build-bilingual.R` desde la raíz para generar los
dos idiomas en `docs/`. Las firmas de la referencia se toman de la
documentación original. Al añadir una función, añade también la traducción
de su ficha en `pkgdown/es/man/`.
