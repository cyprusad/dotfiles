-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
vim.keymap.set("i", "jk", "<Esc>", { desc = "Normal mode" })
vim.keymap.set("i", ";;", "<C-o>", { desc = "Normal mode single operation" })

if vim.fn.executable("nit") == 1 then
  vim.keymap.set("n", "<leader>gn", function()
    Snacks.terminal({ "nit" }, { cwd = LazyVim.root() })
  end, { desc = "Review Changes (Nit)" })
end
