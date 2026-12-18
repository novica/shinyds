#' Details/Accordion Component
#'
#' Create an expandable details section using Designsystemet styles.
#'
#' @param summary The summary/title text shown when collapsed
#' @param ... Content shown when expanded
#' @param open If TRUE, the details are initially open
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_details(
#'   summary = "Click to expand",
#'   ds_paragraph("Hidden content goes here.")
#' )
ds_details <- function(summary, ..., open = FALSE, class = NULL) {
  tag <- htmltools::tag(
    "details",
    list(
      class = .ds_classes("ds-details", class),
      open = if (open) NA else NULL,
      htmltools::tag("summary", list(summary)),
      ...
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Dialog Component
#'
#' Create a modal dialog using Designsystemet styles. Place `ds_dialog()` in
#' your UI and open/close it from the server with [show_ds_dialog()] and
#' [hide_ds_dialog()].
#'
#' @param ... Dialog content
#' @param id Dialog ID for opening/closing via [show_ds_dialog()]
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_dialog(
#'   id = "my-dialog",
#'   ds_heading("Dialog Title", level = 2),
#'   ds_paragraph("Dialog content here."),
#'   ds_button("Close", onclick = "this.closest('dialog').close()")
#' )
ds_dialog <- function(..., id = NULL, class = NULL) {
  tag <- htmltools::tag(
    "dialog",
    list(
      id = id,
      class = .ds_classes("ds-dialog", class),
      ...
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Open a dialog from the server
#'
#' Sends a message to the browser to call `showModal()` on a `ds_dialog()`
#' element already present in the UI.
#'
#' @param id The `id` of the `ds_dialog()` to open.
#' @param session Shiny session object.
#'
#' @return Called for side effects.
#' @export
#'
#' @examples
#' \dontrun{
#' observeEvent(input$open_btn, {
#'   show_ds_dialog("confirm-dialog")
#' })
#' }
show_ds_dialog <- function(id, session = shiny::getDefaultReactiveDomain()) {
  session$sendCustomMessage("ds_dialog_show", list(id = id))
}

#' Close a dialog from the server
#'
#' Sends a message to the browser to call `close()` on a `ds_dialog()` element.
#'
#' @param id The `id` of the `ds_dialog()` to close.
#' @param session Shiny session object.
#'
#' @return Called for side effects.
#' @export
#'
#' @examples
#' \dontrun{
#' observeEvent(input$cancel_btn, {
#'   hide_ds_dialog("confirm-dialog")
#' })
#' }
hide_ds_dialog <- function(id, session = shiny::getDefaultReactiveDomain()) {
  session$sendCustomMessage("ds_dialog_hide", list(id = id))
}

#' Dropdown Component
#'
#' Create a dropdown menu using Designsystemet styles.
#'
#' @param trigger The trigger element (usually a button)
#' @param ... Dropdown panel content
#' @param id Optional ID for the dropdown panel. Auto-generated if omitted.
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_dropdown(
#'   trigger = ds_button("Options"),
#'   ds_list(ds_list_item("Edit"), ds_list_item("Delete"))
#' )
ds_dropdown <- function(trigger, ..., id = NULL, class = NULL) {
  panel_id <- id %||% paste0("ds-dropdown-", sample.int(1e6, 1))
  trigger_out <- htmltools::tagAppendAttributes(
    trigger,
    popovertarget = panel_id
  )
  panel <- htmltools::tag(
    "div",
    list(
      id = panel_id,
      class = .ds_classes("ds-dropdown", class),
      popover = NA,
      ...
    )
  )
  result <- htmltools::tagList(trigger_out, panel)
  htmltools::attachDependencies(result, ds_dependencies())
}

#' Search Component
#'
#' Create a search input using Designsystemet styles.
#'
#' @param inputId The input slot for Shiny reactivity
#' @param value Initial value
#' @param placeholder Placeholder text
#' @param size Size variant ("sm", "md", "lg")
#' @param class Additional CSS classes
#' @param ... Additional attributes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_search("search", placeholder = "Search…")
ds_search <- function(
  inputId,
  value = "",
  placeholder = NULL,
  size = NULL,
  class = NULL,
  ...
) {
  tag <- htmltools::tag(
    "div",
    list(
      class = .ds_classes("ds-search", class),
      `data-size` = size,
      htmltools::tag(
        "input",
        list(
          id = inputId,
          name = inputId,
          class = "ds-input ds-shiny-input",
          type = "search",
          value = value,
          placeholder = placeholder,
          ...
        )
      )
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Toggle Group Component
#'
#' Create a toggle button group using Designsystemet styles. One button is
#' selected at a time; the input value is the selected button's `value`
#' attribute (or its text).
#'
#' Give each button `class = "ds-button"` and `data-variant = "tertiary"`, and
#' mark the initially selected button with `aria-checked = "true"` and the
#' others with `aria-checked = "false"`; the selected button is then filled.
#' With `variant = "secondary"` the group gets a tinted background and the
#' selected button is shown as a light raised segment instead; the buttons'
#' own `data-variant` then has no effect. The group gets
#' `role = "radiogroup"` and `focusgroup = "radiogroup"` (arrow-key navigation
#' from the Designsystemet web bundle), and each button without a role gets
#' `role = "radio"`. Buttons without `aria-checked` get `"false"`;
#' `aria-pressed` on the buttons is still accepted and converted to
#' `aria-checked`.
#'
#' @param inputId The input slot for Shiny reactivity
#' @param ... Toggle buttons
#' @param label Accessible name for the group, read by screen readers
#'   (`aria-label`)
#' @param variant Group style: `NULL` (default, selected button filled) or
#'   `"secondary"` (tinted group, selected button raised)
#' @param size Size variant ("sm", "md", "lg")
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' \dontrun{
#' ds_toggle_group(
#'   "view_mode",
#'   tags$button(class = "ds-button", `data-variant` = "tertiary",
#'               `aria-checked` = "true", value = "list", "List"),
#'   tags$button(class = "ds-button", `data-variant` = "tertiary",
#'               `aria-checked` = "false", value = "grid", "Grid"),
#'   label = "View mode"
#' )
#' }
ds_toggle_group <- function(
  inputId,
  ...,
  label = NULL,
  variant = NULL,
  size = NULL,
  class = NULL
) {
  tag <- htmltools::tag(
    "div",
    list(
      id = inputId,
      class = .ds_classes("ds-toggle-group", class),
      `data-size` = size,
      `data-variant` = variant,
      role = "radiogroup",
      focusgroup = "radiogroup",
      `aria-label` = label,
      ...
    )
  )

  # Give the buttons radio semantics in the markup, so screen readers get them
  # before the web bundle's focusgroup polyfill runs (it adds roles only on
  # focus, and not at all where focusgroup is native). The CSS marks the
  # selected button with aria-checked, so convert legacy aria-pressed too.
  tag <- htmltools::tagQuery(tag)$
    children("button")$
    each(function(el, i) {
      checked <- htmltools::tagGetAttribute(el, "aria-checked") %||%
        htmltools::tagGetAttribute(el, "aria-pressed") %||%
        "false"
      drop <- names(el$attribs) %in% c("aria-checked", "aria-pressed")
      el$attribs <- el$attribs[!drop]
      if (is.null(htmltools::tagGetAttribute(el, "role"))) {
        el$attribs$role <- "radio"
      }
      el$attribs$`aria-checked` <- checked
    })$
    allTags()

  # Reactivity via Shiny.setInputValue rather than InputBinding, because the
  # @digdir/designsystemet-web behaviour module also operates on this element
  # and conflicts with binding-based approaches. Report the initial value now
  # if the session is already up (renderUI/insertUI), else once it starts.
  script <- htmltools::tags$script(htmltools::HTML(sprintf(
    '(function() {
       function report() {
         var btn = document.querySelector("#%1$s [aria-checked=\'true\']");
         if (btn) Shiny.setInputValue("%1$s", btn.value || btn.textContent.trim());
       }
       if (window.Shiny && Shiny.shinyapp && Shiny.shinyapp.isConnected()) {
         report();
       } else {
         $(document).one("shiny:sessioninitialized", report);
       }
     })();
     $(document).on("click", "#%1$s button", function() {
       $("#%1$s button").attr("aria-checked", "false");
       $(this).attr("aria-checked", "true");
       Shiny.setInputValue("%1$s", this.value || this.textContent.trim());
     });',
    inputId
  )))

  result <- htmltools::tagList(tag, script)
  htmltools::attachDependencies(result, ds_dependencies())
}
