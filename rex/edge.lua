-- pane-nav, Rex side (outer step).
--
-- Run by `pane-nav` through `rex do` when an inner layer (nvim, herdr, tmux) is already at
-- its own edge. It moves focus to the neighbouring Rex pane.
--
--   args: dir=left|right|up|down
--         programs=herdr,tmux,nvim,...  programs that may be running in the Rex pane
--         block=<REX_BLOCK>             the caller's Rex pane, when known
--
-- REX_BLOCK in a herdr or tmux server is the pane that started the server, which may not be
-- the pane the user is in now. So look for the session whose focused pane is running one of
-- `programs`, and prefer the one that matches REX_BLOCK.
local dir = rex.args.dir
local hint = rex.args.block or ""
local wanted = {}
for name in string.gmatch(rex.args.programs or "", "[^,]+") do wanted[name] = true end

local function foreground(session_id, block_id)
  local r = rex.call("block.method", {
    session_id = session_id, block_id = block_id, method = "process", args = {},
  })
  return r and r.foreground and string.lower(r.foreground.name or "") or ""
end

local function focused_block(session_id)
  -- A script's connection has to attach to a session before it can read or change it.
  local attached = rex.call("session.attach", { session_id = session_id })
  local view = attached and attached.view
  if not view then return nil end
  for _, w in ipairs(view.windows or {}) do
    if w.window_id == view.active_window_id then return w.focused_block_id end
  end
end

local target
local list = rex.call("session.list") or {}
for _, s in ipairs(list.sessions or {}) do
  local b = focused_block(s.session_id)
  if b and wanted[foreground(s.session_id, b)] then
    if not target or b == hint then target = { session_id = s.session_id, block_id = b } end
  end
end

if not target then return { moved = false } end
rex.call("session.focus_direction", { session_id = target.session_id, direction = dir })
return { moved = true, session_id = target.session_id }
