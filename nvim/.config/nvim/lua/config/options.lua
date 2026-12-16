-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- WSL2 clipboard via win32yank
if vim.fn.has("wsl") == 1 then
  vim.g.clipboard = {
    name = "win32yank",
    copy = { ["+"] = "win32yank.exe -i --crlf", ["*"] = "win32yank.exe -i --crlf" },
    paste = { ["+"] = "win32yank.exe -o --lf", ["*"] = "win32yank.exe -o --lf" },
    cache_enabled = 0,
  }
end
-- Function to clear backgrounds while preserving fg and other attributes
local function transparent_back()
  local groups = { "Normal", "NormalNC", "SignColumn", "NormalFloat", "StatusLine" }
  for _, group in ipairs(groups) do
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
    if ok then
      hl.bg = nil
      hl.ctermbg = nil
      vim.api.nvim_set_hl(0, group, hl)
    end
  end
end

-- Run it now and whenever you change a colorscheme
transparent_back()
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = transparent_back,
})

-- Auto save
vim.opt.autowrite = true
vim.opt.autowriteall = true

vim.api.nvim_create_autocmd("FileType", {
  pattern = "text",
  callback = function()
    vim.opt_local.wrap = false
  end,
})