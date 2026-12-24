# Layout without Bootstrap
# Run with: shiny::runApp(system.file("examples/layout", package = "shinyds"))
#
# A dashboard laid out with plain CSS grid instead of bslib: a header, a
# sidebar with controls, a row of summary cards and a plot beside a table.
# The UI is a tagList(), so no Bootstrap is loaded; spacing and colours come
# from Designsystemet tokens (--ds-size-*, --ds-color-*). Below 48rem the
# sidebar moves above the content and the cards wrap.
#
# The `faithful` example is the same dashboard laid out with bslib.

library(shiny)
library(shinyds)

layout_css <- "
body { margin: 0; background: var(--ds-color-neutral-background-tinted); }

.app {
  display: grid;
  grid-template-columns: 18rem minmax(0, 1fr);
  grid-template-rows: auto 1fr;
  grid-template-areas: 'header header' 'sidebar main';
  min-height: 100vh;
}
.app-header {
  grid-area: header;
  padding: var(--ds-size-4) var(--ds-size-6);
  background: var(--ds-color-neutral-background-default);
  border-bottom: 1px solid var(--ds-color-neutral-border-subtle);
}
.app-sidebar {
  grid-area: sidebar;
  display: flex;
  flex-direction: column;
  gap: var(--ds-size-6);
  padding: var(--ds-size-6);
  background: var(--ds-color-neutral-background-default);
  border-right: 1px solid var(--ds-color-neutral-border-subtle);
}
.app-main {
  grid-area: main;
  display: flex;
  flex-direction: column;
  gap: var(--ds-size-6);
  padding: var(--ds-size-6);
}
.stats {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(12rem, 1fr));
  gap: var(--ds-size-4);
}
.panels {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(22rem, 100%), 1fr));
  gap: var(--ds-size-4);
}

@media (max-width: 48rem) {
  .app {
    grid-template-columns: minmax(0, 1fr);
    grid-template-rows: auto auto 1fr;
    grid-template-areas: 'header' 'sidebar' 'main';
  }
  .app-sidebar {
    border-right: none;
    border-bottom: 1px solid var(--ds-color-neutral-border-subtle);
  }
}
"

stat_card <- function(title, outputId) {
  ds_card(
    ds_card_block(
      ds_paragraph(title, size = "sm"),
      ds_heading(textOutput(outputId, inline = TRUE), level = 3, size = "lg")
    )
  )
}

variables <- c(
  "Eruption duration (min)" = "eruptions",
  "Waiting time (min)" = "waiting"
)

ui <- tagList(
  use_designsystemet(),
  tags$style(HTML(layout_css)),
  ds_skip_link("Skip to main content", href = "#main"),

  tags$div(
    class = "app",

    tags$header(
      class = "app-header",
      ds_heading("Old Faithful Geyser", level = 1, size = "lg"),
      ds_paragraph(
        "Eruptions in Yellowstone National Park, laid out without Bootstrap.",
        size = "sm"
      )
    ),

    tags$aside(
      class = "app-sidebar",
      ds_radio_group(
        "variable",
        label = "Variable",
        choices = variables,
        selected = "eruptions"
      ),
      ds_field(
        ds_label("Number of bins", `for` = "bins"),
        ds_select("bins", choices = c(10, 20, 30, 40), selected = 20)
      ),
      ds_checkbox("show_mean", label = "Mark the mean", value = TRUE)
    ),

    tags$main(
      id = "main",
      class = "app-main",

      tags$div(
        class = "stats",
        stat_card("Observations", "n"),
        stat_card("Mean", "mean"),
        stat_card("Median", "median"),
        stat_card("Standard deviation", "sd")
      ),

      tags$div(
        class = "panels",
        ds_card(
          ds_card_block(
            ds_heading("Distribution", level = 2, size = "sm"),
            plotOutput("hist", height = "320px")
          )
        ),
        ds_card(
          ds_card_block(
            ds_heading("Quantiles", level = 2, size = "sm"),
            uiOutput("quantiles")
          )
        )
      )
    )
  )
)

server <- function(input, output, session) {
  values <- reactive(faithful[[input$variable %||% "eruptions"]])

  output$n <- renderText(length(values()))
  output$mean <- renderText(round(mean(values()), 1))
  output$median <- renderText(round(median(values()), 1))
  output$sd <- renderText(round(sd(values()), 1))

  output$hist <- renderPlot({
    x <- values()
    n_bins <- as.integer(input$bins %||% 20)

    hist(
      x,
      breaks = seq(min(x), max(x), length.out = n_bins + 1),
      col = "#0062BA",
      border = "white",
      main = NULL,
      xlab = names(variables)[variables == input$variable],
      ylab = "Frequency",
      las = 1
    )
    if (isTRUE(input$show_mean)) {
      abline(v = mean(x), col = "#C01B33", lwd = 2)
    }
  })

  output$quantiles <- renderUI({
    q <- quantile(values(), c(0, 0.1, 0.25, 0.5, 0.75, 0.9, 1))
    ds_table(
      ds_thead(ds_tr(ds_th("Quantile"), ds_th("Value"))),
      ds_tbody(
        lapply(seq_along(q), function(i) {
          ds_tr(ds_td(names(q)[i]), ds_td(round(q[[i]], 1)))
        })
      )
    )
  })
}

shinyApp(ui, server)
