# Messaging helpers -----------------------------------------------------------
#
# `cli` is an optional dependency: when installed, messages are styled with cli
# markup; otherwise we fall back to base R message()/warning()/stop() and strip
# the inline-markup spans ({.pkg x}, {.file x}, {.code x}, {.cls x}, {.arg x},
# {.field x}, {.run x}) from the text. Multi-element message vectors (headers +
# bullets) are collapsed with "\n" in base mode.

cli_markup_strip <- function(x) {
  gsub("\\{\\.[a-z]+ ([^}]*)\\}", "\\1", x)
}

cli_abort_ <- function(message, ..., .envir = parent.frame()) {
  if (requireNamespace("cli", quietly = TRUE)) {
    cli::cli_abort(message, ..., .envir = .envir)
  } else {
    txt <- cli_markup_strip(glue_inline(message, .envir = .envir))
    stop(paste(txt, collapse = "\n"), call. = FALSE)
  }
}

cli_warn_ <- function(message, ..., .envir = parent.frame()) {
  if (requireNamespace("cli", quietly = TRUE)) {
    cli::cli_warn(message, ..., .envir = .envir)
  } else {
    txt <- cli_markup_strip(glue_inline(message, .envir = .envir))
    warning(paste(txt, collapse = "\n"), call. = FALSE)
  }
}

cli_alert_ <- function(kind, message, .envir = parent.frame()) {
  if (requireNamespace("cli", quietly = TRUE)) {
    switch(
      kind,
      success = cli::cli_alert_success(message, .envir = .envir),
      warning = cli::cli_alert_warning(message, .envir = .envir),
      info = cli::cli_alert_info(message, .envir = .envir)
    )
  } else {
    txt <- cli_markup_strip(glue_inline(message, .envir = .envir))
    txt <- paste(txt, collapse = "\n")
    if (kind == "warning") {
      warning(txt, call. = FALSE)
    } else {
      message(txt)
    }
  }
  invisible(NULL)
}

cli_alert_success_ <- function(message, .envir = parent.frame()) {
  cli_alert_("success", message, .envir = .envir)
}

cli_alert_warning_ <- function(message, .envir = parent.frame()) {
  cli_alert_("warning", message, .envir = .envir)
}

cli_alert_info_ <- function(message, .envir = parent.frame()) {
  cli_alert_("info", message, .envir = .envir)
}

# Minimal glue: interpolate `{expr}`, `{.kind expr}` and `{.kind {expr}}` spans
# in `x`, evaluating `expr` in `.envir`. Only used when cli is unavailable.
glue_inline <- function(x, .envir = parent.frame()) {
  vapply(
    x,
    function(one) {
      # 1) .kind {expr} spans (e.g. {.file {output_file}})
      one <- glue_pass(one, "\\{\\.[a-z]+ \\{([^{}]*)\\}\\}", .envir)
      # 2) .kind literal-text spans (e.g. {.cls bundle}, {.pkg reticulate})
      one <- glue_pass(one, "\\{\\.[a-z]+ ([^{}]*)\\}", .envir, literal = TRUE)
      # 3) bare {expr} spans (e.g. {xq}, {ext})
      glue_pass(one, "\\{([^{}]*)\\}", .envir)
    },
    character(1L),
    USE.NAMES = FALSE
  )
}

glue_pass <- function(one, pattern, .envir, literal = FALSE) {
  m <- gregexpr(pattern, one, perl = TRUE)[[1L]]
  if (m[1L] == -1L) {
    return(one)
  }
  lens <- attr(m, "match.length")
  res <- ""
  pos <- 1L
  for (k in seq_along(m)) {
    res <- paste0(res, substr(one, pos, m[k] - 1L))
    inner <- substr(one, m[k] + 1L, m[k] + lens[k] - 2L)
    val <- if (literal) {
      sub("^\\.[a-z]+ ", "", inner)
    } else {
      expr_txt <- sub("^\\.[a-z]+ ", "", inner)
      eval(parse(text = expr_txt), envir = .envir)
    }
    rep_txt <- if (is.character(val) && length(val) == 1L) {
      val
    } else {
      paste(deparse(val), collapse = "")
    }
    res <- paste0(res, rep_txt)
    pos <- m[k] + lens[k]
  }
  paste0(res, substr(one, pos, nchar(one)))
}
