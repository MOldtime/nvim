local M = {}
local api = vim.api
local namespace = api.nvim_create_namespace("nvim.multicursor")

local function get_cursors()
  return api.nvim_buf_get_extmarks(0, namespace, 0, -1, {})
end

local function find_relative_cursor(cursors, row, col, direction)
  if direction > 0 then
    for _, cursor in ipairs(cursors) do
      if cursor[2] > row or (cursor[2] == row and cursor[3] > col) then
        return cursor
      end
    end
    return cursors[1]
  end

  for index = #cursors, 1, -1 do
    local cursor = cursors[index]
    if cursor[2] < row or (cursor[2] == row and cursor[3] < col) then
      return cursor
    end
  end
  return cursors[#cursors]
end

function M.clear()
  api.nvim_buf_clear_namespace(0, namespace, 0, -1)
end

function M.add_vertical(direction)
  local row, col = vim.pos.cursor(0):to_extmark()
  local target_row = row + direction

  local line_count = api.nvim_buf_line_count(0)
  while target_row >= 0 and target_row < line_count do
    local line = api.nvim_buf_get_lines(0, target_row, target_row + 1, false)[1]
    if line ~= "" and #line >= col then
      break
    end
    target_row = target_row + direction
  end

  if target_row < 0 or target_row >= line_count then
    return
  end

  api.nvim_buf_set_extmark(0, namespace, row, col, {})
  api.nvim_win_set_cursor(0, { target_row + 1, col })
end

function M.move_relative(direction)
  local cursors = get_cursors()
  if #cursors == 0 then
    return
  end

  local row, col = vim.pos.cursor(0):to_extmark()
  for _ = 1, vim.v.count1 do
    local target = find_relative_cursor(cursors, row, col, direction)
    api.nvim_win_set_cursor(0, { target[2] + 1, target[3] })
    row, col = target[2], target[3]
  end
end

function M.align_cursors()
  local buf = vim.api.nvim_get_current_buf()
  local ext_cursors = vim.api.nvim_buf_get_extmarks(buf, namespace, 0, -1, {})
  if #ext_cursors == 0 then
    return
  end

  local pcursor = vim.pos.cursor()
  local nlines = vim.api.nvim_buf_line_count(buf)
  local cursors = vim
    .iter(ext_cursors)
    :filter(function(m)
      return m[2] < nlines
    end)
    :map(function(m)
      return vim.pos.extmark(buf, m[2], m[3])
    end)
    :totable()
  cursors[#cursors + 1] = pcursor
  cursors = vim
    .iter(cursors)
    :unique(function(p)
      return ("%d:%d"):format(p.row, p.col)
    end)
    :totable()

  -- Group cursors by row, and count max cursors per row.
  local groups = {} ---@type table<integer, integer[]>
  local max_group_count = 0
  for _, pos in ipairs(cursors) do
    local cols = groups[pos.row] or {}
    groups[pos.row] = cols
    cols[#cols + 1] = pos.col
    max_group_count = math.max(max_group_count, #cols)
  end

  for _, cols in pairs(groups) do
    table.sort(cols)
  end

  local target_cols = {} ---@type integer[]
  for i = 1, max_group_count do
    local max_gap = 0
    for _, cols in pairs(groups) do
      if cols[i] then
        max_gap = math.max(max_gap, cols[i] - (cols[i - 1] or 0))
      end
    end
    target_cols[i] = (target_cols[i - 1] or 0) + max_gap
  end

  for row, cols in pairs(groups) do
    for i = #cols, 1, -1 do
      local prev_target = i > 1 and target_cols[i - 1] or 0
      local prev_col = i > 1 and cols[i - 1] or 0
      local spaces = (target_cols[i] - prev_target) - (cols[i] - prev_col)
      if spaces > 0 then
        vim.api.nvim_buf_set_text(buf, row, cols[i], row, cols[i], { string.rep(" ", spaces) })
      end
    end
  end

  local cols = groups[pcursor.row]
  for i, col in ipairs(cols) do
    if col == pcursor.col then
      vim.api.nvim_win_set_cursor(0, { pcursor.row + 1, target_cols[i] })
      break
    end
  end
end

return M
