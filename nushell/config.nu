# Config

use std/util "path add"

use scripts.nu *

$env.config.show_banner = false
$env.EDITOR = "nvim"
$env.config.buffer_editor = "nvim"

# Prompt: username (green/red) path
$env.PROMPT_COMMAND = {||
    let username = $"(ansi yellow)(whoami)(ansi reset)"
    let dir = match (do -i { $env.PWD | path relative-to $nu.home-dir }) {
        null => $env.PWD
        '' => '~'
        $p => $"~(char path_sep)($p)"
    }
    let color = if (is-admin) { "red" } else { "green" }
    $"(ansi yellow)($username) (ansi $color)($dir)(ansi reset)"
}

# Neovim sync fix for SSH
$env.__NV_DISABLE_EXPLICIT_SYNC = 1

# Aliases
alias q = exit
alias fg = job unfreeze
alias zed = zeditor
alias oc = opencode
alias sps = sudo pacman -S
alias spss = sudo pacman -Ss
alias spsyu = sudo pacman -Syu
alias spsyyu = sudo pacman -Syyu
alias spqs = sudo pacman -Qs
alias spsy = sudo pacman -Sy
alias spr = sudo pacman -R
alias sprsc = sudo pacman -Rsc
alias ns = sudo nixos-rebuild switch
alias zl = zellij
alias dots = /usr/bin/git --git-dir=$"($env.HOME)/.dotfiles/" --work-tree=$"($env.HOME)"

# File manager
def --env y [...args] {
    let tmp = (mktemp -t "yazi-cwd.XXXXXX")
    ^yazi ...$args --cwd-file $tmp
    let cwd = (open $tmp)
    if $cwd != "" and $cwd != $env.PWD { cd $cwd }
    rm -fp $tmp
}

# Check if program exists
def check-install [program: string] {
    if (which $program | is-empty) {
        print -e $"(ansi red)<!> (ansi green)($program)(ansi yellow) not installed(ansi reset)"
        return false
    }
    true
}

# Tool initialization
if (check-install opam) {
    path add $"($env.HOME)/.opam/default/bin"
    opam env --shell=powershell | parse "$env:{key} = '{val}'" | transpose -rd | load-env
}

if (check-install ghcup) { path add $"($env.HOME)/.ghcup/bin" }
if (check-install elan) { path add $"($env.HOME)/.elan/bin" }
if (check-install nix-env) { path add $"($env.HOME)/.nix-profile/bin" }
if (check-install pnpm) { path add $"($env.HOME)/.local/share/pnpm" }
if (true) {path add /mnt/c/Users/leadt/scoop/apps/vscode/current/bin/}
if (check-install tv) {
  mkdir ($nu.data-dir | path join "vendor/autoload")
  tv init nu | save -f ($nu.data-dir | path join "vendor/autoload/tv.nu")
}

source ./.zoxide.nu

path add ~/.local/bin
path add ~/.cargo/bin/

# Utils
def cs [x: string] { curl $"cheat.sh/($x)" }
