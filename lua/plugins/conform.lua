return {
  "stevearc/conform.nvim",
  -- enabled = false,
  event = "VeryLazy",
  config = function()
    vim.api.nvim_create_user_command("FormatDisable", function(args)
      if args.bang then
        -- FormatDisable! will disable formatting just for this buffer
        vim.b.disable_autoformat = true
      else
        vim.g.disable_autoformat = true
      end
    end, {
      desc = "Disable autoformat-on-save",
      bang = true,
    })

    vim.api.nvim_create_user_command("FormatEnable", function()
      vim.b.disable_autoformat = false
      vim.g.disable_autoformat = false
    end, {
      desc = "Re-enable autoformat-on-save",
    })

    local format = require("davey.format")

    vim.api.nvim_create_user_command("FormatDiffToggle", function(args) format.toggle(args.bang) end, {
      desc = "Toggle formatting between changed lines and the whole buffer",
      bang = true,
    })

    vim.keymap.set("n", "<leader>cd", function() format.toggle(false) end, {
      desc = "Toggle format: changed lines / whole buffer",
    })

    local gnu = require("davey.gnu")

    require("conform").setup({
      formatters_by_ft = {
        bash = { lsp_format = "fallback" },
        c = { "clang-format" },
        cpp = { "clang-format" },
        fish = { "fish_indent" },
        graphql = { "prettierd" },
        html = { "prettierd" },
        javascript = { "biome-check" },
        javascriptreact = { "biome-check" },
        json = { "biome-check", stop_after_first = true },
        jsonc = { "biome-check", stop_after_first = true },
        kotlin = { "ktlint" },
        latex = { "latexindent" },
        lua = { "stylua" },
        scss = { "prettierd" },
        sh = { "shfmt" },
        sql = { "sqlfluff" },
        tex = { "latexindent" },
        typescript = { "biome-check" },
        typescriptreact = { "biome-check" },
        typst = { "typstyle" },
        toml = { "taplo" },
        uiua = { "uiua" },
        yaml = { "prettierd" },
        zig = { "zigfmt" },
      },

      formatters = {
        ["clang-format"] = {
          -- GCC's style file isn't a .clang-format, so point clang-format at it
          prepend_args = function(_, ctx)
            local style = gnu.clang_format_style(ctx.filename)
            return style and { "--style=file:" .. style } or {}
          end,
        },

        sqlfluff = {
          args = {
            "format",
            "--dialect",
            "postgres",
            "--disable-progress-bar",
            "--nocolor",
            "-",
          },
          require_cwd = false,
          exit_codes = { 0, 1 },
        },

        stylua = {
          -- Format the whole file and keep only the changes inside the range.
          -- stylua's own --range-start/--range-end mangles a statement the
          -- range covers only part of, which changed-lines formatting hits.
          range_args = false,
          args = {
            "--search-parent-directories",
            "--stdin-filepath",
            "$FILENAME",
            "--indent-type",
            "Spaces",
            "--indent-width",
            "2",
            "--collapse-simple-statement",
            "Always",
            "--",
            "-",
          },
        },

        typstyle = {
          args = {
            "--wrap-text",
          },
        },

        uiua = {
          command = "uiua",
          args = {
            "fmt",
            "--io",
            "$FILENAME",
          },
        },
      },

      default_format_opts = {
        timeout_ms = 500,
        lsp_format = "fallback",
      },

      format_on_save = function(bufnr)
        -- Disable with a global or buffer-local variable
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then return end
        -- C/C++: only format projects that ship their own style. Checked here
        -- rather than in a formatter condition, since lsp_format = "fallback"
        -- would otherwise hand the buffer to clangd
        local ft = vim.bo[bufnr].filetype
        if
          (ft == "c" or ft == "cpp")
          and not vim.fs.root(bufnr, { ".clang-format", "_clang-format" })
          and not gnu.clang_format_style(vim.api.nvim_buf_get_name(bufnr))
        then
          return
        end
        format.format(bufnr)
      end,
    })
  end,
}
