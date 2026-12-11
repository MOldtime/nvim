local M = {}

local function escape_search_text(text)
  return vim.fn.escape(text, "\\/")
end

local function set_search_pattern(pattern)
  vim.fn.setreg("/", pattern)
  vim.fn.histadd("search", pattern)
  vim.v.hlsearch = vim.o.hlsearch and 1 or 0
end

function M.search_current_word()
  local ok, word = pcall(vim.fn.expand, "<cword>")
  if not ok or word == "" then
    return
  end

  local pattern = escape_search_text(word)
  if vim.fn.match(word, [[\m^\k]]) == 0 then
    pattern = "\\<" .. pattern .. "\\>"
  end
  set_search_pattern("\\V" .. pattern)
end

function M.search_visual_selection()
  local mode = vim.fn.mode()
  local selection = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), {
    type = mode,
  })

  if mode == vim.keycode("<C-v>") and #selection > 1 then
    vim.notify("请使用字符或行选区搜索跨行文本", vim.log.levels.INFO)
    return
  end

  if #selection == 0 or (#selection == 1 and selection[1] == "") then
    return
  end

  local pattern = "\\C\\V" .. table.concat(vim.tbl_map(escape_search_text, selection), "\\n")
  if mode == "V" then
    pattern = "\\m^" .. pattern .. "\\m$"
  end

  vim.cmd.normal({ vim.keycode("<Esc>"), bang = true })
  set_search_pattern(pattern)
end

return M
