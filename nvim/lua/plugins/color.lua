 -- return  { "Mofiqul/dracula.nvim",
 -- lazy=false,
 -- name = "dracula",
 -- priority = 1000,
 -- config = function()
 --     vim.cmd("colorscheme dracula-soft")
 -- end
 -- }

-- Active colour scheme: ~/.config/nvim/colors/monochrome.lua (plain file, no plugin).
-- To go back: change "monochrome" to "rose-pine" below, and in lualine.lua set theme = "rose-pine".
vim.cmd("colorscheme monochrome")

-- rose-pine stays installed but only loads if you run `:colorscheme rose-pine`
-- (lazy.nvim loads colorscheme plugins on demand), so it costs nothing at startup.
return  { "rose-pine/neovim",
lazy=true,
name = "rose-pine",
}
