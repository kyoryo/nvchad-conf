vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"
vim.g.mapleader = " " -- Space as leader key
-- known issue: enter is not behaved like enter in quickfix list
-- vim.g.maplocalleader = "\r" -- Enter <CR> as local leader key
vim.g.maplocalleader = "\\" -- Enter \ as local leader key

vim.g.nvim_tree_respect_buf_cwd = 0

-- load local env vars from .env (gitignored)
do
  local env_file = vim.fn.stdpath "config" .. "/.env"
  if vim.loop.fs_stat(env_file) then
    for _, line in ipairs(vim.fn.readfile(env_file)) do
      local key, value = line:match "^%s*([%w_]+)%s*=%s*(.-)%s*$"
      if key and value ~= "" and not vim.env[key] then
        value = value:gsub('^"(.*)"$', "%1"):gsub("^'(.*)'$", "%1")
        vim.env[key] = value
      end
    end
  end
end

-- No MSVC on this machine: build treesitter parsers with `zig cc` (see scripts/zigcc.ps1).
-- Scoped to nvim's environment so other toolchains (cargo, go) are unaffected.
if vim.fn.has "win32" == 1 and vim.env.CC == nil and vim.fn.executable "cl" == 0 and vim.fn.executable "zig" == 1 then
  vim.env.CC = vim.fn.stdpath "config" .. "\\scripts\\zigcc.cmd"
end

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.loop.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath }
end

vim.opt.rtp:prepend(lazypath)

local lazy_config = require "configs.lazy"

-- load plugins
require("lazy").setup({
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  { import = "plugins" },
}, lazy_config)

-- load theme
dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")

require "options"
require "nvchad.autocmds"
require("vim._core.ui2").enable {}

vim.schedule(function()
  require "mappings"
end)
