#' Divider Component
#'
#' Create a horizontal divider using Designsystemet styles.
#'
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_divider()
ds_divider <- function(class = NULL) {
  tag <- htmltools::tag(
    "hr",
    list(
      class = .ds_classes("ds-divider", class)
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Badge Component
#'
#' Create a count-indicator badge using Designsystemet styles.
#'
#' The badge is a small circle that sits on top of another element (e.g. a
#' button) to show a numeric count.  Wrap the target element with a
#' \code{ds_badge_position()} container and place \code{ds_badge()} inside it.
#'
#' The circle text comes from \code{count}; \code{...} is the accessible label
#' for the element being badged (rendered as invisible span text).
#'
#' @param count Numeric or character value shown inside the badge circle.
#'   Pass \code{NULL} for a plain dot.
#' @param color Color context: a colour name defined in the theme. For the
#'   bundled default theme one of \code{"info"}, \code{"success"},
#'   \code{"warning"}, \code{"danger"}, \code{"accent"}, \code{"neutral"},
#'   \code{"brand1"}, \code{"brand2"}; for a custom theme (see
#'   \code{\link{use_designsystemet}}) the names in its config.  Maps to the DS
#'   \code{data-color} attribute.
#' @param variant Structural variant: \code{"tinted"} for a muted background.
#'   Colour variants belong in \code{color}, not here.
#' @param size Size variant (\code{"sm"}, \code{"md"}, \code{"lg"}).
#' @param class Additional CSS classes.
#' @param ... Additional attributes passed to the \code{<span>}.
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' # Standalone dot with no count
#' ds_badge(color = "success")
#'
#' # Count badge on a button (typical use — see ds_badge_position())
#' \dontrun{
#' ds_badge_position(
#'   ds_button("Inbox"),
#'   ds_badge(count = 4, color = "danger")
#' )
#' }
ds_badge <- function(
  count = NULL,
  color = NULL,
  variant = NULL,
  size = NULL,
  class = NULL,
  ...
) {
  tag <- htmltools::tag(
    "span",
    list(
      class = .ds_classes("ds-badge", class),
      `data-color` = color,
      `data-variant` = variant,
      `data-size` = size,
      `data-count` = if (!is.null(count)) as.character(count) else NULL,
      ...
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Badge Position Wrapper
#'
#' Wraps an element so that a \code{ds_badge()} can be positioned on top of it.
#'
#' @param ... The target element followed by a \code{ds_badge()}.
#' @param placement Badge placement: \code{"top-right"} (default),
#'   \code{"top-left"}, \code{"bottom-right"}, \code{"bottom-left"}.
#' @param overlap Set to \code{"circle"} when the target is a circular avatar.
#' @param class Additional CSS classes.
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_badge_position(
#'   ds_button("Inbox"),
#'   ds_badge(count = 3, color = "danger"),
#'   placement = "top-right"
#' )
ds_badge_position <- function(
  ...,
  placement = "top-right",
  overlap = NULL,
  class = NULL
) {
  tag <- htmltools::tag(
    "span",
    list(
      class = .ds_classes("ds-badge--position", class),
      `data-placement` = placement,
      `data-overlap` = overlap,
      ...
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Tag Component
#'
#' Create a text label tag using Designsystemet styles.
#'
#' Tags are the right component for standalone text status labels such as
#' "New", "Beta" or "Active".  For numeric count indicators, use
#' \code{\link{ds_badge}}.
#'
#' @param ... Tag content (text or child elements).
#' @param color Color context: a colour name defined in the theme. For the
#'   bundled default theme one of \code{"info"}, \code{"success"},
#'   \code{"warning"}, \code{"danger"}, \code{"accent"}, \code{"neutral"},
#'   \code{"brand1"}, \code{"brand2"}; for a custom theme (see
#'   \code{\link{use_designsystemet}}) the names in its config.  Maps to the DS
#'   \code{data-color} attribute.
#' @param variant Structural variant: \code{"outline"} adds a subtle border.
#' @param size Size variant (\code{"sm"}, \code{"md"}, \code{"lg"}).
#' @param class Additional CSS classes.
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_tag("New")
#' ds_tag("Active",  color = "success")
#' ds_tag("Warning", color = "warning", variant = "outline")
ds_tag <- function(
  ...,
  color = NULL,
  variant = NULL,
  size = NULL,
  class = NULL
) {
  tag <- htmltools::tag(
    "span",
    list(
      class = .ds_classes("ds-tag", class),
      `data-color` = color,
      `data-variant` = variant,
      `data-size` = size,
      ...
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Chip Component
#'
#' Create a filter chip using Designsystemet styles. The chip renders as a
#' `<label class="ds-chip">` wrapping a checkbox, which is what the
#' Designsystemet CSS uses for the selected state. On its own a chip has no
#' Shiny value; wrap chips in [ds_chip_group()] to report the selection.
#'
#' @param ... Chip content (label text or tags). Named arguments become
#'   attributes on the chip's `<label>`.
#' @param value Value reported by [ds_chip_group()] when the chip is selected.
#'   If `NULL`, the chip's text is used.
#' @param selected If TRUE, the chip starts selected
#' @param disabled If TRUE, the chip cannot be toggled
#' @param size Size variant ("sm", "md", "lg")
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_chip("React")
#' ds_chip("Vue", value = "vue", selected = TRUE)
ds_chip <- function(
  ...,
  value = NULL,
  selected = FALSE,
  disabled = FALSE,
  size = NULL,
  class = NULL
) {
  args <- list(...)
  nm <- names(args)
  if (is.null(nm)) {
    nm <- rep("", length(args))
  }
  tag <- htmltools::tag(
    "label",
    c(
      list(
        class = .ds_classes("ds-chip", class),
        `data-size` = size
      ),
      args[nm != ""],
      list(
        htmltools::tag(
          "input",
          list(
            type = "checkbox",
            class = "ds-input",
            value = value,
            checked = if (selected) NA else NULL,
            disabled = if (disabled) NA else NULL
          )
        ),
        htmltools::tag("span", args[nm == ""])
      )
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Chip Group Component
#'
#' Create a reactive group of filter chips. The values of the selected chips
#' are reported to Shiny as a character vector via `input[[inputId]]` (`NULL`
#' when none is selected), like Shiny's own `checkboxGroupInput()`.
#'
#' @param inputId Shiny input ID
#' @param ... `ds_chip()` elements
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_chip_group(
#'   "languages",
#'   ds_chip("R",      value = "r",      selected = TRUE),
#'   ds_chip("Python", value = "python"),
#'   ds_chip("Julia",  value = "julia")
#' )
ds_chip_group <- function(inputId, ..., class = NULL) {
  tag <- htmltools::tag(
    "div",
    list(
      id = inputId,
      class = .ds_classes("ds-chip-group", "ds-shiny-input", class),
      style = "display:flex; flex-wrap:wrap; gap:0.5rem;",
      ...
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Spinner Component
#'
#' Create a loading spinner using Designsystemet styles.
#'
#' @param title Accessibility title for the spinner
#' @param size Size variant ("sm", "md", "lg")
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_spinner(title = "Loading...")
ds_spinner <- function(title = "Laster...", size = NULL, class = NULL) {
  tag <- htmltools::tag(
    "span",
    list(
      class = .ds_classes("ds-spinner", class),
      `data-size` = size,
      `aria-label` = title,
      role = "status"
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Skeleton Component
#'
#' Create a loading skeleton placeholder using Designsystemet styles.
#'
#' @param variant Skeleton variant ("text", "circle", "rectangle")
#' @param width Width of the skeleton
#' @param height Height of the skeleton
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_skeleton(variant = "text", width = "200px")
#' ds_skeleton(variant = "circle", width = "50px", height = "50px")
ds_skeleton <- function(
  variant = "text",
  width = NULL,
  height = NULL,
  class = NULL
) {
  style <- NULL
  if (!is.null(width) || !is.null(height)) {
    style_parts <- c()
    if (!is.null(width)) {
      style_parts <- c(style_parts, paste0("width:", width))
    }
    if (!is.null(height)) {
      style_parts <- c(style_parts, paste0("height:", height))
    }
    style <- paste(style_parts, collapse = ";")
  }

  tag <- htmltools::tag(
    "div",
    list(
      class = .ds_classes("ds-skeleton", class),
      `data-variant` = variant,
      style = style,
      `aria-hidden` = "true"
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Avatar Component
#'
#' Create an avatar using Designsystemet styles.
#'
#' Initials can be passed directly as text (e.g. `"AB"`); they scale
#' automatically with `size`. The `data-initials` attribute is deprecated
#' upstream and should not be used.
#'
#' @param ... Avatar content (typically an image or initials)
#' @param variant Avatar variant
#' @param size Size variant ("sm", "md", "lg")
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_avatar("AB", size = "md")
ds_avatar <- function(..., variant = NULL, size = NULL, class = NULL) {
  tag <- htmltools::tag(
    "span",
    list(
      class = .ds_classes("ds-avatar", class),
      `data-variant` = variant,
      `data-size` = size,
      ...
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Avatar Stack Component
#'
#' Create a stack of avatars using Designsystemet styles. The stack is
#' rendered as a `<ul>` and each avatar is wrapped in an `<li>`
#' automatically (children that are already `<li>` tags are left as is).
#'
#' @param ... Avatar elements. Named arguments become attributes on the
#'   `<ul>`.
#' @param suffix Optional text shown after the avatars, e.g. `"+3"` to
#'   indicate additional members. Rendered as a trailing `<li>`.
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_avatar_stack(
#'   ds_avatar("AB"),
#'   ds_avatar("CD"),
#'   ds_avatar("EF")
#' )
#'
#' ds_avatar_stack(
#'   ds_avatar("AB"),
#'   ds_avatar("CD"),
#'   suffix = "+2"
#' )
ds_avatar_stack <- function(..., suffix = NULL, class = NULL) {
  dots <- list(...)
  dot_names <- names(dots) %||% rep("", length(dots))
  attribs <- dots[dot_names != ""]
  children <- lapply(dots[dot_names == ""], function(child) {
    if (inherits(child, "shiny.tag") && identical(child$name, "li")) {
      child
    } else {
      htmltools::tags$li(child)
    }
  })
  if (!is.null(suffix)) {
    children <- c(children, list(htmltools::tags$li(suffix)))
  }
  tag <- htmltools::tag(
    "ul",
    c(
      list(class = .ds_classes("ds-avatar-stack", class)),
      attribs,
      children
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Skip Link Component
#'
#' Create an accessibility skip link using Designsystemet styles.
#'
#' @param ... Link content
#' @param href Target anchor
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_skip_link("Skip to main content", href = "#main")
ds_skip_link <- function(..., href = "#main", class = NULL) {
  tag <- htmltools::tag(
    "a",
    list(
      class = .ds_classes("ds-skip-link", class),
      href = href,
      ...
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Validation Message Component
#'
#' Create a validation message using Designsystemet styles.
#'
#' @param ... Message content
#' @param variant Message variant ("error", "warning")
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_validation_message("This field is required")
ds_validation_message <- function(..., variant = "error", class = NULL) {
  tag <- htmltools::tag(
    "div",
    list(
      class = .ds_classes("ds-validation-message", class),
      `data-color` = if (identical(variant, "error")) "danger" else variant,
      ...
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Combobox Component
#'
#' Create a combobox container using Designsystemet styles. Unlike
#' \code{ds_suggestion}, this is a pure CSS component — keyboard navigation
#' and dropdown behaviour must be implemented by the caller.
#'
#' @param inputId The input slot for Shiny reactivity
#' @param ... Child elements (input wrapper, options wrapper, etc.)
#' @param size Size variant ("sm", "md", "lg")
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_combobox("mycombo",
#'   htmltools::tags$div(class = "ds-combobox__input__wrapper",
#'     htmltools::tags$input(class = "ds-combobox__input", type = "text")
#'   ),
#'   htmltools::tags$div(class = "ds-combobox__options-wrapper")
#' )
ds_combobox <- function(inputId, ..., size = NULL, class = NULL) {
  size_class <- if (!is.null(size)) paste0("ds-combobox--", size) else NULL
  tag <- htmltools::tag(
    "div",
    list(
      id = inputId,
      class = .ds_classes("ds-combobox", size_class, class),
      ...
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}

#' Popover Component
#'
#' Create a popover using Designsystemet styles.
#'
#' @param ... Popover content
#' @param variant Popover variant ("default", "tinted")
#' @param class Additional CSS classes
#'
#' @return A Shiny tag object
#' @export
#'
#' @examples
#' ds_popover("Helpful information about this field.")
#' ds_popover("Highlighted note", variant = "tinted")
ds_popover <- function(..., variant = NULL, class = NULL) {
  tag <- htmltools::tag(
    "div",
    list(
      class = .ds_classes("ds-popover", class),
      `data-variant` = variant,
      ...
    )
  )
  htmltools::attachDependencies(tag, ds_dependencies())
}
