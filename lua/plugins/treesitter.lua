return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",

    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({
        install_dir = vim.fn.stdpath("data") .. "/site",
      })
      local parsers = {
        "lua",
        "python",
        "javascript",
        "typescript",
        "tsx",
        "java",
        "json",
        "yaml",
        "toml",
        "html",
        "css",
        "markdown",
        "markdown_inline",
        "bash",
        "vim",
        "rust",
        "go",
        "c",
        "cpp",
      }

      -- The main branch needs the tree-sitter CLI to build parsers
      if vim.fn.executable("tree-sitter") == 1 then
        require("config.net").when_online(function()
          ts.install(parsers)
        end)
      else
        vim.notify("Install the tree-sitter CLI to build parsers", vim.log.levels.WARN)
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user-treesitter", { clear = true }),
        callback = function(args)
          -- filetype and parser names differ (sh -> bash, typescriptreact -> tsx)
          local lang = vim.treesitter.language.get_lang(args.match)
          if not vim.tbl_contains(parsers, lang) then
            return
          end
          if not pcall(vim.treesitter.start, args.buf, lang) then
            return
          end
          if vim.treesitter.query.get(lang, "indents") then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
}
