# Custom theme example
# Run with: shiny::runApp(system.file("examples/custom-theme", package = "shinyds"))
#
# www/pink.css is a demo theme generated with the Designsystemet CLI from
# designsystemet.config.json in this folder:
#   npx -y @digdir/designsystemet@<bundled version> \
#     --config designsystemet.config.json -y
# (output: design-tokens-build/pink.css, moved to www/). Use the CLI version
# that matches the bundled CSS; the update workflow does this, see
# UPDATING.md. It defines two
# colours, "pink" (the default colour) and "plum", which replace the default
# theme's "accent", "brand1" and "brand2".
#
# Like any static file in www/, the theme is referenced by its path within
# www/: "pink.css", not "www/pink.css".

library(shiny)
library(bslib)
library(shinyds)

ui <- bslib::page_fluid(
  use_designsystemet(theme = "pink.css"),

  tags$div(
    style = "max-width: 600px; margin: 2rem auto; padding: 1rem;",

    ds_heading("A pink Designsystemet theme", level = 1),
    ds_paragraph(
      "Components below use the colours defined in the custom theme."
    ),

    ds_divider(),

    tags$div(
      style = "display: flex; gap: 0.5rem; flex-wrap: wrap;",
      ds_button("Pink", inputId = "pink", `data-color` = "pink"),
      ds_button("Plum", inputId = "plum", `data-color` = "plum"),
      ds_button("Secondary", variant = "secondary", `data-color` = "pink")
    ),

    tags$div(
      style = "margin-top: 1rem;",
      ds_chip_group(
        "langs",
        ds_chip("R", value = "r", selected = TRUE),
        ds_chip("Python", value = "python")
      )
    ),

    tags$div(
      style = "margin-top: 1rem;",
      ds_tag("pink", color = "pink"),
      ds_tag("plum", color = "plum")
    ),

    ds_divider(),

    ds_alert("Status colours still come from the theme.", variant = "success"),

    verbatimTextOutput("output")
  )
)

server <- function(input, output, session) {
  output$output <- renderPrint({
    list(pink = input$pink, plum = input$plum, langs = input$langs)
  })
}

shinyApp(ui, server)
