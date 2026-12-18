# A toggle group added by renderUI() after the session has started, so its
# script takes the "already connected" path instead of waiting for
# shiny:sessioninitialized.

library(shiny)
library(shinyds)

ui <- tagList(use_designsystemet(), uiOutput("dynamic"))

server <- function(input, output, session) {
  output$dynamic <- renderUI({
    ds_toggle_group(
      "dyn_mode",
      tags$button(
        class = "ds-button",
        `aria-checked` = "false",
        value = "list",
        "List"
      ),
      # legacy aria-pressed is converted to aria-checked in R
      tags$button(
        class = "ds-button",
        `aria-pressed` = "true",
        value = "grid",
        "Grid"
      ),
      label = "Dynamic mode"
    )
  })
}

shinyApp(ui, server)
