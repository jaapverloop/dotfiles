vim.g.mapleader = ' '

-- Options ---------------------------------------------------------------------

vim.opt.autocomplete = true
vim.opt.colorcolumn = '80'
vim.opt.complete = 'o,.,w,b'
vim.opt.completeopt = 'menuone,noselect,fuzzy,popup'
vim.opt.cursorline = true
vim.opt.expandtab = true
vim.opt.ignorecase = true
vim.opt.inccommand = 'split'
vim.opt.list = true
vim.opt.listchars = 'tab:▸ ,trail:.'
vim.opt.number = true
vim.opt.numberwidth = 5
vim.opt.pumheight = 10
vim.opt.relativenumber = true
vim.opt.scrolloff = 5
vim.opt.shiftround = true
vim.opt.shiftwidth = 4
vim.opt.shortmess:append({ W = true, I = true, c = true, C = true })
vim.opt.sidescrolloff = 5
vim.opt.signcolumn = 'yes'
vim.opt.smartcase = true
vim.opt.smartindent = true
vim.opt.softtabstop = 4
vim.opt.splitbelow = true
vim.opt.splitkeep = 'screen'
vim.opt.splitright = true
vim.opt.swapfile = false
vim.opt.tabstop = 4
vim.opt.undofile = true
vim.opt.updatetime = 300
vim.opt.virtualedit = 'onemore'
vim.opt.visualbell = true
vim.opt.wrap = false
vim.opt.writebackup = false

-- Keymaps ---------------------------------------------------------------------

-- save and quit
vim.keymap.set('n', '<leader>q', '<cmd>confirm qa<CR>', { desc = 'Quit all' })
vim.keymap.set('n', '<leader>w', '<cmd>update<CR>', { desc = 'Save buffer' })
vim.keymap.set('n', '<leader>x', '<cmd>x<CR>', { desc = 'Save buffer and close' })

-- search and clipboard
vim.keymap.set('n', '<Esc>', '<cmd>noh<CR><Esc>', { desc = 'Clear search highlight' })
vim.keymap.set('v', '<leader>y', '"+y', { desc = 'Copy selection to clipboard' })

-- indent and keep the selection
vim.keymap.set('v', '<', '<gv', { desc = 'Indent left and reselect' })
vim.keymap.set('v', '>', '>gv', { desc = 'Indent right and reselect' })

-- move line(s) up/down
vim.keymap.set('n', '<M-k>', '<cmd>m .-2<CR>==', { desc = 'Move line(s) up' })
vim.keymap.set('n', '<M-j>', '<cmd>m .+1<CR>==', { desc = 'Move line(s) down' })
vim.keymap.set('v', '<M-k>', ':m \'<-2<CR>gv=gv', { desc = 'Move line(s) up' })
vim.keymap.set('v', '<M-j>', ':m \'>+1<CR>gv=gv', { desc = 'Move line(s) down' })

-- windows: split
vim.keymap.set('n', '<leader>v', '<cmd>vsplit<CR>', { desc = 'Split window right' })
vim.keymap.set('n', '<leader>-', '<cmd>split<CR>', { desc = 'Split window down' })

-- windows: focus
vim.keymap.set('n', '<leader>h', '<C-w>h', { desc = 'Focus window left' })
vim.keymap.set('n', '<leader>j', '<C-w>j', { desc = 'Focus window below' })
vim.keymap.set('n', '<leader>k', '<C-w>k', { desc = 'Focus window above' })
vim.keymap.set('n', '<leader>l', '<C-w>l', { desc = 'Focus window right' })

-- windows: move
vim.keymap.set('n', '<leader>H', '<C-w>H', { desc = 'Move window to far left' })
vim.keymap.set('n', '<leader>J', '<C-w>J', { desc = 'Move window to bottom' })
vim.keymap.set('n', '<leader>K', '<C-w>K', { desc = 'Move window to top' })
vim.keymap.set('n', '<leader>L', '<C-w>L', { desc = 'Move window to far right' })

-- windows: equalise
vim.keymap.set('n', '<leader>=', '<C-w>=', { desc = 'Equalise windows' })

