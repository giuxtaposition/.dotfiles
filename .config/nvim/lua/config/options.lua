vim.g.have_nerd_font = true

local opt = vim.o

-- Line numbers
opt.relativenumber = true
opt.number = true -- Show absolute line number on cursor line

-- Tabs & indentation
opt.tabstop = 2 -- 2 spaces for tabs
opt.shiftwidth = 2 -- 2 spaces for indent width
opt.expandtab = true -- Expand tab to spaces
opt.smartindent = true -- Smart indenting on new lines

-- Line wrapping
opt.wrap = false

-- Search settings
opt.ignorecase = true -- Ignore case when searching
opt.smartcase = true -- If you include mixed case in your search, assume you want case-sensitive
opt.infercase = true -- Infer case in built-in completion
vim.opt.path:append("**") -- Search in sub-directories
vim.opt.wildignore:append({ "*/node_modules/*" }) -- Ignore node_modules when searching

-- Cursor line
opt.cursorline = true -- Highlight the current cursor line

-- Appearance
opt.termguicolors = true
opt.signcolumn = "yes" -- Show sign column so that text doesn't shift
opt.colorcolumn = "+2" -- Draw column on the right of maximum width
opt.winborder = "rounded"
opt.showmode = false -- Don't show mode since we have a statusline

-- Clipboard
vim.opt.clipboard:append("unnamedplus") -- Use system clipboard as default register

-- Split windows
opt.splitright = true -- Split vertical window to the right
opt.splitbelow = true -- Split horizontal window to the bottom

-- Turn off swapfile
opt.swapfile = false

-- Sets how neovim will display certain whitespace characters in the editor.
opt.list = true
opt.listchars = "extends:…,nbsp:␣,precedes:…,tab:  ,trail:·"

-- Preview substitutions live, as you type!
opt.inccommand = "split"

opt.mouse = "" -- Disable mouse

opt.formatoptions = "rqnl1j" -- Improve comment editing

opt.scrolloff = 99 -- Minimum lines to keep above and below cursor
opt.scrolloffpad = 1 -- Minimum number of screen lines to keep above and below the cursor when scrolloff is set

-- Spell checking
opt.spell = true
opt.spelllang = "en_us,it"
opt.spelloptions = "camel" -- Treat camelCase word parts as separate words
opt.iskeyword = "@,48-57,_,192-255,-" -- Treat dash as `word` textobject part

-- Folding
opt.foldcolumn = "1"
opt.foldlevelstart = 99
opt.foldtext = ""
opt.foldmethod = "indent" -- Fallback, set to LSP if available.

-- UI characters.
vim.opt.fillchars = {
  fold = " ",
  foldopen = "",
  foldclose = "",
  foldsep = " ",
  foldinner = " ",
  diff = "╱",
  eob = " ",
}

opt.smoothscroll = true

opt.updatetime = 250 -- Idle delay before CursorHold fires (word highlight, image preview)

opt.undofile = true -- Save undo history
