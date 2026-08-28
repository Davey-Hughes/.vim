-- The redextape tree-sitter grammars. Everything -- parser registration and
-- filetype detection for all four -- ships in the repository's own
-- `plugin/redextape.lua`, which lazy.nvim sources from the plugin root, so this
-- spec is the whole configuration.
--
-- `lazy = false` is required: filetype registration has to happen at startup.
--
-- After first install, run once and restart:
--     :TSInstall redextape redextape_asm redextape_lambda redextape_tm
--
-- Tracks the mirror's default branch. Landed on main as de984ed (PR 66).
return {
  {
    "Davey-Hughes/redextape",
    lazy = false,
    build = false,
  },
}
