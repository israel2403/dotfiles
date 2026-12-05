-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Duplicate line (using <leader>D to avoid Ctrl-d conflicts and LazyVim <leader>d prefix)
vim.keymap.set("n", "<leader>D", '"zyy"zp', { desc = "Duplicate Line" })

-- Disable Shift+C in normal/visual mode.
-- Vim's default C is `c$` (change-to-end-of-line) -- it deletes from the cursor
-- to the line end and drops you into insert mode. Remapped to <Nop> so an
-- accidental Shift+C is a no-op. Use `c$` (or visual-select then `c`)
-- explicitly when that behaviour is actually wanted.
vim.keymap.set({ "n", "x" }, "C", "<Nop>", { desc = "Disabled (was: change to end of line)" })

-- Disable Shift+R in normal/visual mode.
-- Vim's default R enters Replace mode (overwrite characters under the cursor).
-- It's easy to hit by accident when reaching for r (single-char replace) or R
-- when shift is still held. Remapped to <Nop>; if you genuinely need Replace
-- mode, type `:set noinsertmode | exec "normal! gR"` or use single-char `r`.
vim.keymap.set({ "n", "x" }, "R", "<Nop>", { desc = "Disabled (was: Replace mode)" })

-- Notes / Obsidian
local map = vim.keymap.set
local start_cwd = vim.g.nvim_start_cwd or vim.uv.cwd()

map("n", "<leader>yp", function()
  local path = vim.api.nvim_buf_get_name(0)

  if path == "" then
    vim.notify("Current buffer has no file path", vim.log.levels.WARN)
    return
  end

  path = vim.fn.fnamemodify(path, ":p")
  vim.fn.setreg("+", path)
  vim.notify("Copied file path: " .. path)
end, { desc = "Copy Absolute File Path" })

local function set_move_line_keymaps(opts)
  opts = opts or {}
  map("n", "J", ":move .+1<CR>==", vim.tbl_extend("force", opts, { desc = "Move line down" }))
  map("n", "K", ":move .-2<CR>==", vim.tbl_extend("force", opts, { desc = "Move line up" }))
  map("x", "J", ":move '>+1<CR>gv=gv", vim.tbl_extend("force", opts, { desc = "Move selection down" }))
  map("x", "K", ":move '<-2<CR>gv=gv", vim.tbl_extend("force", opts, { desc = "Move selection up" }))
end

set_move_line_keymaps()

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("move_line_keymaps_after_lsp_attach", { clear = true }),
  callback = function(event)
    set_move_line_keymaps({ buffer = event.buf })
  end,
})

-- TeamViewer can intercept <Esc>. Use `jk` as a remote-friendly insert-mode
-- escape chord; blink.cmp adds matching completion-dismiss behavior.
map("i", "jk", "<Esc>", { desc = "Exit Insert Mode" })

map("i", "<S-CR>", function()
  local line = vim.api.nvim_get_current_line()
  local indent, leader = line:match("^(%s*)(//)%s?")

  if leader then
    return "<CR>" .. indent .. leader .. " "
  end

  return "<CR>"
end, { expr = true, desc = "Continue Line Comment" })

-- Snacks picker can receive invalid line positions from some Kotlin stdlib LSP targets.
-- Use the built-in LSP jump for definitions so gd still works for those symbols.
map("n", "gd", function()
  vim.lsp.buf.definition({ reuse_win = true })
end, { desc = "Goto Definition" })

map("n", "<leader>ff", function()
  LazyVim.pick("files", { cwd = start_cwd, root = false })()
end, { desc = "Find Files (Start Dir)" })

map("n", "<leader><space>", function()
  LazyVim.pick("files", { cwd = start_cwd, root = false })()
end, { desc = "Find Files (Start Dir)" })

map("n", "<leader>nf", "<cmd>Telescope find_files cwd=~/notes<cr>", { desc = "Find notes" })
map("n", "<leader>ng", "<cmd>Telescope live_grep cwd=~/notes<cr>", { desc = "Grep notes" })

