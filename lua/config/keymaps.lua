-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
vim.keymap.del({ "i", "x", "n", "s" }, "<c-s>")
vim.keymap.del("i", "<M-j>")
vim.keymap.del("i", "<M-k>")

local utils = require("tools.utils")
local location = require("tools.location")
local multicursor = require("tools.multicursor")
local search = require("tools.search")
-- save file
vim.keymap.set({ "x", "n", "s" }, "<leader>ww", "<cmd>w<cr><esc>", { desc = "Save File" })
-- Normal & Visual 共享快捷键
vim.keymap.set({ "n", "v" }, "<Leader>`", "~", { desc = "把小写转换为大写" })
vim.keymap.set({ "n", "v" }, "<M-h>", "^", { desc = "移动到行首" })
vim.keymap.set({ "n", "v" }, "<M-l>", "$", { desc = "移动到行尾" })

-- Insert & Command 共享快捷键
vim.keymap.set({ "i", "c" }, "<M-p>", "<C-R>+", { desc = "粘贴系统剪切板" })

-- ================= Normal 模式 =================
vim.keymap.set("n", "<Leader>zr", function()
  vim.cmd("e!")
end, { desc = "重新加载文件" })
vim.keymap.set("n", "<leader>zt", function()
  utils.SetFileType()
end, { desc = "设置文件类型" })
vim.keymap.set("n", "<leader>ze", function()
  utils.SetFileEncoding()
end, { desc = "设置文件编码" })
vim.keymap.set("n", "<M-p>", '"+p', { desc = "粘贴系统剪切板" })
vim.keymap.set("n", "<C-i>", "<C-i>", { noremap = true }) -- 防止发送相同的序列导致该功能失效
vim.keymap.set("n", "<leader>gf", location.open_word, { desc = "打开光标下路径及行号" })
vim.keymap.set("n", "<M-f>", search.search_current_word, { desc = "搜索光标下的单词" })

-- ================= Visual 模式 =================
vim.keymap.set("v", "<M-y>", '"+y', { desc = "复制文字到系统" })
vim.keymap.set("x", "<M-f>", search.search_visual_selection, { desc = "搜索选中文本" })
vim.keymap.set("x", "<leader>gf", location.open_visual, { desc = "打开选中的路径及行号" })
vim.api.nvim_create_user_command("OpenLocation", function(opts)
  location.open(opts.args)
end, { nargs = "+", desc = "Open a file location (filepath:line[:column])" })

-- ================= Insert 模式 =================
vim.keymap.set("i", "<M-h>", "<Esc>^i", { desc = "移动到行首" })
vim.keymap.set("i", "<M-l>", "<Esc>$a", { desc = "移动到行尾" })
vim.keymap.set("i", "<C-v>", "<Nop>") -- 原代码中的 "" 对应 <C-v>

-- 选中左右参数
vim.keymap.set({ "x" }, "<C-h>", function()
  require("vim.treesitter._select").select_prev(vim.v.count1)
end, { desc = "Select previous treesitter node" })

vim.keymap.set({ "x" }, "<C-l>", function()
  require("vim.treesitter._select").select_next(vim.v.count1)
end, { desc = "Select next treesitter node" })

-- 增量或减量选择
vim.keymap.set({ "x", "o" }, "<Enter>", function()
  if vim.treesitter.get_parser(nil, nil, { error = false }) then
    require("vim.treesitter._select").select_parent(vim.v.count1)
  else
    vim.lsp.buf.selection_range(vim.v.count1)
  end
end, { desc = "Select parent treesitter node or outer incremental lsp selections" })

vim.keymap.set({ "x", "o" }, "<BS>", function()
  if vim.treesitter.get_parser(nil, nil, { error = false }) then
    require("vim.treesitter._select").select_child(vim.v.count1)
  else
    vim.lsp.buf.selection_range(-vim.v.count1)
  end
end, { desc = "Select child treesitter node or inner incremental lsp selections" })

-- multiple cursors
vim.api.nvim_create_user_command(
  "ClearMulticursors",
  multicursor.clear,
  { desc = "Clear multicursors in the current buffer" }
)

vim.keymap.set({ "n", "x" }, "<C-S-Up>", function()
  multicursor.add_vertical(-1)
end, { desc = "Add multicursor above" })
vim.keymap.set({ "n", "x" }, "<C-S-Down>", function()
  multicursor.add_vertical(1)
end, { desc = "Add multicursor below" })

vim.keymap.set({ "n", "x" }, "qj", function()
  multicursor.move_relative(1)
end, { desc = "Move to previous cursor" })
vim.keymap.set({ "n", "x" }, "qk", function()
  multicursor.move_relative(-1)
end, { desc = "Move to next cursor" })

vim.keymap.set({ "n", "x" }, "q-", function()
  multicursor.align_cursors()
end, { desc = "align_cursors" })
