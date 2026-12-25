return {
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    event = "InsertEnter",
    build = ":Copilot auth",
    config = function()
      -- setup downloads the server and signs in, so wait for a connection
      require("config.net").when_online(function()
        require("copilot").setup({
          suggestion = { enabled = false },
          panel = { enabled = false },
          -- cloak.nvim only hides values on screen, so keep Copilot away from secrets
          should_attach = function(bufnr, bufname)
            local name = vim.fs.basename(bufname)
            if name:match("^%.env") or name:match("%.env$") or name == "auth.json" then
              return false
            end
            return require("copilot.config.should_attach").default(bufnr, bufname)
          end,
        })
      end)
    end,
  },
  {
    "zbirenbaum/copilot-cmp",
    event = "InsertEnter",
    dependencies = { "zbirenbaum/copilot.lua" },
    config = function()
      require("copilot_cmp").setup()
    end,
  },
}
