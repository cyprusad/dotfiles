return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose", "DiffviewToggleFiles", "DiffviewFocusFiles", "DiffviewRefresh" },
  keys = {
    { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "Review Changes (Diffview)" },
    { "<leader>gV", "<cmd>DiffviewFileHistory %<cr>", desc = "File History (Diffview)" },
    { "<leader>gx", "<cmd>DiffviewClose<cr>", desc = "Close Diffview" },
  },
  opts = {},
}
