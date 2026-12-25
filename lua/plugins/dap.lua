return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text",
      "mason-org/mason.nvim",
      "jay-babu/mason-nvim-dap.nvim",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      require("mason-nvim-dap").setup({
        handlers = {}, -- auto-setup all default adapters
      })

      require("config.net").when_online(function()
        require("mason-nvim-dap.settings").current.ensure_installed = { "javadbg", "javatest" }
        require("mason-nvim-dap.ensure_installed")()
      end)

      dap.configurations.java = {
        {
          type = "java",
          request = "attach",
          name = "Attach to Spring Boot",
          hostName = "127.0.0.1",
          port = 5005,
        },
      }

      dapui.setup()

      -- Setup virtual text
      require("nvim-dap-virtual-text").setup({
        commented = true,
      })

      dap.listeners.after.event_initialized["dapui"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui"] = function()
        dapui.close()
      end
    end,
    keys = {
      { "<leader>db", "<cmd>DapToggleBreakpoint<cr>", desc = "Toggle Breakpoint" },
      { "<leader>dc", "<cmd>DapContinue<cr>", desc = "Continue" },
      { "<leader>di", "<cmd>DapStepInto<cr>", desc = "Step Into" },
      { "<leader>do", "<cmd>DapStepOver<cr>", desc = "Step Over" },
      { "<leader>du", "<cmd>DapStepOut<cr>", desc = "Step Out" },
      { "<leader>dr", "<cmd>DapToggleRepl<cr>", desc = "Toggle REPL" },
      { "<leader>dt", "<cmd>DapTerminate<cr>", desc = "Terminate Debugger" },
    },
  },
}
