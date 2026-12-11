return {
    'nvim-lualine/lualine.nvim',
    config = function()
        -- matches colors/habamax-plus.lua + kitty/habamax.conf
        local my_theme = {
            normal = {
                a = { bg = '#87afaf', fg = '#1c1c1c', gui = 'bold' }, -- teal
                b = { bg = '#3a3a3a', fg = '#dadada' },
                c = { bg = '#262626', fg = '#9e9e9e' },
            },
            insert = {
                a = { bg = '#5faf5f', fg = '#1c1c1c', gui = 'bold' }, -- green
            },
            command = {
                a = { bg = '#d7af87', fg = '#1c1c1c', gui = 'bold' }, -- sand
            },
            visual = {
                a = { bg = '#af87af', fg = '#1c1c1c', gui = 'bold' }, -- mauve
            },
            replace = {
                a = { bg = '#d75f87', fg = '#1c1c1c', gui = 'bold' }, -- rose
            },
            inactive = {
                a = { bg = '#1c1c1c', fg = '#585858' },
                b = { bg = '#1c1c1c', fg = '#585858' },
                c = { bg = '#1c1c1c', fg = '#585858' },
            },
        }
        require('lualine').setup({
            options = {
                -- theme = "rose-pine"
                -- theme = "dracula"
                theme = my_theme
            }
        })
    end
}

