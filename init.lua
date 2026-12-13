-- Disable netrw at the very start of init.lua (recommended by nvim-tree)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- UI & cursor
vim.opt.termguicolors = true
vim.opt.guicursor = "a:ver25"
vim.opt.number = true
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.scrolloff = 8
vim.opt.wrap = false
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Editing & indent
vim.opt.clipboard = "unnamedplus"
vim.opt.undofile = true
vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.smartindent = true

-- Search & behavior
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.confirm = true
vim.opt.updatetime = 250

-- Language-specific indentation
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_indent", { clear = true }),
  pattern = "go",
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
    vim.opt_local.softtabstop = 4
  end,
})
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_indent", { clear = false }),
  pattern = "python",
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
    vim.opt_local.softtabstop = 4
  end,
})

-- Install plugins using Neovim's built-in package manager (vim.pack)
vim.pack.add({
  "https://github.com/tomasiser/vim-code-dark",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-tree/nvim-tree.lua",
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/olimorris/codecompanion.nvim",
  "https://github.com/neovim/nvim-lspconfig",
  { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/nvim-mini/mini.pairs",
  "https://github.com/nvim-mini/mini.surround",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/nvim-lualine/lualine.nvim",
}, { confirm = false })

-- Transparent background (requires terminal opacity/blur to be enabled)
local function set_transparent_bg()
  local groups = {
    "Normal",
    "NormalNC",
    "NormalFloat",
    "FloatBorder",
    "SignColumn",
    "EndOfBuffer",
    "WinSeparator",
    "NvimTreeNormal",
    "NvimTreeNormalNC",
    "NvimTreeEndOfBuffer",
    "NvimTreeWinSeparator",
  }
  for _, name in ipairs(groups) do
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    hl.bg = nil
    hl.ctermbg = nil
    vim.api.nvim_set_hl(0, name, hl)
  end
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("user_transparent", { clear = true }),
  callback = set_transparent_bg,
})

vim.g.codedark_transparent = 1
vim.cmd.colorscheme("codedark")

require("nvim-tree").setup({
  view = {
    width = 30,
  },
  renderer = {
    group_empty = true,
  },
  filters = {
    dotfiles = false,
  },
  update_focused_file = {
    enable = true,
  },
})

local nvim_tree_group = vim.api.nvim_create_augroup("user_nvim_tree", { clear = true })

-- Auto-open nvim-tree on startup
vim.api.nvim_create_autocmd("VimEnter", {
  group = nvim_tree_group,
  callback = function(data)
    if vim.bo[data.buf].buftype ~= "" then
      return
    end
    local ft = vim.bo[data.buf].filetype
    if ft == "gitcommit" or ft == "gitrebase" or ft == "NvimTree" then
      return
    end

    local api = require("nvim-tree.api")
    if vim.fn.isdirectory(data.file) == 1 then
      vim.cmd.cd(data.file)
      api.tree.open()
    elseif data.file == "" then
      api.tree.open()
    else
      api.tree.toggle({ focus = false, find_file = true })
    end
  end,
})

-- Auto-quit nvim-tree when the last non-tree editor window closes
vim.api.nvim_create_autocmd("WinClosed", {
  group = nvim_tree_group,
  callback = function(ev)
    local closed_win = tonumber(ev.match)
    if not closed_win or not vim.api.nvim_win_is_valid(closed_win) then
      return
    end
    if vim.api.nvim_win_get_config(closed_win).relative ~= "" then
      return
    end
    vim.schedule(function()
      local normal_wins = vim.tbl_filter(function(w)
        return vim.api.nvim_win_is_valid(w) and vim.api.nvim_win_get_config(w).relative == ""
      end, vim.api.nvim_tabpage_list_wins(0))
      if #normal_wins == 1 then
        local buf = vim.api.nvim_win_get_buf(normal_wins[1])
        if vim.bo[buf].filetype == "NvimTree" then
          vim.cmd("silent! quit")
        end
      end
    end)
  end,
})

local fzf = require("fzf-lua")
fzf.setup({})

-- Treesitter highlighting & indentation
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- Completion
require("blink.cmp").setup({
  keymap = {
    preset = "enter",
    ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
  },
  completion = {
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
    },
    list = {
      selection = {
        preselect = true,
        auto_insert = false,
      },
    },
  },
  signature = { enabled = true },
  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
  },
})

-- Formatting (format on save)
local conform = require("conform")
conform.setup({
  formatters_by_ft = {
    go = { "goimports", "gofmt" },
    python = { "ruff_organize_imports", "ruff_format" },
  },
  format_on_save = {
    timeout_ms = 2000,
    lsp_format = "fallback",
  },
})

