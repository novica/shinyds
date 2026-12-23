# shinyds

<img src="man/figures/logo.svg" alt="shinyds logo" width="180" align="right" style="margin-left:1.5rem;">

## Designsystemet components for Shiny

### Overview

`shinyds` lets you build Norwegian public sector Shiny applications that follow
[Designsystemet](https://designsystemet.no) — the shared design system for Norwegian
government services. Components are accessible, consistently styled, and work with
`input$id` just like native Shiny inputs.

### Installation

#### From CRAN

```r
install.packages("shinyds")
```

#### From GitHub

```r
remotes::install_github("novica/shinyds")
```

#### Which version to install

GitHub releases follow Designsystemet: a new shinyds release is published on GitHub
shortly after each upstream release. The [CRAN policy](https://cran.r-project.org/web/packages/policies.html)
asks for updates no more than every 1–2 months, so only releases with breaking changes are
submitted to CRAN. Install from GitHub to get the latest Designsystemet version.

### Quick start

```r
library(shiny)
library(shinyds)

ui <- tagList(
  use_designsystemet(),
  ds_heading("Hello Designsystemet!", level = 1),
  ds_field(
    ds_label("Your name", `for` = "name"),
    ds_input("name", placeholder = "Enter your name")
  ),
  ds_button("Greet", inputId = "btn", variant = "primary"),
  uiOutput("greeting")
)

server <- function(input, output, session) {
  output$greeting <- renderUI({
    req(input$btn, input$name)
    ds_alert(paste("Hello,", input$name), variant = "success")
  })
}

shinyApp(ui, server)
```

The UI is a plain `tagList()`, so no Bootstrap is loaded and the components look exactly as Designsystemet intends. bslib page functions such as `bslib::page_fluid()` work too, but Bootstrap's CSS then overrides part of Designsystemet's styling; see "What Bootstrap changes" in `vignette("getting-started", package = "shinyds")`.

### Demo

[Old Faithful](https://novica-faitful.share.connect.posit.cloud)

### Getting help

`shinyds` specific questions can be posted to the GitHub [Discussions](https://github.com/novica/shinyds/discussions). 

The broader Designsystemet [community](https://designsystemet.no/en/intro/join-the-community/) has a Slack channel.

