# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]; then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

# User specific aliases and functions
if [ -d ~/.bashrc.d ]; then
    for rc in ~/.bashrc.d/*; do
        if [ -f "$rc" ]; then
            . "$rc"
        fi
    done
fi
unset rc

#
# Custom
#

_bg_restore() {
    if [ -n "$SSH_CONNECTION" ]; then
        printf '\e]11;#002451\a'   # ainda em SSH: volta ao azul
    elif [ -n "$KONSOLE_VERSION" ]; then
        # O Konsole não suporta OSC 111: pinta com o fundo do tema
        # TomorrowNightBright. Ajuste se trocar de esquema.
        printf '\e]11;#000000\a'
    else
        printf '\e]111\a'          # local: volta ao fundo do tema
    fi
}

# Embrulha o comando NAME (função ou programa) trocando o fundo para COLOR
# enquanto ele roda. Se NAME já for uma função (como o ssh da integração de
# shell do Ghostty), ela é preservada e chamada por dentro.
__colorize() {
    local name=$1 color=$2
    if declare -F "$name" >/dev/null; then
        eval "__inner_$name () $(declare -f "$name" | tail -n +2)"
    else
        eval "__inner_$name () { command $name \"\$@\"; }"
    fi
    eval "$name () {
        printf '\e]11;$color\a'
        __inner_$name \"\$@\"
        local rc=\$?
        _bg_restore
        return \$rc
    }"
}

__prompt() {
  local c=$?
  # Feito no primeiro prompt porque a integração de shell do Ghostty define
  # o próprio ssh (e sudo, se ativado) depois do .bashrc.
  if [[ -z $__colorized ]]; then
    __colorized=1
    __colorize ssh '#002451'
    __colorize sudo '#510000'
    __colorize doas '#510000'
  fi
  PS1='\n'
  ((c)) && PS1+="\[\e[91m\][$c]\[\e[0m\] "
  PS1+='\[\e[92m\]\u\[\e[97m\]@\[\e[95m\]\h\[\e[97m\]:\[\e[94m\]\w/\[\e[97m\]>\[\e[0m\] '
}
PROMPT_COMMAND=__prompt

# Makes Emacs' vterm work.
if [[ "$INSIDE_EMACS" = 'vterm' ]] \
       && [[ -n ${EMACS_VTERM_PATH} ]] \
       && [[ -f ${EMACS_VTERM_PATH}/etc/emacs-vterm-bash.sh ]]; then
    source ${EMACS_VTERM_PATH}/etc/emacs-vterm-bash.sh
fi

alias make='make -j$(nproc)'
