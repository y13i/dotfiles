if [[ -d /home/linuxbrew/.linuxbrew && -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"; fi

# https://zenn.dev/kaityo256/articles/open_command_on_wsl
# Define it only on WSL so that a native `open` on plain Linux is not shadowed.
if (( $+commands[explorer.exe] )); then
  function open() {
    if [ $# != 1 ]; then
      explorer.exe .
    else
      if [ -e "$1" ]; then
        # `start` takes its first quoted argument as the window title, so pass
        # an empty one to keep a quoted path from being swallowed.
        cmd.exe /c start "" "$(wslpath -w "$1")" 2> /dev/null
      else
        echo "open: $1 : No such file or directory"
      fi
    fi
  }
fi
