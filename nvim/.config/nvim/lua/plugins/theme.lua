-- Auto-load the active Omarchy theme spec when running on Omarchy.
-- Uses bespoke porcelain-clay.nvim when Omarchy's active theme is porcelain-clay,
-- syncs with any other Omarchy theme, and falls back cleanly outside Omarchy.
local omarchy_dir = vim.fn.expand("~/.local/state/omarchy/current")
local omarchy_theme_dir = omarchy_dir .. "/theme"
local omarchy_theme = omarchy_theme_dir .. "/neovim.lua"
local local_pc = vim.fn.expand("~/Projects/porcelain-clay.nvim")
local has_local_pc = vim.fn.isdirectory(local_pc) == 1

local function read_trimmed(path)
  if vim.fn.filereadable(path) == 1 then
    local lines = vim.fn.readfile(path)
    if lines and lines[1] then
      return (lines[1]:gsub("^%s+", ""):gsub("%s+$", ""))
    end
  end
  return nil
end

local function apply_omarchy_bg_mode()
  local colors_toml = omarchy_theme_dir .. "/colors.toml"
  if vim.fn.filereadable(colors_toml) == 1 then
    for _, line in ipairs(vim.fn.readfile(colors_toml)) do
      local m = line:match('^%s*mode%s*=%s*["\'](light)["\']') or line:match('^%s*mode%s*=%s*["\'](dark)["\']')
      if m then
        vim.o.background = m
        return
      end
    end
  end
  if vim.fn.filereadable(omarchy_theme_dir .. "/light.mode") == 1 then
    vim.o.background = "light"
  end
end

local function porcelain_clay_spec()
  vim.o.background = "light"
  local plugin = has_local_pc
      and { dir = local_pc, name = "porcelain-clay.nvim", lazy = false, priority = 1000 }
    or { "thanhdat77/porcelain-clay.nvim", name = "porcelain-clay.nvim", lazy = false, priority = 1000 }
  return {
    plugin,
    {
      "LazyVim/LazyVim",
      opts = {
        colorscheme = "porcelain-clay",
      },
    },
  }
end

if vim.fn.filereadable(omarchy_theme) == 1 then
  if read_trimmed(omarchy_dir .. "/theme.name") == "porcelain-clay" and has_local_pc then
    return porcelain_clay_spec()
  end
  apply_omarchy_bg_mode()
  local ok, spec = pcall(dofile, omarchy_theme)
  if ok and type(spec) == "table" then
    return spec
  end
end

if has_local_pc then
  return porcelain_clay_spec()
end

vim.o.background = "light"
return {
  {
    "projekt0n/github-nvim-theme",
    lazy = false,
    priority = 1000,
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "github_light",
    },
  },
}
