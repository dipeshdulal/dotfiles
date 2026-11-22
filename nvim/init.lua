-- Neovim started from the GUI (or a non-login shell) does not inherit nvm's
-- PATH. Mason-installed servers use `#!/usr/bin/env node`, so they quit
-- immediately with "env: node: No such file or directory".
-- Prepend the newest nvm Node to PATH before any plugin starts.
local nvm_versions = vim.fn.expand("~/.nvm/versions/node")
if vim.fn.isdirectory(nvm_versions) == 1 then
  local found = {}
  for _, name in ipairs(vim.fn.readdir(nvm_versions)) do
    local ok, version = pcall(vim.version.parse, (name:gsub("^v", "")))
    if ok and version then
      table.insert(found, { name = name, version = version })
    end
  end
  table.sort(found, function(a, b)
    return a.version > b.version
  end)
  if found[1] then
    vim.env.PATH = nvm_versions .. "/" .. found[1].name .. "/bin:" .. vim.env.PATH
  end
end

require("core-setup")

-- lazy plugin manager setup --
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out,                            "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
})
