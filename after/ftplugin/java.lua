require("jdtls.jdtls_setup").setup()
vim.keymap.set("n", "<localleader>so", "<cmd>!java %<CR>", { buffer = true })

local builtin = require("telescope.builtin")
local themes = require("telescope.themes")
local opts = { buffer = true, silent = true, desc = "Java: Search JAR Dependencies" }

vim.keymap.set("n", "<localleader>jc", function()
  local visual_opts = themes.get_dropdown({
    path_display = { "filename_first" },
    query = vim.fn.expand("<cword>"),
    layout_config = { width = 0.6, height = 0.4 },
    previewer = false,
    prompt_title = "☕ Java Dependencies",
  })

  builtin.lsp_dynamic_workspace_symbols(visual_opts)
end, opts)
