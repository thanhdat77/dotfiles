return {
  {
    name = "omarchy-theme-hotreload",
    dir = vim.fn.stdpath("config"),
    lazy = false,
    priority = 1000,
    config = function()
      local theme_file = vim.fn.expand("~/.local/state/omarchy/current/theme/neovim.lua")
      if vim.fn.filereadable(theme_file) == 0 then
        return
      end

      local function stat_sig(path)
        local st = (vim.uv or vim.loop).fs_stat(path)
        if not st then
          return nil
        end
        return string.format("%s:%s:%s:%s", st.ino or 0, st.size or 0, st.mtime.sec or 0, st.mtime.nsec or 0)
      end

      local function reload_omarchy_theme()
        if vim.fn.filereadable(theme_file) == 0 then
          return
        end
        local theme_name_file = vim.fn.expand("~/.local/state/omarchy/current/theme.name")
        local active_name = vim.fn.filereadable(theme_name_file) == 1
          and (vim.fn.readfile(theme_name_file)[1] or ""):gsub("%s+", "")
          or ""

        local theme_plugin_name = nil
        local theme_plugin_opts = nil
        local colorscheme = nil

        if active_name == "porcelain-clay" and vim.fn.isdirectory(vim.fn.expand("~/Projects/porcelain-clay.nvim")) == 1 then
          theme_plugin_name = "porcelain-clay.nvim"
          colorscheme = "porcelain-clay"
        else
          local ok, theme_spec = pcall(dofile, theme_file)
          if not ok or type(theme_spec) ~= "table" then
            return
          end
          for _, spec in ipairs(theme_spec) do
            if spec[1] and spec[1] ~= "LazyVim/LazyVim" then
              theme_plugin_name = spec.name or spec[1]:match("/([^/]+)$") or spec[1]
              theme_plugin_opts = spec.opts
            elseif spec[1] == "LazyVim/LazyVim" and spec.opts and spec.opts.colorscheme then
              colorscheme = spec.opts.colorscheme
            end
          end
        end

        if not colorscheme then
          return
        end

        vim.cmd("highlight clear")
        if vim.fn.exists("syntax_on") == 1 then
          vim.cmd("syntax reset")
        end
        local next_bg = "dark"
        local colors_toml = vim.fn.expand("~/.local/state/omarchy/current/theme/colors.toml")
        if vim.fn.filereadable(colors_toml) == 1 then
          for _, line in ipairs(vim.fn.readfile(colors_toml)) do
            local m = line:match('^%s*mode%s*=%s*["\'](light)["\']') or line:match('^%s*mode%s*=%s*["\'](dark)["\']')
            if m then
              next_bg = m
              break
            end
          end
        elseif vim.fn.filereadable(vim.fn.expand("~/.local/state/omarchy/current/theme/light.mode")) == 1 then
          next_bg = "light"
        end
        vim.o.background = next_bg

        local lazy_plugins = require("lazy.core.config").plugins
        local plugin = theme_plugin_name and lazy_plugins[theme_plugin_name] or nil
        if plugin then
          if theme_plugin_opts ~= nil then
            plugin.opts = theme_plugin_opts
          end
          local plugin_lua = plugin.dir .. "/lua"
          require("lazy.core.util").walkmods(plugin_lua, function(modname)
            package.loaded[modname] = nil
            package.preload[modname] = nil
          end)
          if plugin._.loaded then
            pcall(require("lazy.core.loader").reload, plugin)
          else
            pcall(require("lazy.core.loader").load, plugin, { cmd = "OmarchyThemeReload" })
          end
        else
          pcall(require("lazy.core.loader").colorscheme, colorscheme)
        end

        vim.defer_fn(function()
          pcall(vim.cmd.colorscheme, colorscheme)
          vim.api.nvim_exec_autocmds("ColorScheme", { modeline = false })
          vim.cmd("redraw!")
        end, 10)
      end

      local last_sig = stat_sig(theme_file)
      local uv = vim.uv or vim.loop
      local timer = uv.new_timer()
      if timer then
        timer:start(
          1500,
          1500,
          vim.schedule_wrap(function()
            local cur = stat_sig(theme_file)
            if cur and cur ~= last_sig then
              last_sig = cur
              reload_omarchy_theme()
            end
          end)
        )
        vim.api.nvim_create_autocmd("VimLeavePre", {
          callback = function()
            if not timer:is_closing() then
              timer:stop()
              timer:close()
            end
          end,
        })
      end

      vim.api.nvim_create_autocmd("User", {
        pattern = "LazyReload",
        callback = function()
          last_sig = stat_sig(theme_file)
          vim.schedule(reload_omarchy_theme)
        end,
      })
    end,
  },
}
