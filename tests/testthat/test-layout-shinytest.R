# Shinytest2 test for the layout example app.
#
# Checks that the app runs without Bootstrap and that its inputs drive its
# outputs in a real browser.

skip_if_not_installed("shinytest2")
skip_if_not_installed("chromote")

tryCatch(
  chromote::find_chrome(),
  error = function(e) {
    testthat::skip("Chromium not found — run shinytest2::install_chromium()")
  }
)

app_dir <- system.file("examples/layout", package = "shinyds")
if (nchar(app_dir) == 0) {
  testthat::skip("Package not installed")
}

test_that("layout app runs without Bootstrap and reacts to its inputs", {
  app <- shinytest2::AppDriver$new(
    app_dir,
    name = "layout",
    load_timeout = 20000,
    timeout = 10000
  )
  withr::defer(app$stop())
  app$wait_for_idle()

  bootstrap <- app$get_js(
    "[...document.styleSheets].some(s => /bootstrap/i.test(s.href || ''))"
  )
  expect_false(bootstrap)

  expect_identical(app$get_value(input = "variable"), "eruptions")
  expect_identical(app$get_value(output = "n"), "272")
  expect_identical(app$get_value(output = "mean"), "3.5")

  app$run_js('document.querySelector("input[value=\'waiting\']").click()')
  app$wait_for_idle()

  expect_identical(app$get_value(input = "variable"), "waiting")
  expect_identical(app$get_value(output = "mean"), "70.9")

  logs <- app$get_logs()
  problems <- grepl(
    "404|Failed to load|error",
    logs$message,
    ignore.case = TRUE
  )
  expect_false(
    any(problems),
    label = paste(
      "Unexpected errors in app logs:\n",
      paste(logs$message[problems], collapse = "\n")
    )
  )
})