-- windows: resize mode, h/j/k/l push the border until another key is pressed
vim.keymap.set('n', '<leader>r', function()
  local directions = {
    h = 'h', j = 'j', k = 'k', l = 'l',
    [vim.keycode('<Left>')] = 'h',
    [vim.keycode('<Down>')] = 'j',
    [vim.keycode('<Up>')] = 'k',
    [vim.keycode('<Right>')] = 'l',
  }

  while true do
    vim.api.nvim_echo({ { '-- RESIZE --', 'ModeMsg' } }, false, {})
    vim.cmd.redraw()

    local ok, key = pcall(vim.fn.getcharstr)
    local direction = ok and directions[key]
    if not direction then
      break
    end

    local vertical = direction == 'h' or direction == 'l'
    local grows = direction == 'l' or direction == 'j'
    local forward = vertical and 'l' or 'j'
    if vim.fn.winnr() == vim.fn.winnr(forward) then
      grows = not grows
    end

    local amount = (grows and '+' or '-') .. (vertical and 5 or 3)
    vim.cmd((vertical and 'vertical ' or '') .. 'resize ' .. amount)
  end

  vim.api.nvim_echo({ { '' } }, false, {})
end, { desc = 'Resize windows with h/j/k/l until another key is pressed' })

-- windows: zoom, maximise the current window and restore the layout on the next press
vim.keymap.set('n', '<leader>z', function()
  if vim.t.zoom_restore then
    vim.cmd(vim.t.zoom_restore)
    vim.t.zoom_restore = nil

    return
  end

  vim.t.zoom_restore = vim.fn.winrestcmd()
  vim.cmd.wincmd('|')
  vim.cmd.wincmd('_')
end, { desc = 'Toggle window zoom' })

-- Autocommands ----------------------------------------------------------------

local augroup = vim.api.nvim_create_augroup('custom', { clear = true })

-- only show the cursorline in the focused window, outside insert mode
vim.api.nvim_create_autocmd({ 'InsertLeave', 'WinEnter' }, {
  group = augroup,
  callback = function() vim.opt.cursorline = true end,
})

vim.api.nvim_create_autocmd({ 'InsertEnter', 'WinLeave' }, {
  group = augroup,
  callback = function() vim.opt.cursorline = false end,
})

-- highlight yanked text
vim.api.nvim_create_autocmd('TextYankPost', {
  group = augroup,
  callback = function() vim.hl.on_yank() end,
})

-- Plugins ---------------------------------------------------------------------

-- reinstall treesitter parsers after the plugin updates; must be set before vim.pack.add
vim.api.nvim_create_autocmd('PackChanged', {
  group = augroup,
  callback = function(ev)
    if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
      if not ev.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end

      vim.cmd('TSUpdate')
    end
  end,
})

vim.pack.add({
  { src = 'https://github.com/catppuccin/nvim', name = 'catppuccin' },
  'https://github.com/folke/snacks.nvim',
  { src = 'https://github.com/kylechui/nvim-surround', version = vim.version.range('3') },
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/nvim-lualine/lualine.nvim',
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' },
  'https://github.com/nvim-tree/nvim-web-devicons',
  'https://github.com/stevearc/oil.nvim',
}, { confirm = false })

-- catppuccin: colorscheme
require('catppuccin').setup({ flavour = 'mocha' })
vim.cmd.colorscheme('catppuccin-nvim')

-- lualine: statusline
require('lualine').setup({
  options = {
    theme = 'catppuccin-nvim',
    icons_enabled = false,
    section_separators = '',
    component_separators = '┊',
  },
})

-- gitsigns: git signs and inline blame
require('gitsigns').setup({
  current_line_blame = true,
  current_line_blame_opts = {
    virt_text_pos = 'right_align',
    delay = 1000,
    ignore_whitespace = false,
  },
})

-- nvim-surround: add/change/delete surrounding pairs
require('nvim-surround').setup({})

-- oil: file explorer
require('oil').setup({
  view_options = {
    show_hidden = true,
  },
})

