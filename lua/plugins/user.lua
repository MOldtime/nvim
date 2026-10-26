return {
  -- cmp
  {
    "saghen/blink.cmp",
    version = "*",

    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      keymap = {
        preset = "none",
        ["<M-j>"] = { "select_next" },
        ["<M-k>"] = { "select_prev" },
        ["<Tab>"] = { "select_and_accept", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "snippet_backward", "fallback" },
        ["<Enter>"] = { "accept", "fallback" },
        ["<Esc>"] = { "fallback" },
        ["<C-Space>"] = { "show_signature", "hide_signature", "fallback" },
      },

      cmdline = {
        enabled = true,
        keymap = { preset = "inherit" },
        completion = { menu = { auto_show = true } },
      },

      completion = {
        list = { selection = { preselect = false, auto_insert = true } },
        keyword = {
          range = "full",
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 300,
        },
      },

      snippets = {
        preset = "luasnip",
        active = function()
          local snippet = require("luasnip")
          local blink = require("blink.cmp")
          if snippet.in_snippet() and not blink.is_visible() then
            return true
          else
            if not snippet.in_snippet() and vim.fn.mode() == "n" then
              snippet.unlink_current()
            end
            return false
          end
        end,
        expand = function(snippet)
          vim.snippet.expand(snippet)
        end,
      },

      signature = {
        enabled = true,
        window = {
          show_documentation = true,
        },
        trigger = {
          enabled = true,
          show_on_keyword = true,
          show_on_trigger_character = true,
          show_on_insert = true,
        },
      },

      appearance = {
        -- Sets the fallback highlight groups to nvim-cmp's highlight groups
        -- Useful for when your theme doesn't support blink.cmp
        -- Will be removed in a future release
        use_nvim_cmp_as_default = true,
        -- Set to 'mono' for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
        -- Adjusts spacing to ensure icons are aligned
        nerd_font_variant = "mono",
      },

      -- Default list of enabled providers defined so that you can extend it
      -- elsewhere in your config, without redefining it, due to `opts_extend`
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
    },
  },

  {
    "akinsho/toggleterm.nvim",
    version = "*",
    opts = {
      on_create = function()
        vim.opt.foldcolumn = "0"
        vim.opt.signcolumn = "no"
      end,
      insert_mappings = true,
      terminal_mappings = true,
    },
    keys = {
      -- { "<Esc>", [[<C-\><C-n>]], mode = "t" }, // Esc容易和本地的冲突
      { "fj", [[<C-\><C-n>]], mode = "t" },
    },
    config = function(_, opts)
      ---@diagnostic disable-next-line: undefined-field
      if vim.loop.os_uname().sysname == "Windows_NT" then
        local powershell_options = {
          shell = vim.fn.executable("pwsh") == 1 and "pwsh" or "powershell",
          shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;",
          shellredir = "-RedirectStandardOutput %s -NoNewWindow -Wait",
          shellpipe = "2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode",
          shellquote = "",
          shellxquote = "",
        }

        for option, value in pairs(powershell_options) do
          vim.opt[option] = value
        end
      end
      require("toggleterm").setup(opts)
    end,
  },
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      -- your configuration comes here
      -- or leave it empty to use the default settings
      -- refer to the configuration section below
      picker = {
        enabled = true,
        win = {
          input = {
            keys = {
              ["<c-s>"] = { "edit_split", mode = { "i", "n" } },
              ["<c-v>"] = { "edit_vsplit", mode = { "i", "n" } },
              ["\\"] = { "edit_split", mode = { "n" } },
              ["|"] = { "edit_vsplit", mode = { "n" } },
              ["<A-j>"] = { "list_down", mode = { "i", "n" } },
              ["<A-k>"] = { "list_up", mode = { "i", "n" } },
            },
          },
          list = {
            keys = {
              ["\\"] = "edit_split",
              ["|"] = "edit_vsplit",
              ["<A-j>"] = { "list_down" },
              ["<A-k>"] = { "list_up" },
            },
          },
          preview = {
            keys = {
              ["<Esc>"] = "cancel",
              ["q"] = "cancel",
              ["i"] = "focus_input",
              ["<a-w>"] = "cycle_win",
              ["\\"] = "edit_split",
              ["|"] = "edit_vsplit",
            },
          },
        },
      },
    },
  },
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      on_highlights = function(highlights, colors)
        highlights.DiagnosticUnnecessary = {
          fg = colors.comment,
        }
      end,
    },
  },
  {
    "folke/lazydev.nvim",
    ft = "lua",
    dependencies = { "DrKJeff16/wezterm-types" },
    opts = {
      library = {
        { path = "wezterm-types", mods = { "wezterm" } },
      },
    },
  },
}
