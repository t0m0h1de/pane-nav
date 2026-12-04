#!/usr/bin/env bash
# pane-nav, herdr side. Run by the herdr plugin actions as: navigate.sh <left|down|up|right>
#
# If the focused herdr pane runs Vim/Neovim (or another program that uses Ctrl+h/j/k/l, see
# PANE_NAV_HERDR_PASSTHROUGH_RE), send it the key so it can move inside itself first.
# Otherwise hand over to pane-nav, which moves herdr's focus, or an outer layer's at the edge.
#
# Based on navigate.sh from vim-herdr-navigation by Paul B. Kim (MIT, see LICENSE).
set -euo pipefail

dir="${1:?usage: navigate.sh <left|down|up|right>}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# The Nix package fills these in. From a checkout, use the repo's pane-nav and jq from PATH.
pane_nav="@PANE_NAV@"
case "$pane_nav" in @*) pane_nav="$here/../bin/pane-nav" ;; esac
jq_path="@JQ_PATH@"
case "$jq_path" in @*) ;; *) PATH="$jq_path:$PATH" ;; esac

herdr="${HERDR_BIN_PATH:-herdr}"
# After an update replaces the binary under a running server, HERDR_BIN_PATH points at a
# deleted file. Fall back to PATH.
[ -x "$herdr" ] || herdr="$(command -v herdr || true)"
if [ -z "$herdr" ]; then
  echo "navigate.sh: no usable herdr binary" >&2
  exit 127
fi
pane="${HERDR_PANE_ID:-}"

case "$dir" in
  left) key="ctrl+h" ;;
  down) key="ctrl+j" ;;
  up) key="ctrl+k" ;;
  right) key="ctrl+l" ;;
  *) echo "navigate.sh: unknown direction: $dir" >&2; exit 2 ;;
esac

# Process names that mean "Vim is in control of this pane" (the vim-tmux-navigator matcher).
vim_re='^g?(view|l?n?vim?x?)(diff)?$'
# Other programs that use Ctrl+h/j/k/l themselves: an ERE matched against the lower-cased name.
passthrough_re="${PANE_NAV_HERDR_PASSTHROUGH_RE:-fzf}"

forward=0
if [ -n "$pane" ] && command -v jq >/dev/null 2>&1; then
  if "$herdr" pane process-info --pane "$pane" 2>/dev/null \
    | jq -e --arg vim "$vim_re" --arg pass "$passthrough_re" \
      '.result.process_info.foreground_processes[]?.name
       | ascii_downcase
       | select(test($vim) or ($pass != "" and (try test($pass) catch false)))' >/dev/null 2>&1; then
    forward=1
  fi
fi

if [ "$forward" -eq 1 ]; then
  exec "$herdr" pane send-keys "$pane" "$key"
elif [ -n "$pane" ]; then
  exec "$pane_nav" "$dir"
else
  # Run outside a pane (no HERDR_PANE_ID): move herdr's focus from the current pane.
  exec "$herdr" pane focus --direction "$dir" --current
fi
