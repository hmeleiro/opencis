# Build from the repository root with Rscript pkgdown/build-bilingual.R [destination].

rd_tag <- function(node) attr(node, "Rd_tag")

rd_items <- function(rd, tag) Filter(function(node) identical(rd_tag(node), tag), rd)

translate_reference <- function(source, target) {
  english <- list.files(file.path(source, "man"), pattern = "\\.Rd$", full.names = TRUE)
  spanish <- file.path(source, "pkgdown", "es", "man", basename(english))
  if (any(!file.exists(spanish))) {
    stop("Missing Spanish reference topics: ", paste(basename(spanish[!file.exists(spanish)]),
                                                      collapse = ", "))
  }
  shared <- c("\\docType", "\\name", "\\alias", "\\usage", "\\keyword", "\\concept")
  arguments <- function(rd) {
    items <- unlist(lapply(rd_items(rd, "\\arguments"), rd_items, tag = "\\item"),
                    recursive = FALSE)
    vapply(items, function(item) paste(as.character(item[[1L]]), collapse = ""),
           character(1))
  }
  for (i in seq_along(english)) {
    original <- tools::parse_Rd(english[[i]], encoding = "UTF-8")
    translation <- tools::parse_Rd(spanish[[i]], encoding = "UTF-8")
    original_tags <- vapply(original, rd_tag, character(1))
    translation_tags <- vapply(translation, rd_tag, character(1))
    untranslated <- setdiff(original_tags, c(shared, "TEXT", "COMMENT", translation_tags))
    if (length(untranslated) || !setequal(arguments(original), arguments(translation))) {
      stop("Incomplete Spanish reference topic: ", basename(spanish[[i]]))
    }
    rd <- structure(c(unclass(original[original_tags %in% shared]), unclass(translation)),
                    class = "Rd")
    writeLines(enc2utf8(paste0(as.character(rd), collapse = "")),
               file.path(target, "man", basename(english[[i]])),
               useBytes = TRUE)
  }
}

stage_sources <- function(source, target, language) {
  dir.create(target)
  paths <- c("DESCRIPTION", "NAMESPACE", "R", "man", "vignettes", "pkgdown",
             "_pkgdown.yml", "README.md", "NEWS.md", "LICENSE.md", "inst")
  inputs <- file.path(source, paths)
  if (!all(file.copy(inputs[file.exists(inputs)], target, recursive = TRUE))) {
    stop("Could not stage documentation sources.")
  }
  if (language == "es") {
    overlays <- c("README.es.md", "NEWS.es.md", "vignettes/usage-es.Rmd", "pkgdown/es/LICENSE.md")
    targets <- c("README.md", "NEWS.md", "vignettes/usage.Rmd", "LICENSE.md")
    if (!all(file.copy(file.path(source, overlays), file.path(target, targets), overwrite = TRUE))) {
      stop("Could not stage the Spanish documentation.")
    }
    desc::desc_set(
      Title = "Importar datos del Centro de Investigaciones Sociológicas (CIS)",
      Description = paste(
        "Consulta estudios, preguntas, series y taxonomías del Centro de Investigaciones",
        "Sociológicas (CIS) desde R e importa microdatos de sus estudios."
      ),
      file = file.path(target, "DESCRIPTION")
    )
    translate_reference(source, target)
  }
  unlink(file.path(target, "vignettes", "usage-es.Rmd"))
  home <- file.path(target, "README.md")
  lines <- readLines(home, encoding = "UTF-8")
  lines <- lines[!grepl("^\\[.*\\]\\(README(\\.es)?\\.md\\)$", lines)]
  lines <- sub("vignettes/usage(-es)?\\.Rmd", "articles/usage.html", lines)
  writeLines(lines, home, useBytes = TRUE)
}

