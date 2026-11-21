-- ~/.config/nvim/colors/monochrome.lua
-- Monochrome + light purple accent + red for errors.
-- Same palette as ~/.config/kitty/monochrome-theme.conf.
-- Plain colorscheme file, no plugin: `:colorscheme monochrome`.

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then vim.cmd("syntax reset") end
vim.o.background = "dark"
vim.g.colors_name = "monochrome"

local c = {
  bg      = "#000000",
  bg1     = "#111111", -- floats, popups
  bg2     = "#1a1a1a", -- cursorline, statusline
  bg3     = "#262626", -- search, folds
  line    = "#333333", -- borders, splits
  grey0   = "#3a3a3a",
  grey1   = "#5a5a5a", -- line numbers, whitespace
  grey2   = "#8a8a8a", -- comments
  grey3   = "#b4b4b4", -- strings
  grey4   = "#cccccc",
  fg      = "#dcdcdc",
  white   = "#ffffff",
  purple  = "#c9b0f0", -- THE accent: selected / important things
  purple2 = "#dcc8ff",
  red     = "#ff5f5f", -- errors only
  red2    = "#ff8080",
}

local hl = {
  -- editor UI
  Normal       = { fg = c.fg, bg = c.bg },
  NormalNC     = { fg = c.fg, bg = c.bg },
  NormalFloat  = { fg = c.fg, bg = c.bg1 },
  FloatBorder  = { fg = c.line, bg = c.bg1 },
  FloatTitle   = { fg = c.purple, bg = c.bg1, bold = true },
  WinSeparator = { fg = c.line },
  VertSplit    = { link = "WinSeparator" },
  EndOfBuffer  = { fg = c.bg },
  NonText      = { fg = c.grey0 },
  Whitespace   = { fg = c.grey0 },
  SpecialKey   = { fg = c.grey1 },
  Conceal      = { fg = c.grey2 },

  LineNr       = { fg = c.grey1 },
  LineNrAbove  = { fg = c.grey1 },
  LineNrBelow  = { fg = c.grey1 },
  CursorLineNr = { fg = c.purple, bold = true },
  CursorLine   = { bg = c.bg2 },
  CursorColumn = { bg = c.bg2 },
  ColorColumn  = { bg = c.bg2 },
  SignColumn   = { fg = c.grey1, bg = c.bg },
  FoldColumn   = { fg = c.grey1, bg = c.bg },
  Folded       = { fg = c.grey2, bg = c.bg3 },
  Cursor       = { fg = c.bg, bg = c.white },

  Visual       = { fg = c.bg, bg = c.purple },
  VisualNOS    = { link = "Visual" },
  Search       = { fg = c.white, bg = c.grey0, bold = true },
  CurSearch    = { fg = c.bg, bg = c.purple, bold = true },
  IncSearch    = { link = "CurSearch" },
  Substitute   = { link = "CurSearch" },
  MatchParen   = { fg = c.purple, bold = true, underline = true },

  StatusLine   = { fg = c.fg, bg = c.bg2 },
  StatusLineNC = { fg = c.grey1, bg = c.bg },
  TabLine      = { fg = c.grey2, bg = c.bg },
  TabLineFill  = { bg = c.bg },
  TabLineSel   = { fg = c.bg, bg = c.purple, bold = true },
  WinBar       = { fg = c.fg, bold = true },
  WinBarNC     = { fg = c.grey2 },

  Pmenu        = { fg = c.fg, bg = c.bg1 },
  PmenuSel     = { fg = c.bg, bg = c.purple, bold = true },
  PmenuSbar    = { bg = c.bg2 },
  PmenuThumb   = { bg = c.grey1 },
  PmenuMatch   = { fg = c.white, bold = true },
  PmenuMatchSel = { fg = c.bg, bg = c.purple, bold = true },
  WildMenu     = { link = "PmenuSel" },

  Directory    = { fg = c.purple, bold = true }, -- same as folders in ls
  Title        = { fg = c.white, bold = true },
  Question     = { fg = c.purple },
  MoreMsg      = { fg = c.purple },
  ModeMsg      = { fg = c.fg, bold = true },
  MsgArea      = { fg = c.fg },
  ErrorMsg     = { fg = c.red, bold = true },
  WarningMsg   = { fg = c.white, bold = true },
  QuickFixLine = { bg = c.bg3, bold = true },

  SpellBad     = { undercurl = true, sp = c.red },
  SpellCap     = { undercurl = true, sp = c.grey2 },
  SpellRare    = { undercurl = true, sp = c.grey2 },
  SpellLocal   = { undercurl = true, sp = c.grey2 },

  DiffAdd      = { bg = c.bg3 },
  DiffChange   = { bg = c.bg2 },
  DiffText     = { bg = c.grey0, bold = true },
  DiffDelete   = { fg = c.red },
  Added        = { fg = c.grey4 },
  Changed      = { fg = c.grey3 },
  Removed      = { fg = c.red },

  -- syntax: greys + weight; purple only for functions
  Comment      = { fg = c.grey2, italic = true },
  Constant     = { fg = c.white },
  String       = { fg = c.grey3 },
  Character    = { link = "String" },
  Number       = { fg = c.white },
  Boolean      = { fg = c.white, bold = true },
  Float        = { link = "Number" },
  Identifier   = { fg = c.fg },
  Function     = { fg = c.purple },
  Statement    = { fg = c.white, bold = true },
  Keyword      = { fg = c.white, bold = true },
  Conditional  = { link = "Keyword" },
  Repeat       = { link = "Keyword" },
  Label        = { link = "Keyword" },
  Exception    = { link = "Keyword" },
  Operator     = { fg = c.grey4 },
  PreProc      = { fg = c.grey4, bold = true },
  Include      = { link = "PreProc" },
  Define       = { link = "PreProc" },
  Macro        = { link = "PreProc" },
  Type         = { fg = c.grey4, italic = true },
  StorageClass = { link = "Keyword" },
  Structure    = { link = "Type" },
  Typedef      = { link = "Type" },
  Special      = { fg = c.grey4 },
  SpecialChar  = { fg = c.white },
  Delimiter    = { fg = c.grey2 },
  Tag          = { fg = c.purple },
  Underlined   = { underline = true },
  Bold         = { bold = true },
  Italic       = { italic = true },
  Todo         = { fg = c.bg, bg = c.purple, bold = true },
  Error        = { fg = c.red, bold = true },

  -- treesitter (only where the default links aren't enough)
  ["@variable"]           = { fg = c.fg },
  ["@variable.builtin"]   = { fg = c.white, italic = true },
  ["@variable.parameter"] = { fg = c.fg, italic = true },
  ["@variable.member"]    = { fg = c.fg },
  ["@property"]           = { fg = c.fg },
  ["@module"]             = { fg = c.grey4 },
  ["@constructor"]        = { fg = c.purple },
  ["@function.builtin"]   = { fg = c.purple, italic = true },
  ["@punctuation"]        = { fg = c.grey2 },
  ["@tag.attribute"]      = { fg = c.grey3 },
  ["@markup.heading"]     = { fg = c.white, bold = true },
  ["@markup.link"]        = { fg = c.purple, underline = true },
  ["@markup.link.url"]    = { fg = c.purple, underline = true },
  ["@markup.raw"]         = { fg = c.grey3 },
  ["@markup.strong"]      = { bold = true },
  ["@markup.italic"]      = { italic = true },
  ["@markup.list"]        = { fg = c.purple },
  ["@comment.error"]      = { fg = c.red, bold = true },
  ["@comment.warning"]    = { fg = c.white, bold = true },
  ["@comment.todo"]       = { link = "Todo" },
  ["@comment.note"]       = { fg = c.purple, bold = true },
  ["@diff.plus"]          = { link = "Added" },
  ["@diff.minus"]         = { link = "Removed" },
  ["@diff.delta"]         = { link = "Changed" },

  -- LSP
  LspReferenceText  = { bg = c.bg3 },
  LspReferenceRead  = { bg = c.bg3 },
  LspReferenceWrite = { bg = c.bg3 },
  LspInlayHint      = { fg = c.grey1, italic = true },
  LspSignatureActiveParameter = { fg = c.purple, bold = true },

  -- diagnostics: red = error, everything else grey
  DiagnosticError = { fg = c.red },
  DiagnosticWarn  = { fg = c.white },
  DiagnosticInfo  = { fg = c.grey3 },
  DiagnosticHint  = { fg = c.grey2 },
  DiagnosticOk    = { fg = c.grey3 },
  DiagnosticUnderlineError = { undercurl = true, sp = c.red },
  DiagnosticUnderlineWarn  = { undercurl = true, sp = c.white },
  DiagnosticUnderlineInfo  = { undercurl = true, sp = c.grey2 },
  DiagnosticUnderlineHint  = { undercurl = true, sp = c.grey1 },
  DiagnosticVirtualTextError = { fg = c.red, italic = true },
  DiagnosticVirtualTextWarn  = { fg = c.grey3, italic = true },
  DiagnosticVirtualTextInfo  = { fg = c.grey2, italic = true },
  DiagnosticVirtualTextHint  = { fg = c.grey1, italic = true },
  DiagnosticUnnecessary      = { fg = c.grey1 },
  DiagnosticDeprecated       = { strikethrough = true },

  -- telescope
  TelescopeBorder         = { fg = c.line },
  TelescopeTitle          = { fg = c.purple, bold = true },
  TelescopePromptPrefix   = { fg = c.purple },
  TelescopeSelection      = { fg = c.white, bg = c.bg2, bold = true },
  TelescopeSelectionCaret = { fg = c.purple, bg = c.bg2 },
  TelescopeMatching       = { fg = c.purple, bold = true },

  -- nvim-cmp
  CmpItemAbbrMatch      = { fg = c.purple, bold = true },
  CmpItemAbbrMatchFuzzy = { fg = c.purple },
  CmpItemAbbrDeprecated = { fg = c.grey1, strikethrough = true },
  CmpItemKind           = { fg = c.grey2 },
  CmpItemMenu           = { fg = c.grey1 },

  -- render-markdown
  RenderMarkdownH1Bg = { bg = c.bg3 },
  RenderMarkdownH2Bg = { bg = c.bg2 },
  RenderMarkdownH3Bg = { bg = c.bg1 },
  RenderMarkdownH4Bg = { bg = c.bg1 },
  RenderMarkdownH5Bg = { bg = c.bg1 },
  RenderMarkdownH6Bg = { bg = c.bg1 },
  RenderMarkdownCode = { bg = c.bg1 },
  RenderMarkdownBullet = { fg = c.purple },
  RenderMarkdownChecked   = { fg = c.purple },
  RenderMarkdownUnchecked = { fg = c.grey2 },

  -- netrw
  netrwDir     = { link = "Directory" },
  netrwClassify = { fg = c.purple },
  netrwExe     = { fg = c.grey4, bold = true },
  netrwSymLink = { fg = c.grey3, italic = true },
}

local set = vim.api.nvim_set_hl
for group, spec in pairs(hl) do set(0, group, spec) end

-- :terminal (and the floating terminal) use the same 16 colours as kitty
local term = {
  "#3a3a3a", "#ff5f5f", "#b4b4b4", "#e6e6e6", "#c9b0f0", "#a6a6a6", "#9c9c9c", "#dcdcdc",
  "#8a8a8a", "#ff8080", "#cccccc", "#f2f2f2", "#dcc8ff", "#c2c2c2", "#bdbdbd", "#ffffff",
}
for i, col in ipairs(term) do vim.g["terminal_color_" .. (i - 1)] = col end