-- LSP (Go: gopls; Python: basedpyright + ruff)
vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = { border = "rounded" },
})

vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})

vim.lsp.config("gopls", {
  settings = {
    gopls = {
      staticcheck = true,
      completeUnimported = true,
      usePlaceholders = true,
      analyses = {
        unusedparams = true,
        shadow = true,
      },
    },
  },
})

vim.lsp.config("basedpyright", {
  settings = {
    basedpyright = {
      disableOrganizeImports = true,
      analysis = {
        typeCheckingMode = "standard",
      },
    },
  },
})

vim.lsp.enable({ "gopls", "basedpyright", "ruff" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end

    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
    end
    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    map("n", "gy", vim.lsp.buf.type_definition, "Go to type definition")
    map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
    map("n", "grr", fzf.lsp_references, "LSP references")
    map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("n", "<leader>cd", fzf.diagnostics_document, "Buffer diagnostics")
    map("n", "<leader>cD", fzf.diagnostics_workspace, "Workspace diagnostics")
    map("n", "<leader>cs", fzf.lsp_document_symbols, "Document symbols")
    map({ "n", "v" }, "<leader>cf", function()
      conform.format({ async = true, lsp_format = "fallback" })
    end, "Format buffer")
  end,
})

-- Git signs
local function toggle_git_blame()
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local b = vim.api.nvim_win_get_buf(w)
    if vim.bo[b].filetype == "gitsigns-blame" then
      vim.api.nvim_win_close(w, false)
      return
    end
  end
  require("gitsigns").blame()
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_gitsigns_blame", { clear = true }),
  pattern = "gitsigns-blame",
  callback = function(ev)
    vim.keymap.set("n", "gb", toggle_git_blame, { buffer = ev.buf, desc = "Close Git blame sidebar" })
  end,
})

require("gitsigns").setup({
  current_line_blame_opts = {
    delay = 300,
  },
  on_attach = function(bufnr)
    local gs = require("gitsigns")
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
    end
    map("n", "]h", function()
      gs.nav_hunk("next")
    end, "Next Git hunk")
    map("n", "[h", function()
      gs.nav_hunk("prev")
    end, "Prev Git hunk")
    map("n", "<leader>hp", gs.preview_hunk, "Preview Git hunk")
    map("n", "<leader>hs", gs.stage_hunk, "Stage Git hunk")
    map("n", "<leader>hr", gs.reset_hunk, "Reset Git hunk")
    map("n", "gb", toggle_git_blame, "Toggle Git blame sidebar (tig-style)")
    map("n", "<leader>hB", function()
      gs.blame_line({ full = true })
    end, "Git blame line popup")
    map("n", "<leader>hl", gs.toggle_current_line_blame, "Toggle inline Git blame")
  end,
})

-- Auto-pairs & surround
require("mini.pairs").setup()
require("mini.surround").setup()

-- Keymap popup hints
local wk = require("which-key")
wk.setup({
  delay = 300,
  win = { border = "rounded" },
})
wk.add({
  { "<leader>a", group = "AI (omp)" },
  { "<leader>c", group = "Code / LSP" },
  { "<leader>h", group = "Git Hunk" },
})

-- Statusline
require("lualine").setup({
  options = {
    theme = "auto",
    globalstatus = true,
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff", "diagnostics" },
    lualine_c = { { "filename", path = 1 } },
    lualine_x = { "encoding", "fileformat", "filetype" },
    lualine_y = { "progress" },
    lualine_z = { "location" },
  },
  extensions = { "nvim-tree", "fzf" },
})

require("codecompanion").setup({
  adapters = {
    acp = {
      omp = function()
        local helpers = require("codecompanion.adapters.acp.helpers")
        return {
          name = "omp",
          formatted_name = "omp",
          type = "acp",
          roles = {
            llm = "assistant",
            user = "user",
          },
          opts = {
            vision = true,
          },
          commands = {
            default = { "omp", "acp" },
          },
          defaults = {
            auth_method = "agent",
            mcpServers = {},
            timeout = 20000,
          },
          parameters = {
            protocolVersion = 1,
            clientCapabilities = {
              fs = { readTextFile = true, writeTextFile = true },
            },
            clientInfo = {
              name = "CodeCompanion.nvim",
              version = "1.0.0",
            },
          },
          handlers = {
            lifecycle = {
              setup = function()
                return true
              end,
            },
            request = {
              build_messages = helpers.build_messages,
            },
          },
        }
      end,
    },
  },
  interactions = {
    chat = { adapter = "omp" },
    cli = {
      agent = "omp",
      agents = {
        omp = {
          cmd = "omp",
          args = {},
          resume_args = { "--continue" },
          description = "omp CLI Agent",
          provider = "terminal",
        },
        pi = {
          cmd = "pi",
          args = {},
          resume_args = { "--continue" },
          description = "pi CLI Agent",
          provider = "terminal",
        },
        claude_code = {
          cmd = "claude",
          args = {},
          resume_args = { "--continue" },
          description = "Claude Code CLI",
          provider = "terminal",
        },
        codex = {
          cmd = "codex",
          args = {},
          resume_args = { "resume", "--last" },
          description = "OpenAI Codex CLI",
          provider = "terminal",
        },
        opencode = {
          cmd = "opencode",
          args = {},
          resume_args = { "--continue" },
          description = "OpenCode CLI",
          provider = "terminal",
        },
      },
    },
  },
})