vim.keymap.set('n', '-', '<cmd>Oil<CR>', { desc = 'Open parent directory' })
vim.keymap.set('n', '<leader>os', '<cmd>split | Oil<CR>', { desc = 'Open parent directory in horizontal split' })
vim.keymap.set('n', '<leader>ov', '<cmd>vsplit | Oil<CR>', { desc = 'Open parent directory in vertical split' })

-- snacks: picker and terminal
require('snacks').setup({
  picker = {
    layout = {
      preview = false,
      border = 'rounded',
    },
  },
})

-- snacks: no autocomplete in the picker input, its popup stops the list from filtering
vim.api.nvim_create_autocmd('FileType', {
  group = augroup,
  pattern = 'snacks_picker_input',
  callback = function(args) vim.bo[args.buf].autocomplete = false end,
})

-- snacks: picker keymaps
vim.keymap.set('n', '<leader>ff', function() Snacks.picker.files() end, { desc = 'Find files' })
vim.keymap.set('n', '<leader>fb', function() Snacks.picker.buffers() end, { desc = 'Find buffers' })
vim.keymap.set('n', '<leader>fl', function() Snacks.picker.loclist() end, { desc = 'Find in location list' })
vim.keymap.set('n', '<leader>fq', function() Snacks.picker.qflist() end, { desc = 'Find in quickfix list' })
vim.keymap.set('n', '<leader>fk', function() Snacks.picker.keymaps() end, { desc = 'Find keymaps' })
vim.keymap.set('n', '<leader>fm', function() Snacks.picker.marks() end, { desc = 'Find marks' })
vim.keymap.set('n', '<leader>gl', function() Snacks.picker.lines() end, { desc = 'Grep lines in buffer' })
vim.keymap.set('n', '<leader>gb', function() Snacks.picker.grep_buffers() end, { desc = 'Grep open buffers' })
vim.keymap.set('n', '<leader>gg', function() Snacks.picker.grep() end, { desc = 'Grep files' })
vim.keymap.set({ 'n', 'x' }, '<leader>gw', function() Snacks.picker.grep_word() end, { desc = 'Grep word or selection' })

-- snacks: terminal keymaps
vim.keymap.set('n', '<leader>tt', function() Snacks.terminal.toggle() end, { desc = 'Toggle terminal' })
vim.keymap.set('n', '<leader>to', function() Snacks.terminal.open() end, { desc = 'Open new terminal' })
vim.keymap.set('n', '<leader>tf', function() Snacks.terminal.focus() end, { desc = 'Focus terminal' })

-- nvim-treesitter: parsers
require('nvim-treesitter').install({
  'bash',
  'css',
  'dockerfile',
  'gitignore',
  'html',
  'javascript',
  'jsdoc',
  'json',
  'just',
  'markdown',
  'php',
  'phpdoc',
  'python',
  'toml',
  'tsx',
  'typescript',
  'yaml',
  'xml',
})

-- nvim-treesitter: highlighting and indenting per filetype
vim.api.nvim_create_autocmd('FileType', {
  group = augroup,
  callback = function(args)
    local language = vim.treesitter.language.get_lang(args.match) or args.match
    if not pcall(vim.treesitter.language.add, language) then
      return
    end

    if not pcall(vim.treesitter.start, args.buf, language) then
      return
    end

    vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

-- LSP -------------------------------------------------------------------------

-- servers are installed via Homebrew, nvim-lspconfig provides their configs
vim.lsp.enable({
  'clangd',
  'cssls',
  'eslint',
  'html',
  'jsonls',
  'lua_ls',
  'phpantom_lsp',
  'pyright',
  'tailwindcss',
  'ts_ls',
})

-- lua_ls: know the Neovim runtime and the globals of these configs
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      diagnostics = { globals = { 'Snacks', 'rex' } },
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME },
      },
    },
  },
})

-- per buffer: keymaps and native completion
vim.api.nvim_create_autocmd('LspAttach', {
  group = augroup,
  callback = function(event)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = event.buf, desc = 'Go to definition' })

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
    end
  end,
})

-- diagnostics
vim.diagnostic.config({
  severity_sort = true,
  virtual_lines = { current_line = true },
})
