#' @title Use thistemplate theme for pkgdown
#'
#' @description
#' This function automatically sets up the `thistemplate` theme for your package's pkgdown site.
#' It will:
#' 1. Create or update `_pkgdown.yml` with the necessary template configuration
#' 2. Add `thistemplate` to the `Config/Needs/website` field in DESCRIPTION
#' 3. Use the package's GitHub URL when available
#'
#' @md
#'
#' @return Invisibly returns `TRUE` after updating the package configuration.
#' @importFrom cli cli_abort cli_alert_success
#' @export
use_thistemplate <- function() {
  desc <- desc::description$new("DESCRIPTION")
  paths <- c("_pkgdown.yml", "inst/pkgdown/_pkgdown.yml")
  path <- if (file.exists(paths[1]) || !file.exists(paths[2])) {
    paths[1]
  } else {
    paths[2]
  }
  site <- if (file.exists(path)) yaml::read_yaml(path) else list()
  if (is.null(site)) {
    site <- list()
  }
  if (!is.list(site) || !is.null(site$template) && !is.list(site$template)) {
    cli_abort("Invalid template configuration in {.file {path}}")
  }

  defaults <- list(
    bootstrap = 5,
    `light-switch` = TRUE,
    package = "thistemplate"
  )
  for (key in names(defaults)) {
    if (is.null(site$template[[key]])) site$template[[key]] <- defaults[[key]]
  }

  urls <- desc$get_urls()
  github <- grep("^https?://github[.]com/[^/]+/[^/]+", urls, value = TRUE)
  if (length(github) && is.null(site$navbar$components$github)) {
    site$navbar$components$github <- list(
      icon = "fab fa-github fa-lg",
      href = github[[1]],
      "aria-label" = "GitHub"
    )
  }
  if (is.null(site$navbar$structure)) {
    site$navbar$structure <- list(
      left = c("articles", "reference", "tutorials", "news"),
      right = if (length(github)) "github" else character()
    )
  }
  right <- site$navbar$structure$right
  if (isTRUE(site$template$`light-switch`) && !"lightswitch" %in% right) {
    site$navbar$structure$right <- c(right, "lightswitch")
  }

  field <- "Config/Needs/website"
  current <- desc$get(field)
  if (is.na(current)) {
    current <- ""
  }
  packages <- trimws(strsplit(current, ",", fixed = TRUE)[[1]])
  packages <- unique(packages[nzchar(packages)])
  if (!any(grepl("^(.*::)?(mengxu98/)?thistemplate($|[@# (])", packages))) {
    packages <- c(packages, "mengxu98/thistemplate")
  }
  desc$set("Config/Needs/website", paste(packages, collapse = ", "))
  yaml::write_yaml(site, path)
  desc$write()
  cli_alert_success("Updated {.file {path}} and {.file DESCRIPTION}")
  invisible(TRUE)
}
