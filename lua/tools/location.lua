local M = {}

local function get_visual_selection()
  local start_position = vim.fn.getpos("'<")
  local end_position = vim.fn.getpos("'>")
  local start_line = start_position[2]
  local end_line = end_position[2]

  if start_line == 0 or end_line == 0 then
    return ""
  end

  local lines = vim.api.nvim_buf_get_text(0, start_line - 1, start_position[3] - 1, end_line - 1, end_position[3], {})
  return table.concat(lines, " ")
end

local function parse_location(value)
  value = vim.trim(value):gsub("^[`'\"([{]+", ""):gsub("[`'\"%),;]+$", "")
  local path, line, column = value:match("^(.*):(%d+):(%d+)$")
  if not path then
    path, line = value:match("^(.*):(%d+)$")
  end
  if not path or path == "" then
    return nil
  end
  return path, tonumber(line), tonumber(column)
end

local function resolve_path(path)
  if vim.fn.filereadable(path) == 1 then
    return vim.fn.fnamemodify(path, ":p")
  end

  local candidates = { vim.fn.fnamemodify(path, ":p") }
  local current_file = vim.api.nvim_buf_get_name(0)
  if current_file ~= "" then
    table.insert(candidates, vim.fn.fnamemodify(vim.fn.fnamemodify(current_file, ":h") .. "/" .. path, ":p"))
  end
  for _, candidate in ipairs(candidates) do
    if vim.fn.filereadable(candidate) == 1 then
      return candidate
    end
  end
end

local function get_edit_window()
  local current_window = vim.api.nvim_get_current_win()
  if not vim.wo[current_window].winfixbuf then
    return current_window
  end

  local windows = vim.api.nvim_tabpage_list_wins(0)
  local previous_window = vim.fn.win_getid(vim.fn.winnr("#"))
  if previous_window ~= current_window then
    table.insert(windows, 1, previous_window)
  end

  for _, window in ipairs(windows) do
    if window ~= current_window and vim.api.nvim_win_is_valid(window) and not vim.wo[window].winfixbuf then
      return window
    end
  end

  vim.cmd("belowright new")
  return vim.api.nvim_get_current_win()
end

function M.open(value)
  local path, line, column = parse_location(value)
  if not path then
    vim.notify("Cannot parse location: " .. vim.inspect(value), vim.log.levels.ERROR)
    return
  end

  local resolved = resolve_path(path)
  if not resolved then
    vim.notify("File not found: " .. path, vim.log.levels.ERROR)
    return
  end

  local edit_window = get_edit_window()
  vim.api.nvim_set_current_win(edit_window)
  vim.cmd("edit " .. vim.fn.fnameescape(resolved))
  local target_line = math.min(math.max(1, line), vim.api.nvim_buf_line_count(0))
  vim.api.nvim_win_set_cursor(0, { target_line, math.max(0, (column or 1) - 1) })
end

function M.open_visual()
  M.open(get_visual_selection())
end

function M.open_word()
  M.open(vim.fn.expand("<cWORD>"))
end

return M
