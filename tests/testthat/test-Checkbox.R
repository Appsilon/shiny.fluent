extract_checkbox_vignette_app <- function(vignette_path) {
  lines <- readLines(vignette_path, warn = FALSE)
  start <- grep("Checkbox\\(", lines)
  stopifnot(length(start) >= 1)
  fence_starts <- grep("^```r\\s*$", lines)
  fence_ends <- grep("^```\\s*$", lines)
  block_start <- max(fence_starts[fence_starts < start[1]])
  block_end <- min(fence_ends[fence_ends > block_start])
  code <- paste(lines[(block_start + 1):(block_end - 1)], collapse = "\n")

  env <- new.env(parent = asNamespace("shiny.fluent"))
  for (sym in getNamespaceExports("shiny")) {
    assign(sym, getExportedValue("shiny", sym), envir = env)
  }
  for (sym in getNamespaceExports("shiny.fluent")) {
    assign(sym, getExportedValue("shiny.fluent", sym), envir = env)
  }
  eval(parse(text = code), envir = env)
}

assert_checkbox_toggles <- function(app) {
  app$click(selector = ".ms-Checkbox-label")
  expect_false(app$get_value(input = "checkbox"))
  expect_equal(app$get_text("#value"), "FALSE")

  app$click(selector = ".ms-Checkbox-label")
  expect_true(app$get_value(input = "checkbox"))
  expect_equal(app$get_text("#value"), "TRUE")
}

describe("Checkbox with setInput", {
  it("should update input value when clicking Checkbox in topic_react-in-shiny vignette", {
    skip_on_cran()
    vignette_path <- testthat::test_path("../../vignettes/topic_react-in-shiny.Rmd")
    skip_if_not(file.exists(vignette_path), "Vignette source file not available")

    # Arrange
    app <- shinytest2::AppDriver$new(
      extract_checkbox_vignette_app(vignette_path),
      variant = shinytest2::platform_variant()
    )
    withr::defer(app$stop())

    # Act & Assert
    assert_checkbox_toggles(app)
  })

  it("should update input value when using setInput with 0-based index 1", {
    skip_on_cran()

    # Arrange
    app <- shinytest2::AppDriver$new(
      shiny::shinyApp(
        ui = shiny::tagList(
          Checkbox(
            onChange = setInput("checkbox", 1),
            defaultChecked = TRUE,
            label = "Checkbox"
          ),
          shiny::textOutput("value")
        ),
        server = function(input, output) {
          output$value <- shiny::renderText(deparse(input$checkbox))
        }
      ),
      variant = shinytest2::platform_variant()
    )
    withr::defer(app$stop())

    # Act & Assert
    assert_checkbox_toggles(app)
  })
})
