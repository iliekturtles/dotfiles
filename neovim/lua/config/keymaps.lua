-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
local mc = vim.api.nvim_create_namespace("nvim.multicursor")

-- Multicursor fix backport.
-- https://github.com/LazyVim/LazyVim/blob/e2208579f588bc8070114e7d283e91217a6b8524/lua/lazyvim/config/keymaps.lua#L51
-- Clear search and stop snippet on escape
vim.keymap.set({ "i", "n", "s" }, "<esc>", function()
  if vim.fn.mode() == "n" then
    vim.api.nvim_buf_clear_namespace(0, mc, 0, -1)
  end
  vim.cmd("noh")
  LazyVim.cmp.actions.snippet_stop()
  return "<esc>"
end, { expr = true, desc = "Escape and Clear hlsearch" })

-- Map ), ( to rotate through multicursors.
vim.keymap.set("n", ")", function()
    local row, col = vim.pos.cursor(0):to_extmark()

    vim.api.nvim_buf_set_extmark(0, mc, row, col, {})
    vim.cmd('normal! ]C')
  end, { desc = "Rotate to previous cursor" })
vim.keymap.set("n", "(", function()
    local row, col = vim.pos.cursor(0):to_extmark()

    vim.api.nvim_buf_set_extmark(0, mc, row, col, {})
    vim.cmd('normal! [C')
  end, { desc = "Rotate to next cursor" })

-- Map M-z to toggle zoom.
Snacks.toggle.zoom():map("<M-z>")

-- Map ^ to select all.
vim.keymap.set({ "n", "v" }, "^", "vag", { desc = "Select all", remap = true })

-- Swap p and P's functionality.
vim.keymap.set("v", "p", "P", { desc = "Replace (no yank)", remap = false })
vim.keymap.set("v", "P", "p", { desc = "Replace (yank)", remap = false })

-- Map c/d/s/x to operate without yanking and <localleader> to yank.
for key, desc in pairs({
  ["c"] = "Change",
  ["C"] = "Change till line",
  ["d"] = "Delete",
  ["D"] = "Delete till line",
  ["s"] = "Substitute",
  ["x"] = "Delete character",
  ["X"] = "Delete character",
}) do
  -- stylua: ignore
  for _, f in ipairs({ function(v) return v end, string.toupper, }) do
    local k = f(key)

    -- stylua: ignore
    vim.keymap.set({ "n", "v" }, k, function() return reg() .. k end, { desc = desc .. " (no yank)", expr = true, remap = false })
    vim.keymap.set({ "n", "v" }, "<localleader>" .. k, k, { desc = desc .. " (yank)", remap = false })
  end
end

-- Return blackhole register unless a specific register is selected.
function reg()
  local r = vim.v.register == "+" and '"_' or ""

  return r
end
