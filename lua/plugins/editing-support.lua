return {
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
    -- if you want to build from source then do `make BUILD_FROM_SOURCE=true`
    -- ⚠️ must add this setting! ! !
    build = vim.fn.has("win32") ~= 0 and "powershell -ExecutionPolicy Bypass -File Build.ps1 -BuildFromSource false"
      or "make",
    event = "VeryLazy",
    ---@module 'avante'
    ---@type avante.Config
    opts = {
      provider = "lingsuan",
      providers = {
        lingsuan = {
          __inherited_from = "openai",
          endpoint = "https://api.lingsuan.si/v1",
          api_key_name = "lingsuan_OPENAI_API_KEY",
          model = "gpt-6.2-sol",
          support_previous_response_id = false,
        },
        discovery = {
          __inherited_from = "openai",
          endpoint = "https://discovery-api.intern-ai.org.cn/v1",
          api_key_name = "Discovery_OPENAI_API_KEY",
          model = "deepseek-v4.1-flash-1017",
        },
      },
      behaviour = {
        enable_cursor_planning_mode = true,
        confirmation_ui_style = "popup",
        auto_approve_tool_permissions = { "bash", "str_replace" },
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
