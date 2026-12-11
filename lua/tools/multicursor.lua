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

return M
