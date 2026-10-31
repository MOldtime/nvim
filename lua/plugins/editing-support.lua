return {
  -- 多光标
  -- 基本用法:
  --    Alt + shift + down, up 设置垂直或向上光标
  --    down, up 选择光标
  --    Q 删除关标
  --    q 其它光标不动, q 添加光标
  --    n 查找下一个符合要求, N 上一个
  --    s 跳过下一个，S 跳过上一个
  {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    config = function()
      local mc = require("multicursor-nvim")
      mc.setup()

      local set = vim.keymap.set

      -- Add or skip cursor above/below the main cursor.
      set({ "n", "x" }, "<C-S-Up>", function()
        mc.lineAddCursor(-1)
      end)
      set({ "n", "x" }, "<C-S-Down>", function()
        mc.lineAddCursor(1)
      end)

      -- Add or skip adding a new cursor by matching word/selection
      set({ "n", "x" }, "<C-n>", function()
        mc.matchAddCursor(1)
      end)

      -- Add and remove cursors with control + left click.
      set("n", "<c-leftmouse>", mc.handleMouse)
      set("n", "<c-leftdrag>", mc.handleMouseDrag)
      set("n", "<c-leftrelease>", mc.handleMouseRelease)

      -- Disable and enable cursors.
      set({ "n", "x" }, "<M-S-Space>", mc.toggleCursor)

      -- Mappings defined in a keymap layer only apply when there are
      -- multiple cursors. This lets you have overlapping mappings.
      mc.addKeymapLayer(function(layerSet)
        layerSet({ "n", "x" }, "n", function()
          mc.matchAddCursor(1)
        end)
        layerSet({ "n", "x" }, "N", function()
          mc.matchAddCursor(-1)
        end)
        layerSet({ "n", "x" }, "<M-n>", function()
          mc.matchSkipCursor(1)
        end)
        layerSet({ "n", "x" }, "<M-S-n>", function()
          mc.matchSkipCursor(-1)
        end)

        -- 对齐光标
        layerSet({ "n", "x", "v" }, "<Up>", mc.alignCursors)

        -- Select a different cursor as the main one.
        layerSet({ "n", "x" }, "<Up>", mc.prevCursor)
        layerSet({ "n", "x" }, "<Down>", mc.nextCursor)
        layerSet({ "x" }, "S", mc.splitCursors)

        layerSet({ "n", "x" }, "Q", function()
          if not mc.cursorsEnabled() then
            mc.enableCursors()
            mc.deleteCursor()
            mc.disableCursors()
            return
          end
          mc.deleteCursor()
        end)

        layerSet({ "n", "x" }, "q", function()
          if mc.cursorsEnabled() then
            mc.disableCursors()
          else
            mc.addCursor() -- 添加光标
          end
        end)

        set("n", "<leader>gv", mc.restoreCursors)

        -- Enable and clear cursors using escape.
        layerSet("n", "<esc>", function()
          if not mc.cursorsEnabled() then
            mc.enableCursors()
          elseif mc.hasCursors() then
            mc.clearCursors()
          else
            mc.disableCursors()
          end
        end)
      end)

      -- Customize how cursors look.
      local hl = vim.api.nvim_set_hl
      hl(0, "MultiCursorCursor", { reverse = true })
      hl(0, "MultiCursorVisual", { link = "Visual" })
      hl(0, "MultiCursorSign", { link = "SignColumn" })
      hl(0, "MultiCursorMatchPreview", { link = "Search" })
      hl(0, "MultiCursorDisabledCursor", { reverse = true })
      hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
      hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
    end,
  },
  -- Cutlass 会覆盖删除操作，实际上只是删除而不影响当前的复制
  {
    "gbprod/cutlass.nvim",
    lazy = false, -- 使其在whick-key之前加载
    opts = {
      cut_key = "m",
      override_del = nil,
      exclude = { "nx" },
      registers = {
        select = "_",
        delete = "_",
        change = "_",
      },
    },
  },

  -- llm
  {
    "huggingface/llm.nvim",
    enabled = false,
    opts = {
      model = "qwen2.5-coder:latest",
      url = "http://localhost:11434", -- llm-ls uses "/api/generate"
      backend = "ollama",
      -- cf https://github.com/ollama/ollama/blob/main/docs/api.md#parameters
      request_body = {
        -- Modelfile options for the model you use
        options = {
          temperature = 0.2,
          top_p = 0.95,
        },
      },
    },
  },

  -- 添加标记 快速跳转
  {
    "LeonHeidelbach/trailblazer.nvim",
    event = "BufRead",
    keys = {
      { "<M-j>", "<Cmd>lua require('trailblazer').peek_move_next_down()<CR>", { "n", "v" } },
      { "<M-k>", "<Cmd>lua require('trailblazer').peek_move_previous_up()<CR>", { "n", "v" } },
    },
    opts = {
      force_mappings = {
        nv = {
          motions = {
            new_trail_mark = "<M-;>", -- 新建一个标记
            track_back = "<M-o>", -- 跳转到上一个，并清除
            move_to_nearest = "<M-n>", -- 跳转到最近
            toggle_trail_mark_list = "<M-m>", -- 显示标记列表
          },
          actions = {
            --   delete_all_trail_marks = "<leader>md", -- 删除所有标记
            --   paste_at_last_trail_mark = "<leader>mp", -- 粘贴到最后一个标记
            --   paste_at_all_trail_marks = "<leader>mP", -- 粘贴到所有的标记
            --   set_trail_mark_select_mode = "<leader>mt", -- 将轨迹标记选择模式设置为给定模式或在可用模式之间切换
            --   switch_to_next_trail_mark_stack = "<leader>m.", -- 使用排序模式切换到下一个跟踪标记堆栈
            --   switch_to_previous_trail_mark_stack = "<leader>m,", -- 使用排序模式切换到上一个跟踪标记堆栈
            --   set_trail_mark_stack_sort_mode = "<leader>ms", -- 将跟踪标记堆栈排序模式设置为给定模式或在可用模式之间切换
          },
        },
      },
    },
  },
  -- 扩展 C-a, C-x, 切换true -> false...
  {
    "nat-418/boole.nvim",
    event = "BufRead",
    opts = {
      mappings = {
        increment = "<C-a>",
        decrement = "<C-x>",
      },
      -- User defined loops
      additions = {
        { "Foo", "Bar" },
        { "tic", "tac", "toe" },
      },
      allow_caps_additions = {
        { "enable", "disable" },
        -- enable → disable
        -- Enable → Disable
        -- ENABLE → DISABLE
      },
    },
  },
  {
    "nvim-mini/mini.move",
    event = "BufRead",
    opts = {
      mappings = {
        -- Move visual selection in Visual mode.
        left = "<M-H>",
        right = "<M-L>",
        down = "<M-J>",
        up = "<M-K>",

        -- Move current line in Normal mode
        line_right = "<Tab>",
        line_left = "<S-Tab>",
        line_down = "<M-J>",
        line_up = "<M-K>",
      },

      options = {
        reindent_linewise = true,
      },
    },
  },
  {
    -- https://github.com/max397574/better-escape.nvim
    "max397574/better-escape.nvim",
    opts = {
      timeout = 200,
      default_mappings = false,
      mappings = {
        i = { f = { j = "<Esc>" } },
      },
    },
  },
  {
    "yetone/avante.nvim",
    ---@module 'avante'
    ---@type avante.Config
    opts = {
      provider = "Yimo",
      providers = {
        Yimo = {
          __inherited_from = "openai",
          endpoint = "https://api.ymocode.com/v1",
          api_key_name = "Yimo_OPENAI_API_KEY",
          model = "gpt-6.1-sol",
        },
        discovery = {
          __inherited_from = "openai",
          endpoint = "https://discovery-api.intern-ai.org.cn/v1",
          api_key_name = "Discovery_OPENAI_API_KEY",
          model = "deepseek-v4.1-flash-1017",
        },
      },
      windows = {
        position = "left",
      },
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      { "ColinKennedy/mega.cmdparse", dependencies = { "ColinKennedy/mega.logging" } },
      --- The below dependencies are optional,
      "nvim-mini/mini.pick", -- for file_selector provider mini.pick
      "nvim-telescope/telescope.nvim", -- for file_selector provider telescope
      "hrsh7th/nvim-cmp", -- autocompletion for avante commands and mentions
      "ibhagwan/fzf-lua", -- for file_selector provider fzf
      "folke/snacks.nvim", -- for input provider snacks
      "nvim-tree/nvim-web-devicons", -- or echasnovski/mini.icons
      "zbirenbaum/copilot.lua", -- for providers='copilot'
      {
        -- support for image pasting
        "HakonHarnes/img-clip.nvim",
        event = "VeryLazy",
        opts = {
          -- recommended settings
          default = {
            embed_image_as_base64 = false,
            prompt_for_file_name = false,
            drag_and_drop = {
              insert_mode = true,
            },
            -- required for Windows users
            use_absolute_path = true,
          },
        },
      },
      {
        -- Make sure to set this up properly if you have lazy=true
        "MeanderingProgrammer/render-markdown.nvim",
        opts = {
          file_types = { "markdown", "Avante" },
        },
        ft = { "markdown", "Avante" },
      },
    },
  },
}
