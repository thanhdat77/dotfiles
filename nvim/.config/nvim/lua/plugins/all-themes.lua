return {
  -- Pre-declare Omarchy theme plugins lazily so switching to any stock or
  -- custom Omarchy theme can hot-reload without missing plugins.
  vim.fn.isdirectory(vim.fn.expand("~/Projects/porcelain-clay.nvim")) == 1
      and {
        dir = vim.fn.expand("~/Projects/porcelain-clay.nvim"),
        name = "porcelain-clay.nvim",
        lazy = true,
        priority = 1000,
      }
    or nil,
  {
    "omacom/aether.nvim",
    branch = "v3",
    name = "aether",
    lazy = true,
    priority = 1000,
  },
  {
    "projekt0n/github-nvim-theme",
    lazy = true,
    priority = 1000,
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = true,
    priority = 1000,
  },
  {
    "folke/tokyonight.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "ellisonleao/gruvbox.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "rebelot/kanagawa.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "rose-pine/neovim",
    name = "rose-pine",
    lazy = true,
    priority = 1000,
  },
  {
    "neanias/everforest-nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "kepano/flexoki-neovim",
    lazy = true,
    priority = 1000,
  },
  {
    "ribru17/bamboo.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "EdenEast/nightfox.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "tahayvr/matteblack.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "loctvl842/monokai-pro.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "ficcdaf/ashen.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "bjarneo/ethereal.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "bjarneo/hackerman.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "bjarneo/vantablack.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "bjarneo/white.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "OldJobobo/miasma.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "OldJobobo/retro-82.nvim",
    lazy = true,
    priority = 1000,
  },
  {
    "omacom-io/lumon.nvim",
    lazy = true,
    priority = 1000,
  },
}
