return {
  "rbong/vim-flog",
  lazy = true,
  cmd = { "Flog", "Flogsplit", "Floggit" },
  keys = {
    { "<leader>gf", "<cmd>Flog<cr>", desc = "Git graph (Flog)" },
    { "<leader>gF", "<cmd>Flogsplit<cr>", desc = "Git graph split (Flog)" },
  },
  dependencies = {
    "tpope/vim-fugitive",
  },
}
