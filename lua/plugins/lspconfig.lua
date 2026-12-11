vim.lsp.enable("kdl_lsp")
return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      ["*"] = {
        keys = {
          -- Disable a keymap
          { "<a-p>", false },
          { "<a-n>", false },
        },
      },
      gopls = {
        settings = {
          gopls = {
            usePlaceholders = false,
            hints = {
              parameterNames = false,
              compositeLiteralTypes = false,
            },
          },
        },
      },
      lua_ls = {
        settings = {
          Lua = {
            completion = {
              callSnippet = "Disable",
            },
          },
        },
      },
    },
  },
}
