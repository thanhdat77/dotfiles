return {
  {
    "HiPhish/rainbow-delimiters.nvim",
    lazy = false,
    init = function()
      vim.g.rainbow_delimiters = {
        highlight = {
          "RainbowDelimiterViolet",
          "RainbowDelimiterBlue",
          "RainbowDelimiterGreen",
          "RainbowDelimiterOrange",
          "RainbowDelimiterCyan",
          "RainbowDelimiterRed",
        },
      }
    end,
  },
}
