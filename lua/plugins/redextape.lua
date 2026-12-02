-- The redextape tree-sitter grammars and language server. Everything -- parser
-- registration, filetype detection for all four, and LSP setup -- ships in the
-- repository's own `plugin/redextape.lua`, which lazy.nvim sources from the
-- plugin root, so this spec is the whole configuration.
--
-- `lazy = false` is required: filetype registration has to happen at startup.
--
-- `build` compiles redextape-lsp into the plugin's own target/release, which
-- the plugin checks before PATH. Without it the plugin warns on every startup
-- that has no redextape-lsp on PATH, which includes the CI boot check.
--
-- After first install, run once and restart:
--     :TSInstall redextape redextape_asm redextape_lambda redextape_tm
--
-- Tracks the mirror's default branch. Landed on main as de984ed (PR 66).
return {
  {
    "Davey-Hughes/redextape",
    lazy = false,
    build = "cargo build --release -p redextape-lsp",
  },
}
