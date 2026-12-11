 -- return  { "Mofiqul/dracula.nvim",
 -- lazy=false,
 -- name = "dracula",
 -- priority = 1000,
 -- config = function()
 --     vim.cmd("colorscheme dracula-soft")
 -- end
 -- }

-- Active colour scheme: ~/.config/nvim/colors/habamax-plus.lua (plain file, no plugin):
-- Vim's habamax plus treesitter/LSP/telescope/cmp groups. Same palette as kitty/habamax.conf.
-- To switch: change "habamax-plus" below (e.g. "habamax" for the stock one, or "rose-pine").
vim.cmd("colorscheme habamax-plus")

-- rose-pine stays installed but only loads if you run `:colorscheme rose-pine`
-- (lazy.nvim loads colorscheme plugins on demand), so it costs nothing at startup.
return  { "rose-pine/neovim",
lazy=true,
name = "rose-pine",
}
