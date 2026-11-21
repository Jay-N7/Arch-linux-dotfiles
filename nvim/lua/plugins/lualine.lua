return {
    'nvim-lualine/lualine.nvim',
    config = function()
        -- matches colors/monochrome.lua + kitty/monochrome-theme.conf
        local my_theme = {
            normal = {
                a = { bg = '#c9b0f0', fg = '#000000', gui = 'bold' }, -- purple
                b = { bg = '#262626', fg = '#ffffff' },
                c = { bg = '#111111', fg = '#cccccc' },
            },
            insert = {
                a = { bg = '#ffffff', fg = '#000000', gui = 'bold' }, -- white
            },
            command = {
                a = { bg = '#ff5f5f', fg = '#000000', gui = 'bold' }, -- red
            },
            visual = {
                a = { bg = '#000000', fg = '#ffffff', gui = 'bold' }, -- black
            },
            replace = {
                a = { bg = '#ff5f5f', fg = '#000000', gui = 'bold' }, -- red
            },
            inactive = {
                a = { bg = '#000000', fg = '#5a5a5a' },
                b = { bg = '#000000', fg = '#5a5a5a' },
                c = { bg = '#000000', fg = '#5a5a5a' },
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

