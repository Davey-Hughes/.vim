-- Formatting through conform in one of two modes: "diff" formats only the
-- lines that differ from HEAD, "full" formats the whole buffer. A buffer-local
-- mode wins over the global one, and "diff" is the default. Used by
-- format-on-save and by <leader>cf.

local M = {}

---@param bufnr integer
---@return "diff"|"full"
function M.mode(bufnr) return vim.b[bufnr].format_mode or vim.g.format_mode or "diff" end

--- Switch between "diff" and "full", globally or for the current buffer only.
---@param buffer_only boolean
function M.toggle(buffer_only)
  local current = buffer_only and M.mode(0) or (vim.g.format_mode or "diff")
  local next_mode = current == "diff" and "full" or "diff"
  if buffer_only then
    vim.b.format_mode = next_mode
  else
    vim.g.format_mode = next_mode
  end
  vim.notify(("Format mode%s: %s"):format(buffer_only and " (this buffer)" or "", next_mode))
end

-- Line ranges (1-based, inclusive) of bufnr that differ from the file in HEAD.
-- nil when there is nothing to compare against (no name, not in a git
-- repository, or a file HEAD doesn't have): then every line counts as changed.
local function changed_ranges(bufnr)
  local path = vim.api.nvim_buf_get_name(bufnr)
  if path == "" then return nil end
  local git = vim
    .system({ "git", "-C", vim.fs.dirname(path), "show", "HEAD:./" .. vim.fs.basename(path) }, { text = true })
    :wait()
  if git.code ~= 0 then return nil end
  local current = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), "\n") .. "\n"
  local ranges = {}
  for _, hunk in ipairs(vim.text.diff(git.stdout, current, { result_type = "indices" })) do
    local start, count = hunk[3], hunk[4]
    if count > 0 then table.insert(ranges, { start, start + count - 1 }) end
  end
  return ranges
end

--- Format bufnr according to its mode. Synchronous, so it can run from
--- BufWritePre.
---@param bufnr integer
function M.format(bufnr)
  if bufnr == 0 then bufnr = vim.api.nvim_get_current_buf() end
  local conform = require("conform")
  local ranges = M.mode(bufnr) == "diff" and changed_ranges(bufnr) or nil
  if not ranges then
    conform.format({ bufnr = bufnr, async = false })
    return
  end
  -- Bottom-up, so that formatting one range can't move the lines of the next.
  for i = #ranges, 1, -1 do
    local first, last = ranges[i][1], ranges[i][2]
    local last_line = vim.api.nvim_buf_get_lines(bufnr, last - 1, last, false)[1] or ""
    conform.format({
      bufnr = bufnr,
      async = false,
      range = { start = { first, 0 }, ["end"] = { last, #last_line } },
    })
  end
end

return M
