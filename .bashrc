# =============================================================================
# .bashrc — Shell Configuration
# =============================================================================
export SHELL=/usr/bin/bash

# =============================================================================
# Environment
# =============================================================================
export EDITOR=vim
export VISUAL=vim
export PAGER=less
export LESS='-R -F -X'
export TERM=xterm-256color

# Colored man pages
export LESS_TERMCAP_mb=$'\e[1;31m'
export LESS_TERMCAP_md=$'\e[1;36m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[1;44;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;32m'

# =============================================================================
# History
# =============================================================================
export HISTSIZE=50000
export HISTFILESIZE=100000
export HISTCONTROL=ignoreboth:erasedups
export HISTIGNORE="ls:cd:cd ..:pwd:exit:clear:history"
export HISTTIMEFORMAT="%F %T  "
shopt -s histappend
shopt -s cmdhist

# =============================================================================
# Shell Options
# =============================================================================
shopt -s checkwinsize
shopt -s globstar 2>/dev/null
shopt -s nocaseglob
shopt -s cdspell
shopt -s autocd 2>/dev/null

# =============================================================================
# Dotfiles Management (Atlassian bare-repo method)
# =============================================================================
alias config='git --git-dir=$HOME/.cfg/ --work-tree=$HOME'

# =============================================================================
# Prompt (with git branch + status)
# =============================================================================
__git_prompt() {
    local branch
    branch=$(git symbolic-ref --short HEAD 2>/dev/null || git describe --tags --exact-match 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
    [ -z "$branch" ] && return

    local status=""
    local git_status
    git_status=$(git status --porcelain 2>/dev/null)
    [ -n "$git_status" ] && status="*"

    echo " ($branch$status)"
}

if [ -n "$MSYSTEM" ]; then
    # Git Bash on Windows
    PS1='\[\e[1;32m\]\u@\h\[\e[0m\] \[\e[1;34m\]\w\[\e[0m\]\[\e[1;33m\]$(__git_prompt)\[\e[0m\]\n\$ '
else
    PS1='\[\e[1;32m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]\[\e[1;33m\]$(__git_prompt)\[\e[0m\]\n\$ '
fi

# =============================================================================
# Log Searching & Highlighting
# =============================================================================

# Highlighted grep with line numbers
hgrep() {
    grep --color=always -rn "${1}" ${2:-.}
}

# Search log files with highlighted matches
loggrep() {
    local pattern="$1"
    local target="${2:-.}"
    [ -z "$pattern" ] && { echo "Usage: loggrep <pattern> [file|dir]"; return 1; }
    grep --color=always -rn --include="*.log" --include="*.txt" --include="*.out" "$pattern" "$target"
}

# Tail a file with optional grep highlight
logtail() {
    local file="$1"
    local lines="${2:-50}"
    local pattern="$3"
    [ -z "$file" ] && { echo "Usage: logtail <file> [lines] [pattern]"; return 1; }
    if [ -n "$pattern" ]; then
        tail -n "$lines" "$file" | grep --color=always -E "$pattern|$"
    else
        tail -n "$lines" "$file"
    fi
}

# Live log monitoring with pattern highlight
logwatch() {
    local file="$1"
    local pattern="$2"
    [ -z "$file" ] || [ -z "$pattern" ] && { echo "Usage: logwatch <file> <pattern>"; return 1; }
    tail -f "$file" | grep --color=always -E "$pattern|$"
}

# Show log lines between two timestamps (ISO-ish format)
logrange() {
    local file="$1"
    local start="$2"
    local end="$3"
    [ -z "$file" ] || [ -z "$start" ] || [ -z "$end" ] && { echo "Usage: logrange <file> <start> <end>"; return 1; }
    awk -v s="$start" -v e="$end" 's <= $0 && $0 <= e' "$file"
}

# Count occurrences of pattern in log files
logcount() {
    local pattern="$1"
    local target="${2:-.}"
    [ -z "$pattern" ] && { echo "Usage: logcount <pattern> [file|dir]"; return 1; }
    grep -rc --include="*.log" --include="*.txt" "$pattern" "$target" | grep -v ':0$' | sort -t: -k2 -rn
}

# =============================================================================
# Git Aliases
# =============================================================================
alias gs='git status -sb'
alias gl='git log --oneline --graph --decorate --all -20'
alias gll='git log --oneline --graph --decorate --all'
alias gd='git diff --color'
alias gds='git diff --staged --color'
alias ga='git add'
alias gap='git add -p'
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit --amend'
alias gcan='git commit --amend --no-edit'
alias gp='git push'
alias gpf='git push --force-with-lease'
alias gpl='git pull --rebase'
alias gco='git checkout'
alias gsw='git switch'
alias gsc='git switch -c'
alias gbr='git branch -vv'
alias gbd='git branch -d'
alias gst='git stash'
alias gstp='git stash pop'
alias gstl='git stash list'
alias gsta='git stash apply'
alias gcp='git cherry-pick'
alias grb='git rebase'
alias grbi='git rebase -i'
alias gm='git merge'
alias gf='git fetch --all --prune'
alias gbl='git blame -b -w'
alias gbs='git bisect'

# =============================================================================
# Git Workflow Functions
# =============================================================================

# Quick WIP commit
gwip() {
    git add -A && git commit -m "WIP: $(date '+%Y-%m-%d %H:%M')" --no-verify
}

# Undo WIP commit (keeps changes staged)
gunwip() {
    local last_msg
    last_msg=$(git log -1 --format="%s" 2>/dev/null)
    if [[ "$last_msg" == WIP:* ]]; then
        git reset --soft HEAD~1
        echo "Unwipped: $last_msg"
    else
        echo "Last commit is not a WIP commit: $last_msg"
        return 1
    fi
}

# Delete local branches that have been merged into current branch
git-prune-branches() {
    local current
    current=$(git symbolic-ref --short HEAD)
    echo "Pruning branches merged into '$current'..."
    git branch --merged | grep -v "^\*\|main\|master\|develop" | while read -r branch; do
        echo "  Deleting: $branch"
        git branch -d "$branch"
    done
}

# Show recent branches sorted by last commit date
git-recent() {
    git for-each-ref --sort=-committerdate refs/heads/ --format='%(committerdate:short) %(refname:short)' | head -20
}

# Interactive fixup commit
git-fixup() {
    local commit
    commit=$(git log --oneline -20 | fzf --height=40% --reverse | awk '{print $1}')
    [ -n "$commit" ] && git commit --fixup="$commit" && git rebase -i --autosquash "$commit~1"
}

git-clean-tags() {
  local pattern="${1:-v1.0.0-dev*}"
  local remote="${2:-origin}"

  echo "Pattern: $pattern"
  echo "Remote:  $remote"
  echo

  echo "Local tags matching:"
  git tag -l "$pattern"
  echo

  echo "Remote tags matching:"
  git ls-remote --tags --refs "$remote" "$pattern" \
    | awk '{print $2}' \
    | sed 's#refs/tags/##'
  echo

  read -r -p "Delete ALL matching local and remote tags? [y/N] " confirm
  case "$confirm" in
    [yY][eE][sS]|[yY]) ;;
    *) echo "Aborted."; return 1 ;;
  esac

  echo
  echo "Deleting local tags..."
  git tag -l "$pattern" | xargs -r git tag -d

  echo
  echo "Deleting remote tags..."
  git ls-remote --tags --refs "$remote" "$pattern" \
    | awk '{print $2}' \
    | sed 's#refs/tags/##' \
    | xargs -r git push "$remote" --delete

  echo
  echo "Done."
}

