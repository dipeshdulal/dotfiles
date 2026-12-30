return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      -- nvim-treesitter (main branch) ships its queries under `runtime/queries`,
      -- but that directory is not on `runtimepath` automatically. Without it,
      -- only theme `after/queries` overrides resolve and most languages get no
      -- real highlight query (imports, keywords, strings all render plain).
      local init = vim.api.nvim_get_runtime_file("lua/nvim-treesitter/init.lua", false)[1]
      if init then
        local plugin_root = vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(init)))
        local runtime_queries = plugin_root .. "/runtime"
        if vim.fn.isdirectory(runtime_queries) == 1 then
          vim.opt.rtp:append(runtime_queries)
        end
      end

      -- Register the Blood grammar (mirror repo with pre-generated parser).
      local function register_blood()
        require("nvim-treesitter.parsers").blood = {
          install_info = { url = "https://github.com/anomalyco/tree-sitter-blood" },
        }
      end
      vim.api.nvim_create_autocmd("User", {
        pattern = "TSUpdate",
        callback = register_blood,
      })
      register_blood()

      require("nvim-treesitter").setup()

      -- install parsers (new `main`-branch API; replaces old `ensure_installed`)
      require("nvim-treesitter").install({
        "c", "lua", "javascript", "html",
        "go", "dart", "typescript", "python",
        "vimdoc", "vim", "blood",
      })

      -- highlighting + indent are no longer modules on `main`;
      -- start them per-buffer via FileType.
      vim.api.nvim_create_autocmd("FileType", {
        pattern = {
          "c", "lua", "javascript", "html",
          "go", "dart", "typescript", "python",
          "vimdoc", "vim", "blood",
        },
        callback = function()
          -- treesitter highlighting
          pcall(vim.treesitter.start)
          if vim.bo.filetype == "blood" then
            -- Blood has its own indentexpr (indent/blood.lua); only add folds here.
            vim.wo[0][0].foldmethod = "expr"
            vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
            vim.wo[0][0].foldlevel = 99
          else
            -- treesitter-based indent (experimental)
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
}
