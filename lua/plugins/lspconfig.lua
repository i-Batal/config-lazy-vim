return {
  "neovim/nvim-lspconfig",
  opts = {
    diagnostics = {
      virtual_text = false,
      signs = false,
      underline = false,
      update_in_insert = false,
      severity_sort = true,
    },
    servers = {
      lua_ls = {},
      pylsp = {
        settings = {
          pylsp = {
            plugins = {
              pyflakes = { enabled = true },
              pycodestyle = { enabled = true },
              mccabe = { enabled = true },
            },
          },
        },
      },
    },
  },
}
