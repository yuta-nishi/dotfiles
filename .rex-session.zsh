_rex_session_label=""
_rex_icon_branch=$'\ue725'

_rex_session_update() {
  local repo branch label

  git rev-parse --show-toplevel >/dev/null 2>&1 || return
  repo=${$(git rev-parse --path-format=absolute --git-common-dir):h:t}
  branch=$(git branch --show-current)

  label="$repo${branch:+ ${_rex_icon_branch}${branch}}"
  [[ $label == "$_rex_session_label" ]] && return
  if rex session rename "$label" &>/dev/null; then
    _rex_session_label=$label
  fi
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _rex_session_update

_rex_session_update