build_language <- function(source, target, destination, language, url) {
  stage_sources(source, target, language)
  override <- if (language == "es") {
    yaml::read_yaml(file.path(source, "pkgdown", "es", "_pkgdown.yml"))
  } else list()
  override$destination <- destination
  override$url <- sub("/$", "", url)
  if (language == "es") {
    description <- file.path(target, "DESCRIPTION")
    urls <- desc::desc_get("URL", file = description)
    desc::desc_set(URL = paste(override$url, urls, sep = ", "), file = description)
  }
  locale <- if (.Platform$OS.type == "windows") {
    if (language == "es") "Spanish_Spain.utf8" else "English_United States.utf8"
  } else {
    if (language == "es") "es_ES.UTF-8" else "en_US.UTF-8"
  }
  categories <- c(LC_TIME = locale)
  if (.Platform$OS.type != "windows") categories["LC_MESSAGES"] <- locale
  withr::with_envvar(c(LANGUAGE = language), withr::with_locale(categories, {
    pkgdown::build_site(target, override = override, install = FALSE,
                        new_process = FALSE, preview = FALSE)
  }))
}

link_languages <- function(site, url, pages) {
  add_links <- function(page, language) {
    paths <- c(en = file.path(site, page), es = file.path(site, "es", page))
    path <- paths[[language]]
    doc <- xml2::read_html(path, encoding = "UTF-8")
    menu <- xml2::xml_find_all(doc, "//a[starts-with(@id, 'opencis-language-')]")
    if (!length(menu) && length(xml2::xml_find_all(doc, "//meta[@http-equiv='refresh']"))) {
      return(invisible(NULL))
    }
    if (length(menu) != length(paths)) stop("Missing language selector in ", path)
    if (language == "es") {
      anchors <- xml2::xml_find_all(doc, "//a[@aria-label='anchor']")
      xml2::xml_set_attr(anchors, "aria-label", "Enlace a esta sección")
    }

    head <- xml2::xml_find_first(doc, "//head")
    prefix <- c(en = url, es = paste0(url, "es/"))
    for (locale in names(paths)) {
      node <- xml2::xml_find_first(doc, sprintf("//a[@id='opencis-language-%s']", locale))
      # A deployed 404 page can be shown at an arbitrary URL depth.
      href <- if (page == "404.html") {
        paste0(prefix[[locale]], page)
      } else {
        as.character(fs::path_rel(paths[[locale]], start = dirname(path)))
      }
      xml2::xml_set_attr(node, "href", href)
      xml2::xml_set_attr(node, "lang", locale)
      xml2::xml_set_attr(node, "hreflang", locale)
      if (locale == language) {
        xml2::xml_set_attr(node, "aria-current", "page")
      }
      address <- paste0(prefix[[locale]], sub("(^|/)index\\.html$", "\\1", page))
      xml2::xml_add_child(head, "link", rel = "alternate", hreflang = locale, href = address)
    }
    xml2::write_html(doc, path, encoding = "UTF-8")
  }

  for (page in pages) {
    add_links(page, "en")
    add_links(page, "es")
  }
}

build_bilingual <- function(destination = "docs") {
  source <- fs::path_abs(".")
  output <- fs::path_abs(destination)
  scratch <- withr::local_tempdir(pattern = "opencis-site-")
  site <- file.path(scratch, "site")
  url <- paste0(sub("/+$", "", yaml::read_yaml("_pkgdown.yml")$url), "/")
  build_language(source, file.path(scratch, "en"), site, "en", url)
  english <- list.files(site, "\\.html$", recursive = TRUE)
  build_language(source, file.path(scratch, "es"), file.path(site, "es"), "es", paste0(url, "es/"))
  spanish <- list.files(file.path(site, "es"), "\\.html$", recursive = TRUE)
  if (!setequal(english, spanish)) {
    stop("Unpaired documentation pages. English: ", paste(setdiff(english, spanish), collapse = ", "),
         ". Spanish: ", paste(setdiff(spanish, english), collapse = ", "))
  }
  link_languages(site, url, english)
  writeLines(sub("^https?://([^/]+)/.*$", "\\1", url), file.path(site, "CNAME"))
  file.create(file.path(site, ".nojekyll"))
  fs::dir_copy(site, output, overwrite = TRUE)
}

args <- commandArgs(trailingOnly = TRUE)
build_bilingual(if (length(args)) args[[1L]] else "docs")
