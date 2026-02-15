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

ydb_debug() {
  [[ -n "${_YDB_THEAM_DEBUG:-}" ]] || return 0
  print -r -- "[ydb-theme-debug] $*"
}

# ---------------- configuration ----------------

# Change this if your work directory differs
GEN_WORK_ROOT="$HOME/projects/work"

# ---------------- prompt builder ----------------
_gen_work_prompt() {
  local reset="%f"
  local prompt_color="%F{white}"
  local prompt_prefix="%(?:%F{green}➜ :%F{red}➜ )${prompt_color}"
  local prompt_body='%c'
  local prompt_suffix='%f $(git_prompt_info)'

  if _is_git_repo; then
    local root="$(_git_root)"

    if [[ "$root" == $GEN_WORK_ROOT/* ]]; then
      local branch="$(_git_branch)"
      local ticket="$(_extract_ticket "$branch")"
      local path="$(_path_from_repo_root)"
      local color_override_file="$root/.vscode/ydb_color"
      local color_seed="$ticket"
      if [[ -z "$color_seed" ]]; then
        color_seed="$PWD"
        ydb_debug "No ticket found, using $PWD as color seed"
      fi

      local color_name=""
      if [[ -r "$color_override_file" ]]; then
        IFS= read -r color_name < "$color_override_file"
        if [[ -n "$color_name" ]]; then
          ydb_debug "Using repo color override from $color_override_file: $color_name"
          prompt_color="%F{${color_name}}"
        fi
      fi

      if [[ -z "$color_name" ]] && command -v "$WTC_EXEC" &>/dev/null; then
        color_name="$("$WTC_EXEC" "$color_seed" ansi)"
        ydb_debug "Using $color_seed, got color: $color_name"

        prompt_color="%F{${color_name}}"
      elif [[ -z "$color_name" ]]; then
        ydb_debug "No $WTC_EXEC found, using default color"
      fi

      local ticket_part=""
      [[ -n "$ticket" ]] && ticket_part=" %F{yellow}(${ticket})"

      prompt_prefix="${prompt_color}➜ "
      prompt_body="${path}${ticket_part}"
      prompt_suffix="${reset} "
    fi
  fi

  PROMPT="${prompt_prefix}${prompt_body}${prompt_suffix}"
  ydb_debug "prompt_color=${(qqq)prompt_color} prompt_prefix=${(qqq)prompt_prefix} prompt_body=${(qqq)prompt_body} prompt_suffix=${(qqq)prompt_suffix} prompt=${(qqq)PROMPT}"
}


# ---------------- install hook ----------------

autoload -Uz add-zsh-hook
add-zsh-hook precmd _gen_work_prompt

# ---------------- git prompt config ----------------

ZSH_THEME_GIT_PROMPT_PREFIX="%{$fg[yellow]%}("
ZSH_THEME_GIT_PROMPT_SUFFIX=")%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_DIRTY="%{$fg[red]%}✗"
ZSH_THEME_GIT_PROMPT_CLEAN="%{$fg[green]%}✔"

