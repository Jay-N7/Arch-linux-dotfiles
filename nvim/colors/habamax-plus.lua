-- ~/.config/nvim/colors/habamax-plus.lua
-- Vim's built-in "habamax" colours, rewritten as a Lua scheme with the extras habamax lacks
-- (treesitter, LSP, diagnostics, telescope, nvim-cmp, render-markdown).
-- Same palette as ~/.config/kitty/habamax.conf. Plain file, no plugin: `:colorscheme habamax-plus`.

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then vim.cmd("syntax reset") end
vim.o.background = "dark"
vim.g.colors_name = "habamax-plus"

local c = {
  bg      = "#1c1c1c",
  bg1     = "#262626", -- floats, popups, folds
  bg2     = "#303030", -- cursorline
  bg3     = "#3a3a3a", -- menus, colorcolumn
  sel     = "#585858", -- menu selection, line numbers
  comment = "#767676",
  dim     = "#9e9e9e",
  fg      = "#c7c7c7",
  bright  = "#dadada",

  teal    = "#87afaf", -- identifiers, directories
  cyan    = "#5f8787", -- specials
  blue    = "#5f87af", -- types
  sky     = "#5fafd7", -- links
  mauve   = "#af87af", -- statements / keywords
  pink    = "#d787d7",
  green   = "#5faf5f", -- strings
  lime    = "#87d787", -- characters
  tan     = "#af875f", -- preproc
  sand    = "#d7af87", -- questions, wildmenu
  rose    = "#d75f87", -- constants, warnings
  orange  = "#ffaf5f", -- matches, changes
  red     = "#d75f5f", -- removed, errors
  red2    = "#af5f5f",

  visual  = "#1a3456",
  search  = "#374a44",
  incsrch = "#5a4a45",
  diffadd = "#273923",
  diffchg = "#37352f",
  diffdel = "#2f1f1a",
  difftxt = "#0f4f4f",
}