git-unclobber-tag() {
   git fetch --tags --force
}

# =============================================================================
# General Utilities
# =============================================================================

# mkdir and cd into it
mkcd() {
    mkdir -p "$1" && cd "$1"
}

# Find file by name
ff() {
    find . -type f -iname "*${1}*" 2>/dev/null
}

# Find directory by name
fd() {
    find . -type d -iname "*${1}*" 2>/dev/null
}

# Universal archive extractor
extract() {
    [ ! -f "$1" ] && { echo "'$1' is not a valid file"; return 1; }
    case "$1" in
        *.tar.bz2)  tar xjf "$1"    ;;
        *.tar.gz)   tar xzf "$1"    ;;
        *.tar.xz)   tar xJf "$1"    ;;
        *.bz2)      bunzip2 "$1"    ;;
        *.rar)      unrar x "$1"    ;;
        *.gz)       gunzip "$1"     ;;
        *.tar)      tar xf "$1"     ;;
        *.tbz2)     tar xjf "$1"    ;;
        *.tgz)      tar xzf "$1"    ;;
        *.zip)      unzip "$1"      ;;
        *.Z)        uncompress "$1" ;;
        *.7z)       7z x "$1"       ;;
        *)          echo "'$1' cannot be extracted" ;;
    esac
}

# Quick HTTP server (Python)
serve() {
    local port="${1:-8000}"
    echo "Serving on http://localhost:$port"
    python3 -m http.server "$port" 2>/dev/null || python -m http.server "$port"
}

# Directory size summary
dsize() {
    du -sh "${1:-.}"/* 2>/dev/null | sort -rh | head -20
}

# =============================================================================
# Common Aliases
# =============================================================================
alias ll='ls -alF --color=auto'
alias la='ls -A --color=auto'
alias l='ls -CF --color=auto'
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias cls='clear'
alias path='echo -e ${PATH//:/\\n}'
alias reload='source ~/.bashrc && echo "bashrc reloaded"'

# =============================================================================
# Load local overrides (not tracked in dotfiles)
# =============================================================================
[ -f ~/.bashrc.local ] && source ~/.bashrc.local
