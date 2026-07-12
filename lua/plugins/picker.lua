return {
  "folke/snacks.nvim",
  opts = {
    picker = {
      win = {
        input = {
          keys = {
            ["<CR>"] = { "focus_list", mode = "i" },
          },
        },
        list = {
          keys = {
            ["k"] = "list_down",
            ["l"] = "list_up",
          },
        },
      },
    },
  },
}