map("n", "<leader>ot", "<cmd>Obsidian today<cr>", { desc = "Open today's daily note" })
map("n", "<leader>oy", "<cmd>Obsidian yesterday<cr>", { desc = "Open yesterday's daily note" })
map("n", "<leader>on", "<cmd>Obsidian new<cr>", { desc = "Create new note" })
map("n", "<leader>oq", "<cmd>Obsidian quick_switch<cr>", { desc = "Quick switch note" })
map("n", "<leader>ob", "<cmd>Obsidian backlinks<cr>", { desc = "Show backlinks" })
map("n", "<leader>ol", "<cmd>Obsidian links<cr>", { desc = "Show links in current note" })
map("n", "<leader>or", "<cmd>Obsidian rename<cr>", { desc = "Rename note and backlinks" })
map("n", "<leader>op", "<cmd>Obsidian paste_img<cr>", { desc = "Paste image with obsidian.nvim" })

-- Switch buffers without leaving insert mode; follow the bufferline display order.
vim.keymap.set({ "n", "i" }, "<M-h>", "<Cmd>BufferLineCyclePrev<CR>", { desc = "Previous Buffer" })
vim.keymap.set({ "n", "i" }, "<M-l>", "<Cmd>BufferLineCycleNext<CR>", { desc = "Next Buffer" })

-- Move the current file within the directory where Neovim was launched.
map("n", "<leader>bm", function()
  require("config.move-file").move()
end, { desc = "Move File (Start Dir)" })

-- Keep numbered terminal sessions in a shared bottom split.
local current_terminal = 1
local max_terminals = 9

local function terminal_opts(slot)
  return {
    count = slot,
    cwd = start_cwd,
    win = {
      position = "bottom",
      height = 0.35,
      wo = {
        winbar = "Terminal " .. slot .. " / " .. max_terminals,
      },
    },
  }
end

local function get_terminal(slot)
  local opts = terminal_opts(slot)
  opts.create = false
  return Snacks.terminal.get(nil, opts)
end

local function hide_terminal(slot)
  local terminal = get_terminal(slot)
  if terminal then
    terminal:hide()
  end
end

local function focus_terminal(slot)
  if slot ~= current_terminal then
    hide_terminal(current_terminal)
  end
  current_terminal = slot
  local terminal, created = Snacks.terminal.get(nil, terminal_opts(slot))
  if not created then
    terminal:show():focus()
  end
end

local function toggle_terminal()
  Snacks.terminal.toggle(nil, terminal_opts(current_terminal))
end

local function new_terminal()
  for offset = 1, max_terminals do
    local slot = ((current_terminal + offset - 1) % max_terminals) + 1
    if not get_terminal(slot) then
      focus_terminal(slot)
      return
    end
  end

  focus_terminal(current_terminal % max_terminals + 1)
end

local function next_terminal()
  focus_terminal(current_terminal % max_terminals + 1)
end

local function previous_terminal()
  focus_terminal((current_terminal - 2) % max_terminals + 1)
end

local function terminal_status()
  vim.notify("Terminal " .. current_terminal .. " / " .. max_terminals, vim.log.levels.INFO)
end

vim.keymap.set({ "n", "t" }, "<C-/>", toggle_terminal, { desc = "Toggle Terminal" })
vim.keymap.set({ "n", "t" }, "<C-_>", toggle_terminal, { desc = "Toggle Terminal" })
vim.keymap.set({ "n", "t" }, "<C-kDivide>", toggle_terminal, { desc = "Toggle Terminal (numpad /)" })
vim.keymap.set({ "n", "t" }, "<C-t>", new_terminal, { desc = "New terminal tab" })
vim.keymap.set({ "n", "t" }, "<M-t>", new_terminal, { desc = "New terminal tab" })
vim.keymap.set({ "n", "t" }, "<M-]>", next_terminal, { desc = "Next terminal" })
vim.keymap.set({ "n", "t" }, "<M-[>", previous_terminal, { desc = "Previous terminal" })
vim.keymap.set("n", "<leader>tc", toggle_terminal, { desc = "Toggle terminal" })
vim.keymap.set("n", "<leader>tN", new_terminal, { desc = "New terminal tab" })
vim.keymap.set("n", "<leader>tn", next_terminal, { desc = "Next terminal" })
vim.keymap.set("n", "<leader>tp", previous_terminal, { desc = "Previous terminal" })
vim.keymap.set("n", "<leader>tt", terminal_status, { desc = "Current terminal" })

for slot = 1, max_terminals do
  vim.keymap.set("n", "<leader>t" .. slot, function()
    focus_terminal(slot)
  end, { desc = "Terminal " .. slot })
  vim.keymap.set({ "n", "t" }, "<M-" .. slot .. ">", function()
    focus_terminal(slot)
  end, { desc = "Terminal " .. slot })
end
