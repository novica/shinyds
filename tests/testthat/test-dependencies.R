# Tests for dependency management

test_that("ds_dependencies returns list of htmlDependency objects", {
  deps <- ds_dependencies()

  expect_type(deps, "list")
  expect_true(length(deps) >= 2)

  for (dep in deps) {
    expect_s3_class(dep, "html_dependency")
  }
})

test_that("use_designsystemet returns tagList with dependencies", {
  result <- use_designsystemet()

  expect_s3_class(result, "shiny.tag.list")
})

test_that("use_designsystemet sets a page font that frameworks override", {
  html <- as.character(use_designsystemet())

  expect_match(
    html,
    ":where(body) { font-family: var(--ds-font-family), sans-serif;",
    fixed = TRUE
  )
})

test_that("use_designsystemet sets the viewport for mobile browsers", {
  head <- as.character(htmltools::renderTags(use_designsystemet())$head)

  expect_match(
    head,
    '<meta name="viewport" content="width=device-width, initial-scale=1"/>',
    fixed = TRUE
  )
})

dep_names <- function(x) {
  vapply(htmltools::findDependencies(x), `[[`, "", "name")
}

test_that("use_designsystemet loads the bundled default theme", {
  names <- dep_names(use_designsystemet())

  expect_true("designsystemet-theme" %in% names)
  expect_true("designsystemet-css" %in% names)
})

test_that("components do not attach a theme", {
  names <- dep_names(ds_button("Test"))

  expect_false(any(startsWith(names, "designsystemet-theme")))
})

test_that("bundled theme and component CSS are separate files", {
  css_dir <- system.file("www/css", package = "shinyds")
  theme <- readLines(file.path(css_dir, "theme.css"), warn = FALSE)
  comps <- readLines(file.path(css_dir, "designsystemet.min.css"), warn = FALSE)

  expect_true(any(grepl("@layer ds.theme.color", theme, fixed = TRUE)))
  expect_false(any(grepl("@layer ds.components", theme, fixed = TRUE)))
  expect_true(any(grepl("@layer ds.components", comps, fixed = TRUE)))
  expect_false(any(grepl("@layer ds.theme.color", comps, fixed = TRUE)))
})

theme_links <- function(theme) {
  ui <- htmltools::tagList(
    use_designsystemet(theme = theme),
    ds_button("Test")
  )
  html <- htmltools::renderDependencies(
    htmltools::resolveDependencies(htmltools::findDependencies(ui))
  )
  links <- regmatches(html, gregexpr('href="[^"]*"', html))[[1]]
  grep("css", links, value = TRUE)
}

test_that("a custom theme replaces the default theme", {
  links <- theme_links("pink.css")

  expect_true('href="pink.css"' %in% links)
  expect_false(any(grepl("theme.css", links, fixed = TRUE)))
  expect_true(any(grepl("designsystemet.min.css", links, fixed = TRUE)))
})

test_that("custom theme URLs keep their folder and stay relative", {
  expect_true('href="css/my-theme.css"' %in% theme_links("css/my-theme.css"))
  expect_true(
    'href="https://cdn.example.org/t/theme.css"' %in%
      theme_links("https://cdn.example.org/t/theme.css")
  )
})

test_that("custom theme URLs keep a query string and fragment", {
  expect_true(
    'href="https://cdn.example.org/theme.css?v=2"' %in%
      theme_links("https://cdn.example.org/theme.css?v=2")
  )
  expect_true('href="pink.css#x"' %in% theme_links("pink.css#x"))
})

test_that("use_designsystemet rejects an invalid theme", {
  expect_error(use_designsystemet(theme = c("a.css", "b.css")), "URL of a CSS")
  expect_error(use_designsystemet(theme = ""), "URL of a CSS")
  expect_error(use_designsystemet(theme = "css/"), "URL of a CSS")
  expect_error(use_designsystemet(theme = NA_character_), "URL of a CSS")
})

test_that("the demo app ships its theme in www/", {
  app_dir <- system.file("examples/custom-theme", package = "shinyds")
  expect_true(file.exists(file.path(app_dir, "www", "pink.css")))
})

test_that("components have dependencies attached", {
  btn <- ds_button("Test", inputId = "btn")
  deps <- htmltools::htmlDependencies(btn)

  expect_true(length(deps) > 0)
})
