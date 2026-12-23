# Old Faithful - Designsystemet edition, with bslib
# Run with: shiny::runApp(system.file("examples/faithful", package = "shinyds"))
#
# The same dashboard as the `layout` example, laid out with bslib instead of
# plain CSS: bslib::page_sidebar() for the header and sidebar, and
# layout_column_wrap() for the cards. Compare the two to see what Bootstrap
# changes; see "What Bootstrap changes" in vignette("getting-started").

library(shiny)
library(shinyds)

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

ui <- bslib::page_sidebar(
  title = tags$div(
    ds_heading("Old Faithful Geyser", level = 1, size = "lg"),
    ds_paragraph(
      "Eruptions in Yellowstone National Park, laid out with bslib.",
      size = "sm"
    )
  ),
  sidebar = bslib::sidebar(
    width = 288,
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
  use_designsystemet(),
  bslib::layout_column_wrap(
    width = "12rem",
    fill = FALSE,
    stat_card("Observations", "n"),
    stat_card("Mean", "mean"),
    stat_card("Median", "median"),
    stat_card("Standard deviation", "sd")
  ),
  bslib::layout_column_wrap(
    width = "22rem",
    fill = FALSE,
    ds_card(ds_card_block(
      ds_heading("Distribution", level = 2, size = "sm"),
      plotOutput("hist", height = "320px")
    )),
    ds_card(ds_card_block(
      ds_heading("Quantiles", level = 2, size = "sm"),
      uiOutput("quantiles")
    ))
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
