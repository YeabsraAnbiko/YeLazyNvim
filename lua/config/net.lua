-- Run network-dependent setup only when there is a connection, silently.
local M = {}

local queue = {}
local online, checking = false, false

local function check()
  if online or checking or #queue == 0 then
    return
  end
  checking = true
  -- async DNS lookup, so startup and typing never block
  vim.uv.getaddrinfo("github.com", nil, {}, vim.schedule_wrap(function(err)
    checking = false
    if err then
      return
    end
    online = true
    local jobs = queue
    queue = {}
    for _, job in ipairs(jobs) do
      job()
    end
  end))
end

---Call fn now if online, otherwise once a connection shows up.
function M.when_online(fn)
  if online then
    return fn()
  end
  table.insert(queue, fn)
  check()
end

-- try again when you start typing or come back to Neovim
vim.api.nvim_create_autocmd({ "InsertEnter", "FocusGained" }, {
  group = vim.api.nvim_create_augroup("user-net", { clear = true }),
  callback = check,
})

return M
