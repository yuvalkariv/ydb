# ============================================================
# gen-work-context.zsh-theme
# Dynamic worktree-aware Zsh prompt
# ============================================================

WTC_EXEC="/Users/yuvalkariv/.local/bin/worktree-color"
# ---------------- helpers ----------------

_is_git_repo() {
  git rev-parse --is-inside-work-tree &>/dev/null
}

_git_root() {
  git rev-parse --show-toplevel 2>/dev/null
}

_git_branch() {
  git symbolic-ref --short HEAD 2>/dev/null
}

_extract_ticket() {
  local branch="$1"
  if [[ $branch =~ ([A-Za-z]+-[0-9]+(.[0-9]+)?) ]]; then
  #if [[ $branch =~ ([A-Za-z]+-[0-9]+) ]]; then
    echo "${match[1]}"
  fi
}

_path_from_repo_root() {
  local root="$(_git_root)"
  if [[ -n "$root" ]]; then
    echo "${PWD#$root/}"
  else
    echo "%~"
  fi
}

# ---------------- configuration ----------------

# Change this if your work directory differs
GEN_WORK_ROOT="$HOME/projects/work"

# ---------------- prompt builder ----------------
_gen_work_prompt() {
  local reset="%f"
  local prompt_color="%F{cyan}"

  if _is_git_repo; then
    local root="$(_git_root)"

    if [[ "$root" == $GEN_WORK_ROOT/* ]]; then
      local branch="$(_git_branch)"
      local ticket="$(_extract_ticket "$branch")"
      local path="$(_path_from_repo_root)"

      if [[ -n "$ticket" ]] && command -v $WTC_EXEC &>/dev/null; then
        local color_name
        color_name="$($WTC_EXEC "$ticket" ansi)"

        prompt_color="%F{${color_name}}"
      fi

      local ticket_part=""
      [[ -n "$ticket" ]] && ticket_part=" %F{yellow}(${ticket})"

      PROMPT="${prompt_color}➜ ${path}${ticket_part}${reset} "
      return
    fi
  fi

  # Fallback
  PROMPT='%(?:%F{green}➜ :%F{red}➜ )%F{cyan}%c%f $(git_prompt_info)'
}


# ---------------- install hook ----------------

autoload -Uz add-zsh-hook
add-zsh-hook precmd _gen_work_prompt

# ---------------- git prompt config ----------------

ZSH_THEME_GIT_PROMPT_PREFIX="%{$fg[yellow]%}("
ZSH_THEME_GIT_PROMPT_SUFFIX=")%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_DIRTY="%{$fg[red]%}✗"
ZSH_THEME_GIT_PROMPT_CLEAN="%{$fg[green]%}✔"

