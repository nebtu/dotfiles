# Sourced into ark kernels started by jet.ark once they're connected
# (see lua/plugins/jet.lua), after ark has set up its own options.

# jet.ark doesn't handle ark's html viewer requests, so use the browser
options(viewer = NULL)

# No image support in the terminal: send plots to httpgd in the browser
if (requireNamespace("httpgd", quietly = TRUE)) {
  options(device = function(...) {
    httpgd::hgd(..., silent = TRUE)
    httpgd::hgd_browse()
  })
}

# ark implements rstudioapi::documentSaveAll() as a request to the frontend and
# waits for the reply, but jet has no way to answer ark's `rpc_request`s, so it
# hangs forever. devtools::load_all(), document(), test(), check() etc. all call
# it first. Save nvim's modified buffers directly instead, as RStudio would.
local({
  env <- as.environment("tools:rstudio")
  save_all <- function() {
    server <- Sys.getenv("JET_NVIM")
    if (nzchar(server) && nzchar(Sys.which("nvim"))) {
      system2(
        "nvim",
        c("--server", shQuote(server), "--remote-expr", shQuote("execute('silent! wall')")),
        stdout = FALSE, stderr = FALSE, timeout = 5
      )
    }
    invisible(TRUE)
  }
  if (bindingIsLocked(".rs.api.documentSaveAll", env)) {
    unlockBinding(".rs.api.documentSaveAll", env)
    on.exit(lockBinding(".rs.api.documentSaveAll", env))
  }
  assign(".rs.api.documentSaveAll", save_all, envir = env)
})
