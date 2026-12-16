return {
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options = opts.options or {}
      opts.options.theme = "auto"
    end,
  },

  {
    "LazyVim/LazyVim",
    opts = function()
      vim.opt.fillchars:append({ diff = " " })

      local set_theme_links = function()
        -- Keep custom YankHighlight (used in autocmds.lua) synced with active theme.
        vim.api.nvim_set_hl(0, "YankHighlight", { link = "IncSearch" })
      end

      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("UserThemeHighlights", { clear = true }),
        callback = set_theme_links,
      })
      vim.schedule(set_theme_links)
    end,
  },

  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        separator_style = "thin",
        always_show_bufferline = true,
      },
    },
  },
}