-- Clear search highlight
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- Window navigation
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle NvimTree" })
vim.keymap.set("n", "<C-p>", fzf.files, { desc = "Find files" })
vim.keymap.set("n", "<leader>f", fzf.files, { desc = "Find files" })
vim.keymap.set("n", "<leader>g", fzf.live_grep, { desc = "Live grep" })
vim.keymap.set("n", "<leader>b", fzf.buffers, { desc = "Switch buffers" })
vim.keymap.set("n", "<leader>/", fzf.blines, { desc = "Search lines in buffer" })
vim.keymap.set("n", "<leader>o", fzf.oldfiles, { desc = "Recent files" })
vim.keymap.set({ "n", "v" }, "<leader>ac", "<cmd>CodeCompanionChat Toggle<cr>", { desc = "AI Chat toggle (omp ACP)" })
vim.keymap.set({ "n", "v" }, "<leader>at", function()
  require("codecompanion").toggle_cli()
end, { desc = "AI CLI toggle (omp TUI)" })
vim.keymap.set({ "n", "v" }, "<leader>ap", function()
  require("codecompanion").cli({ prompt = true })
end, { desc = "Prompt CLI agent" })
vim.keymap.set({ "n", "v" }, "<leader>as", function()
  require("codecompanion").cli("#{this}", { focus = false })
end, { desc = "Send buffer/selection to CLI agent" })
vim.keymap.set({ "n", "v" }, "<leader>aa", "<cmd>CodeCompanionActions<cr>", { desc = "AI Actions" })
vim.keymap.set("n", "<leader>r", function()
  vim.cmd.source(vim.fn.stdpath("config") .. "/init.lua")
  vim.notify("Config reloaded", vim.log.levels.INFO)
end, { desc = "Reload Neovim config" })

-- Terminal
vim.api.nvim_create_autocmd("TermOpen", {
  group = vim.api.nvim_create_augroup("user_terminal", { clear = true }),
  callback = function(ev)
    vim.opt_local.number = false
    vim.opt_local.signcolumn = "no"
    if vim.api.nvim_win_get_config(0).relative == "" then
      local opts = { buffer = ev.buf }
      vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", vim.tbl_extend("force", opts, { desc = "Exit terminal mode" }))
      vim.keymap.set("t", "<C-h>", "<C-\\><C-n><C-w>h", vim.tbl_extend("force", opts, { desc = "Move to left window" }))
      vim.keymap.set("t", "<C-j>", "<C-\\><C-n><C-w>j", vim.tbl_extend("force", opts, { desc = "Move to lower window" }))
      vim.keymap.set("t", "<C-k>", "<C-\\><C-n><C-w>k", vim.tbl_extend("force", opts, { desc = "Move to upper window" }))
      vim.keymap.set("t", "<C-l>", "<C-\\><C-n><C-w>l", vim.tbl_extend("force", opts, { desc = "Move to right window" }))
    end
  end,
})

local term_state = _G._user_term or {}
_G._user_term = term_state

local function toggle_bottom_terminal()
  if term_state.win and vim.api.nvim_win_is_valid(term_state.win) then
    vim.api.nvim_win_hide(term_state.win)
    term_state.win = nil
    return
  end

  vim.cmd("botright 15split")
  term_state.win = vim.api.nvim_get_current_win()
  if term_state.buf and vim.api.nvim_buf_is_valid(term_state.buf) and vim.bo[term_state.buf].buftype == "terminal" then
    vim.api.nvim_win_set_buf(term_state.win, term_state.buf)
  else
    vim.cmd("terminal")
    term_state.buf = vim.api.nvim_get_current_buf()
  end
  vim.cmd.startinsert()
end

vim.keymap.set({ "n", "t" }, "<C-`>", toggle_bottom_terminal, { desc = "Toggle bottom terminal" })
