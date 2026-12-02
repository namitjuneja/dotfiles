export PATH="$HOME/.local/bin:$PATH"
set fish_greeting ""

# jupyter lab
alias jl="jupyter-lab"

# ls: long, oldest first (newest at bottom), hidden files, git status; no permissions/owner columns
alias ll="eza -la --sort=modified --git --icons --no-permissions --no-user"

# history grep: list all matching past commands (Ctrl+R = interactive, one at a time)
alias hg="history search"

# --- git ---

# status, then commit all tracked changes: gc "msg"
function gc
    git status
    git commit -am "$argv[1]"
end

# clear screen, then git diff
function gd
    clear
    git diff $argv
end

# pretty one-line log
alias gl="git log --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit"

alias gs="git status"

# last commit with changed files
alias glast="git log -1 HEAD --stat"

# pull upstream master with rebase
alias gpumr="git pull upstream master --rebase"

# push current branch to origin
function gpo
    git push origin (git symbolic-ref --short HEAD)
end

# amend last commit, keep message
alias gcane="git commit --amend --no-edit"

# recent branches by commit date
alias grecent="git for-each-ref --sort=-committerdate refs/heads/ --format='%(committerdate:short) %(authorname) %(refname:short)'"

# --- misc ---

# Cisco AnyConnect UI (URL: vpn.buffalo.edu/UBVPN)
alias vpn="/opt/cisco/anyconnect/bin/vpnui"

# ssh to CCR server
alias ccr="ssh namitjun@vortex.ccr.buffalo.edu"

# --- project launchers: cd into the project, then start the tool ---
function cc;  cd ~/.config; and claude $argv; end                    # dotfiles + Claude
function nc;  cd ~/codes/namitjuneja.github.io; and claude $argv; end  # site + Claude
function nn;  cd ~/codes/namitjuneja.github.io; and npm run dev; end    # site dev server

# fuzzy cd: pick a folder below the current one (Esc cancels)
function fcd
    set -l dir (fd -t d | fzf --height 40% --reverse)
    test -n "$dir"; and cd $dir
end

# go up
alias ..="cd .."
alias ...="cd ../.."

# make a folder (and parents), then cd into it
function mkcd
    mkdir -p $argv[1]; and cd $argv[1]
end

# fzf key bindings: Ctrl+R history, Ctrl+T file path, Alt+C cd
if status is-interactive
    fzf --fish | source
end

# extract any archive by extension: x file.tar.gz [more files...]
function x
    if test (count $argv) -eq 0
        echo "Usage: x archive [archive...]"
        return 1
    end
    for f in $argv
        if not test -f $f
            echo "x: '$f' is not a file"
            continue
        end
        switch (string lower -- $f)
            case '*.tar.gz' '*.tgz'
                tar xzf $f
            case '*.tar.bz2' '*.tbz2'
                tar xjf $f
            case '*.tar.xz' '*.txz'
                tar xJf $f
            case '*.tar.zst' '*.tzst'
                tar --zstd -xf $f
            case '*.tar'
                tar xf $f
            case '*.zip' '*.jar'
                unzip $f
            case '*.rar'
                unrar x $f
            case '*.7z'
                bsdtar xf $f
            case '*.gz'
                gunzip -k $f
            case '*.bz2'
                bunzip2 -k $f
            case '*.xz'
                unxz -k $f
            case '*.zst'
                unzstd -k $f
            case '*'
                echo "x: don't know how to extract '$f'"
        end
    end
end

# fuzzy open: pick any file below the current folder, open it with its default app (Esc cancels)
function fo
    set -l f (fd -t f | fzf --height 40% --reverse)
    test -n "$f"; and setsid -f xdg-open $f >/dev/null 2>&1
end
