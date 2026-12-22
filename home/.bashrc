#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '
export TERMINAL=kitty

# My scripts (setwall, bright, statusbar...)
export PATH="$HOME/.local/bin:$PATH"

# Over SSH: use the VM screen, with the same access key as the running dwm
if [ -n "$SSH_CONNECTION" ]; then
  export DISPLAY=:0
  xa=$(tr '\0' '\n' < /proc/$(pgrep -x -u "$USER" dwm | head -n1)/environ 2>/dev/null | sed -n 's/^XAUTHORITY=//p')
  [ -n "$xa" ] || xa=$(ls -t /tmp/xauth_* 2>/dev/null | head -n1)
  [ -n "$xa" ] && export XAUTHORITY="$xa"
fi

# Over SSH: refresh the screen key before every prompt (a new one is made at each login)
if [ -n "$SSH_CONNECTION" ]; then
  _x11env() {
    local d xa
    d=$(pgrep -x dwm | head -n1)
    [ -n "$d" ] && xa=$(tr '\0' '\n' < "/proc/$d/environ" 2>/dev/null | sed -n 's/^XAUTHORITY=//p')
    [ -n "$xa" ] || xa=$(ls -t /tmp/xauth_* 2>/dev/null | head -n1)
    [ -n "$xa" ] && export XAUTHORITY="$xa"
  }
  PROMPT_COMMAND="_x11env${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
fi
