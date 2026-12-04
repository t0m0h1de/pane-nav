-- pane-nav, Rex side (key bindings). Add this to ~/.config/rex/init.lua.
--
-- ctrl+h/j/k/l move between Rex panes. When the focused terminal runs a program that uses
-- these keys itself (Vim/Neovim, herdr, tmux, fzf, ssh), the key goes to that program
-- instead, and the program calls `pane-nav` once it reaches its own edge.
do
  local passthrough = {
    "^g?view$", "^g?l?n?vim?x?$", "^g?l?n?vim?x?diff$",
    "^tmux", "^herdr", "^fzf$", "^ssh$", "^mosh", "^et$",
  }
  local function passes(ctx)
    local r = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
    local name = string.lower(r and r.foreground and r.foreground.name or "")
    for _, pat in ipairs(passthrough) do
      if string.find(name, pat) then return true end
    end
    return false
  end
  for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    rex.bind("ctrl+" .. key, function(ctx, ev)
      if passes(ctx) then return false end
      rex.session.focus_direction{ session_id = ctx.session_id, direction = dir }
      return true
    end)
  end
end
