local darkrose = require("darkrose")
local colorizer = require("colorizer")
local todo = require("todo-comments")
local baleia = require("baleia")
local binary = require("binary")
local wk = require("which-key")

darkrose.setup({
  overrides = function(c)
    return {
      RenderMarkdownTodo = { fg = c.dark_pink },
      RenderMarkdownUncertain = { fg = c.orange },
      RenderMarkdownImportant = { fg = c.light_red },
      RenderMarkdownPaused = { fg = c.gray },
      RenderMarkdownCanceled = { fg = c.fg_dark },
    }
  end,
})
vim.cmd.colorscheme("darkrose")

colorizer.setup({
  user_default_options = {
    RGB = true,
    RRGGBB = true,
    names = false,
    RRGGBBAA = true,
    AARRGGBB = true,
    rgb_fn = true,
    hsl_fn = true,
    mode = "background",
    tailwind = true,
  },
})

todo.setup({
  keywords = {
    FIX = { icon = "" },
    TODO = { icon = "󰇘" },
    NOTE = { icon = "" },
  },
})

vim.g.baleia = baleia.setup({})

binary.setup({
  style = "dark",
  colors = {
    fg = "#000000",
    bg = "#CCCCCC",
  },
})

local color_toggle = function()
  local ibl_exists, ibl = pcall(require, "ibl")
  local lualine_exists, lualine = pcall(require, "lualine")

  local is_binary = vim.g.colors_name == "binary"
  if is_binary then
    vim.cmd.colorscheme("darkrose")
    if ibl_exists then
      ibl.update({
        enabled = true,
        indent = { highlight = { "IblIndent1", "IblIndent2", "IblIndent3", "IblIndent4", "IblIndent5", "IblIndent6" } },
        scope = { show_start = true, show_end = true, highlight = { "IblScopeStart", "IblScopeEnd" } },
      })
    end
    if lualine_exists then
      lualine.hide({ unhide = true, place = { "statusline" } })
    end
  else
    if ibl_exists then
      ibl.update({
        enabled = false,
        indent = { highlight = "IblIndent" },
        scope = { show_start = false, show_end = false, highlight = "IblScope" },
      })
    end
    if lualine_exists then
      lualine.hide({ unhide = false, place = { "statusline" } })
    end
    vim.cmd.colorscheme("binary")
  end
end

wk.add({
  { "<Leader>w", color_toggle, desc = "Binary color toggle" },
})
