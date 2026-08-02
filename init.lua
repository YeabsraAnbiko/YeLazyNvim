require("config.lazy")
require("config.remap")
require("config.set")
require("config.netrw")

vim.ui.open = function(path)
  if vim.fn.has("wsl") == 1 then
    -- Convert WSL paths to Windows paths
    if path:match("^/") then
      path = vim.fn.systemlist({ "wslpath", "-w", path })[1]
    end

    vim.fn.jobstart({ "cmd.exe", "/c", "start", "", path }, { detach = true })
  else
    -- Fallback for non-WSL environments
    vim.fn.jobstart({ "xdg-open", path }, { detach = true })
  end
end

if vim.fn.has("wsl") == 1 then
  vim.g.clipboard = {
    name = "WslClipboard",
    copy = {
      ["+"] = "clip.exe",
      ["*"] = "clip.exe",
    },
    paste = {
      ["+"] = { "powershell.exe", "-NoProfile", "-Command", "Get-Clipboard" },
      ["*"] = { "powershell.exe", "-NoProfile", "-Command", "Get-Clipboard" },
    },
    cache_enabled = 0,
  }
end
