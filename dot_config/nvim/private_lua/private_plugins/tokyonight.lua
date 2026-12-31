-- Let Neovim follow the terminal background. Keep Tokyo Night Moon untouched.
return {
  "folke/tokyonight.nvim",
  opts = {
    on_colors = function(c)
      if vim.o.background ~= "light" then
        return
      end

      -- Ink on cool white, with a distinct surface for Explorer and popups.
      c.bg, c.fg = "#fafbff", "#202940"
      c.bg_sidebar, c.bg_float, c.bg_popup = "#edf1fa", "#edf1fa", "#edf1fa"
      c.fg_sidebar, c.fg_float, c.fg_dark = "#313d56", c.fg, "#38445f"
      c.bg_highlight, c.bg_visual, c.bg_search = "#e1ebff", "#bfd6ff", "#ffe08a"
      c.comment, c.dark3, c.dark5 = "#55627b", "#53617a", "#465575"

      c.blue, c.purple, c.magenta = "#174bb0", "#6634ab", "#93246c"
      c.cyan, c.blue1, c.blue2 = "#005974", "#00616e", "#005887"
      c.blue5, c.blue6, c.teal = "#15567f", "#006056", "#006253"
      c.green, c.green1, c.green2 = "#306319", "#006347", "#006275"
      c.orange, c.yellow, c.red = "#984000", "#805300", "#af2041"
      c.error, c.warning, c.info, c.hint = c.red, c.yellow, c.blue, c.teal
    end,
    on_highlights = function(hl, c)
      if vim.o.background ~= "light" then
        return
      end

      hl.LineNr = { fg = "#606d85" }
      hl.LineNrAbove, hl.LineNrBelow = "LineNr", "LineNr"
      hl.SnacksPickerDirectory = { fg = c.blue, bold = true }
      hl.SnacksPickerFile = { fg = c.fg }
      hl.SnacksPickerListCursorLine = { bg = c.bg_visual, bold = true }
      hl.PmenuSel = { fg = c.fg, bg = c.bg_visual, bold = true }
      hl.PmenuMatchSel = { fg = c.blue, bg = c.bg_visual, bold = true }
      hl.IncSearch = { fg = "#ffffff", bg = c.orange, bold = true }
    end,
  },
}
