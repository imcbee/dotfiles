# Optimized 'thefuck' (avoids spawning Python on startup)
fuck () {
    TF_PYTHONIOENCODING=$PYTHONIOENCODING
    export TF_PYTHONIOENCODING="utf-8"
    TF_CMD=$(thefuck THEFUCK_ARGUMENT_PLACEHOLDER $@) && eval "$TF_CMD" && unset TF_CMD
}

# this command tests your shell load time
timezsh() {
  shell=${1-$SHELL}
  for i in $(seq 1 10); do /usr/bin/time $shell -i -c exit; done
}

# Shows the colormap for p10k
colormap() {
  for i in {0..255}; do print -Pn "%K{$i}  %k%F{$i}${(l:3::0:)i}%f " ${${(M)$((i%6)):#3}:+$'\n'}; done
}

help() {
  "$@" --help 2>&1 | bathelp
}

batdiff() {
  git diff --name-only --relative --diff-filter=d | xargs bat --diff
}

updatep10k() {
  cd ~/.local/share/zinit/plugins/romkatv---powerlevel10k;
  git pull;
  cd ~;
}

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
	command rm -f -- "$tmp"
}

update_all() {
  # Silence background job tracking so parallel workers don't spam completion notices
  setopt LOCAL_OPTIONS NO_MONITOR NO_NOTIFY

  local CYAN='\033[1;36m'
  local RED='\033[1;31m'
  local GREEN='\033[1;32m'
  local RESET='\033[0m'
  local START_TIME=$SECONDS

  log()  { printf "${CYAN}==> %s${RESET}\n" "$1"; }
  warn() { printf "${RED}==> [Failed] %s${RESET}\n" "$1"; }

  # Clean up helper functions when finished or interrupted
  trap 'unfunction log warn 2>/dev/null' EXIT INT TERM

  # Authenticate upfront with Touch ID
  log "Authenticating for administrative tasks..."
  sudo -v || return 1

  log "Updating Zinit..."
  zinit self-update || warn "Zinit self-update"

  log "Updating Zinit plugins (parallel)..."
  zinit update --all --parallel || warn "Zinit plugins"

  log "Updating Homebrew formulae..."
  brew update || warn "Homebrew update"

  log "Upgrading Homebrew packages..."
  brew upgrade || warn "Homebrew packages"

  log "Upgrading Homebrew Casks..."
  brew cu --all --yes || warn "Homebrew Casks"

  log "Cleaning up Homebrew cache..."
  brew cleanup -s || warn "Homebrew cleanup"

  log "Pulling all git repositories..."
  eval "pull-all" || warn "Git pull-all"

  log "Returning to home directory..."
  cd ~ || return 1

  local ELAPSED=$(( SECONDS - START_TIME ))
  printf "${GREEN}==> All tasks finished in %dm %ds.${RESET}\n" $(( ELAPSED / 60 )) $(( ELAPSED % 60 ))

  # Send macOS notification banner
  osascript -e 'display notification "All system and repository updates are complete." with title "Maintenance Complete"' 2>/dev/null
}
