-- pane-nav, Neovim side.
--
--   require("pane-nav").setup({
--     cmd = "pane-nav",   -- path to the pane-nav command
--     mappings = true,    -- map <C-h>/<C-j>/<C-k>/<C-l> in normal mode
--   })
--
-- Ctrl+h/j/k/l move between splits. At the edge of the Neovim layout, pane-nav moves the
-- surrounding herdr, tmux or Rex pane instead.
local M = {}

M.config = { cmd = "pane-nav", mappings = true }

local wincmds = { left = "h", down = "j", up = "k", right = "l" }

function M.navigate(dir)
  local prev = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. wincmds[dir])
  if vim.api.nvim_get_current_win() ~= prev then
    return
  end
  if vim.fn.executable(M.config.cmd) == 1 then
    vim.fn.system({ M.config.cmd, dir })
  end
end

function M.setup(opts)
  M.config = vim.tbl_extend("force", M.config, opts or {})
  if M.config.mappings then
    for dir, key in pairs(wincmds) do
      vim.keymap.set("n", "<C-" .. key .. ">", function()
        M.navigate(dir)
      end, { silent = true, desc = "Navigate " .. dir .. " (pane-nav)" })
    end
  end
end

return M