local hl = {
  -- editor UI
  Normal       = { fg = c.fg, bg = c.bg },
  NormalNC     = { link = "Normal" },
  NormalFloat  = { fg = c.fg, bg = c.bg1 },
  FloatBorder  = { fg = c.comment, bg = c.bg1 },
  FloatTitle   = { fg = c.bright, bg = c.bg1, bold = true },
  WinSeparator = { fg = c.bg3 },
  VertSplit    = { link = "WinSeparator" },
  EndOfBuffer  = { fg = c.sel },
  NonText      = { fg = c.sel },
  Whitespace   = { fg = c.bg3 },
  SpecialKey   = { fg = c.sel },
  Conceal      = { fg = c.sel },

  LineNr       = { fg = c.sel },
  LineNrAbove  = { link = "LineNr" },
  LineNrBelow  = { link = "LineNr" },
  CursorLineNr = { fg = c.bright, bold = true },
  CursorLine   = { bg = c.bg2 },
  CursorColumn = { bg = c.bg2 },
  ColorColumn  = { bg = c.bg3 },
  SignColumn   = { fg = c.sel },
  FoldColumn   = { fg = c.sel },
  Folded       = { fg = c.dim, bg = c.bg1 },
  Cursor       = { fg = "#000000", bg = c.bright },
  lCursor      = { fg = c.bg, bg = "#5fff00" },

  Visual       = { bg = c.visual },
  VisualNOS    = { fg = c.bg, bg = c.cyan },
  Search       = { bg = c.search },
  CurSearch    = { bg = c.incsrch, bold = true },
  IncSearch    = { bg = c.incsrch },
  Substitute   = { link = "IncSearch" },
  MatchParen   = { fg = "#ff00af", bold = true },

  StatusLine   = { fg = c.bg, bg = c.dim },
  StatusLineNC = { fg = c.bg, bg = c.comment },
  TabLine      = { fg = c.bg, bg = c.comment },
  TabLineFill  = { fg = c.bg, bg = c.comment },
  TabLineSel   = { fg = c.bg, bg = c.dim, bold = true },
  WinBar       = { fg = c.fg, bold = true },
  WinBarNC     = { fg = c.comment },

  Pmenu         = { bg = c.bg3 },
  PmenuSel      = { bg = c.sel },
  PmenuSbar     = { bg = c.bg3 },
  PmenuThumb    = { bg = c.comment },
  PmenuKind     = { fg = c.cyan, bg = c.bg3 },
  PmenuKindSel  = { fg = c.cyan, bg = c.sel },
  PmenuExtra    = { fg = c.comment, bg = c.bg3 },
  PmenuExtraSel = { fg = c.dim, bg = c.sel },
  PmenuMatch    = { fg = c.orange, bg = c.bg3 },
  PmenuMatchSel = { fg = c.orange, bg = c.sel },
  WildMenu      = { fg = c.bg, bg = c.sand, bold = true },

  Directory    = { fg = c.teal, bold = true },
  Title        = { bold = true },
  Question     = { fg = c.sand },
  MoreMsg      = { fg = c.green },
  ModeMsg      = { bold = true },
  MsgArea      = { fg = c.fg },
  ErrorMsg     = { fg = c.red2, bg = c.bg, reverse = true },
  WarningMsg   = { fg = c.rose },
  QuickFixLine = { bg = "#4f2f4f" },

  SpellBad     = { undercurl = true, sp = c.red },
  SpellCap     = { undercurl = true, sp = c.orange },
  SpellRare    = { undercurl = true, sp = c.pink },
  SpellLocal   = { undercurl = true, sp = "#5fd75f" },

  DiffAdd      = { bg = c.diffadd },
  DiffChange   = { bg = c.diffchg },
  DiffDelete   = { fg = c.comment, bg = c.diffdel },
  DiffText     = { bg = c.difftxt },
  Added        = { fg = "#5fd75f" },
  Changed      = { fg = c.orange },
  Removed      = { fg = c.red },

  -- syntax (straight from habamax)
  Comment      = { fg = c.comment },
  Constant     = { fg = c.rose },
  String       = { fg = c.green },
  Character    = { fg = c.lime },
  Number       = { link = "Constant" },
  Boolean      = { link = "Constant" },
  Float        = { link = "Constant" },
  Identifier   = { fg = c.teal },
  Function     = { fg = c.fg },
  Statement    = { fg = c.mauve },
  Keyword      = { link = "Statement" },
  Conditional  = { link = "Statement" },
  Repeat       = { link = "Statement" },
  Label        = { link = "Statement" },
  Exception    = { link = "Statement" },
  Operator     = { fg = c.fg },
  PreProc      = { fg = c.tan },
  Include      = { link = "PreProc" },
  Define       = { link = "PreProc" },
  Macro        = { link = "PreProc" },
  Type         = { fg = c.blue },
  StorageClass = { link = "Type" },
  Structure    = { link = "Type" },
  Typedef      = { link = "Type" },
  Special      = { fg = c.cyan },
  SpecialChar  = { link = "Special" },
  Delimiter    = { fg = c.dim },
  Tag          = { fg = c.teal },
  Debug        = { fg = c.cyan },
  Underlined   = { underline = true },
  Bold         = { bold = true },
  Italic       = { italic = true },
  Todo         = { fg = c.bright, bold = true },
  Error        = { bg = "#a03f2f" },

  -- treesitter (only where the default links aren't enough)
  ["@variable"]           = { fg = c.fg },
  ["@variable.builtin"]   = { fg = c.teal, italic = true },
  ["@variable.parameter"] = { fg = c.fg, italic = true },
  ["@variable.member"]    = { fg = c.teal },
  ["@property"]           = { fg = c.teal },
  ["@module"]             = { fg = c.blue },
  ["@constructor"]        = { fg = c.blue },
  ["@function.builtin"]   = { fg = c.cyan },
  ["@punctuation"]        = { fg = c.dim },
  ["@tag.attribute"]      = { fg = c.tan },
  ["@markup.heading"]     = { fg = c.bright, bold = true },
  ["@markup.link"]        = { fg = c.sky, underline = true },
  ["@markup.link.url"]    = { fg = c.sky, underline = true },
  ["@markup.raw"]         = { fg = c.green },
  ["@markup.strong"]      = { bold = true },
  ["@markup.italic"]      = { italic = true },
  ["@markup.list"]        = { fg = c.mauve },
  ["@comment.error"]      = { fg = c.red, bold = true },
  ["@comment.warning"]    = { fg = c.orange, bold = true },
  ["@comment.todo"]       = { link = "Todo" },
  ["@comment.note"]       = { fg = c.teal, bold = true },
  ["@diff.plus"]          = { link = "Added" },
  ["@diff.minus"]         = { link = "Removed" },
  ["@diff.delta"]         = { link = "Changed" },

  -- LSP
  LspReferenceText  = { bg = c.bg3 },
  LspReferenceRead  = { bg = c.bg3 },
  LspReferenceWrite = { bg = c.bg3 },
  LspInlayHint      = { fg = c.comment, italic = true },
  LspSignatureActiveParameter = { fg = c.orange, bold = true },

  -- diagnostics
  DiagnosticError = { fg = c.red },
  DiagnosticWarn  = { fg = c.orange },
  DiagnosticInfo  = { fg = c.sky },
  DiagnosticHint  = { fg = c.teal },
  DiagnosticOk    = { fg = c.green },
  DiagnosticUnderlineError = { undercurl = true, sp = c.red },
  DiagnosticUnderlineWarn  = { undercurl = true, sp = c.orange },
  DiagnosticUnderlineInfo  = { undercurl = true, sp = c.sky },
  DiagnosticUnderlineHint  = { undercurl = true, sp = c.teal },
  DiagnosticVirtualTextError = { fg = c.red, italic = true },
  DiagnosticVirtualTextWarn  = { fg = c.orange, italic = true },
  DiagnosticVirtualTextInfo  = { fg = c.sky, italic = true },
  DiagnosticVirtualTextHint  = { fg = c.teal, italic = true },
  DiagnosticUnnecessary      = { fg = c.comment },
  DiagnosticDeprecated       = { strikethrough = true },

  -- telescope
  TelescopeBorder         = { fg = c.sel },
  TelescopeTitle          = { fg = c.bright, bold = true },
  TelescopePromptPrefix   = { fg = c.teal },
  TelescopeSelection      = { bg = c.bg2, bold = true },
  TelescopeSelectionCaret = { fg = c.orange, bg = c.bg2 },
  TelescopeMatching       = { fg = c.orange, bold = true },

  -- nvim-cmp
  CmpItemAbbrMatch      = { fg = c.orange, bold = true },
  CmpItemAbbrMatchFuzzy = { fg = c.orange },
  CmpItemAbbrDeprecated = { fg = c.comment, strikethrough = true },
  CmpItemKind           = { fg = c.cyan },
  CmpItemMenu           = { fg = c.comment },

  -- render-markdown
  RenderMarkdownH1Bg = { bg = c.bg3 },
  RenderMarkdownH2Bg = { bg = c.bg2 },
  RenderMarkdownH3Bg = { bg = c.bg1 },
  RenderMarkdownH4Bg = { bg = c.bg1 },
  RenderMarkdownH5Bg = { bg = c.bg1 },
  RenderMarkdownH6Bg = { bg = c.bg1 },
  RenderMarkdownCode = { bg = c.bg1 },
  RenderMarkdownBullet    = { fg = c.mauve },
  RenderMarkdownChecked   = { fg = c.green },
  RenderMarkdownUnchecked = { fg = c.comment },

  -- netrw
  netrwDir      = { link = "Directory" },
  netrwClassify = { fg = c.teal },
  netrwExe      = { fg = c.green, bold = true },
  netrwSymLink  = { fg = c.cyan, italic = true },
}

local set = vim.api.nvim_set_hl
for group, spec in pairs(hl) do set(0, group, spec) end

-- :terminal uses the same 16 colours as kitty/habamax.conf
local term = {
  "#3a3a3a", "#af5f5f", "#5faf5f", "#af875f", "#5f87af", "#af87af", "#5f8787", "#9e9e9e",
  "#767676", "#d75f87", "#87d787", "#d7af87", "#5fafd7", "#d787d7", "#87afaf", "#c7c7c7",
}
for i, col in ipairs(term) do vim.g["terminal_color_" .. (i - 1)] = col end
