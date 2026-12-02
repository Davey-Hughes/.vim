-- GNU-style C projects (GCC and friends).
--
-- A project counts as GNU-style when a .dir-locals.el at or above the file
-- tells Emacs to use (c-file-style . "GNU"), as GCC's does. The file is only
-- read as text, never evaluated.

local M = {}

-- directory -> project root, or false when the directory isn't in one
local roots = {}

--- Root of the GNU-style project that contains `path`, or nil.
---@param path string
---@return string?
function M.root(path)
  if path == "" then return nil end
  local dir = vim.fs.dirname(vim.fs.normalize(path))
  if roots[dir] == nil then
    roots[dir] = false
    local found = vim.fs.find(".dir-locals.el", { path = dir, upward = true, type = "file", limit = math.huge })
    for _, file in ipairs(found) do
      local fd = io.open(file, "r")
      if fd then
        local text = fd:read("*a")
        fd:close()
        if text:find('c%-file%-style%s*%.%s*"GNU"') then
          roots[dir] = vim.fs.dirname(file)
          break
        end
      end
    end
  end
  return roots[dir] or nil
end

--- GCC keeps its clang-format style in contrib/clang-format rather than in a
--- .clang-format at the root. Path of that file for `path`'s project, or nil.
---@param path string
---@return string?
function M.clang_format_style(path)
  local root = M.root(path)
  if not root then return nil end
  local style = vim.fs.joinpath(root, "contrib", "clang-format")
  return vim.uv.fs_stat(style) and style or nil
end

-- GCC's contrib/vimrc, copied rather than sourced so that no Vimscript from a
-- repository runs.
local CINOPTIONS = ">4,n-2,{2,^-2,:2,=2,g0,f0,h2,p4,t0,+2,(0,u0,w1,m0"

function M.setup()
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("davey-gnu-style", { clear = true }),
    pattern = { "c", "cpp" },
    desc = "GNU indentation in GNU-style projects",
    callback = function(args)
      if not M.root(vim.api.nvim_buf_get_name(args.buf)) then return end
      local bo = vim.bo[args.buf]
      bo.tabstop = 8
      bo.softtabstop = 2
      bo.shiftwidth = 2
      bo.expandtab = false
      bo.textwidth = 79
      bo.formatoptions = bo.formatoptions:gsub("[ro]", "") .. "cqlt"
      bo.cindent = true
      bo.cinoptions = CINOPTIONS
      -- Tree-sitter's indentexpr (set by an earlier FileType autocmd) would
      -- take precedence over cindent.
      bo.indentexpr = ""
    end,
  })
end

return M
