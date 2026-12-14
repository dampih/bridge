#!/bin/sh
# Bridge Desktop launcher for macOS. Double-click in Finder, or run ./bridge-desktop.command
set -u

cd "$(dirname "$0")" || exit 1

pause_and_exit() {
    printf '\n%s\n' "$1" >&2
    printf 'Press Enter to close...'
    read -r _ || true
    exit 1
}

# Finder launches scripts with a minimal PATH, so include common Node.js locations.
for dir in /opt/homebrew/bin /usr/local/bin "$HOME/bin"; do
    case ":$PATH:" in
        *":$dir:"*) ;;
        *) PATH="$dir:$PATH" ;;
    esac
done
if ! command -v npm >/dev/null 2>&1; then
    # nvm keeps versions under ~/.nvm; prefer its default alias, then the newest install.
    nvm_bin=''
    if [ -r "$HOME/.nvm/alias/default" ]; then
        alias_version=$(cat "$HOME/.nvm/alias/default")
        [ -d "$HOME/.nvm/versions/node/$alias_version/bin" ] && nvm_bin="$HOME/.nvm/versions/node/$alias_version/bin"
        [ -z "$nvm_bin" ] && nvm_bin=$(ls -d "$HOME"/.nvm/versions/node/"$alias_version"*/bin 2>/dev/null | tail -n 1)
    fi
    if [ -z "$nvm_bin" ] && [ -d "$HOME/.nvm/versions/node" ]; then
        nvm_bin=$(ls -dt "$HOME"/.nvm/versions/node/*/bin 2>/dev/null | head -n 1)
    fi
    [ -n "$nvm_bin" ] && PATH="$nvm_bin:$PATH"
fi
export PATH

if ! command -v npm >/dev/null 2>&1; then
    pause_and_exit 'Node.js and npm are required. Install Node.js 22.12 or later, then try again.'
fi

node_major=$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)
node_minor=$(node -p 'process.versions.node.split(".")[1]' 2>/dev/null || echo 0)
if [ "$node_major" -lt 22 ] || { [ "$node_major" -eq 22 ] && [ "$node_minor" -lt 12 ]; }; then
    pause_and_exit "Node.js 22.12 or later is required. Found $(node -v 2>/dev/null || echo 'none')."
fi

if [ ! -x "desktop/node_modules/.bin/electron" ]; then
    pause_and_exit 'Desktop dependencies are missing. Run this in the Bridge folder first:
  npm --prefix desktop ci'
fi

npm --prefix desktop start || pause_and_exit 'Bridge Desktop exited with an error. See the messages above.'
