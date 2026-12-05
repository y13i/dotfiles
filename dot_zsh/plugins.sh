# Pin Oh My Zsh and every plugin to a commit hash instead of following the
# default branch. Renovate (customManagers in renovate.json) opens a PR when
# upstream HEAD moves; review the diff there before merging.
#
# Oh My Zsh comes first: the plugins are installed inside it ($ZSH/custom).
# Its own updater is disabled in .zshrc, so that it stays at the pin.
pins=(
  "https://github.com/ohmyzsh/ohmyzsh" 2dee1cb94f5221de0bc13f4f3fa3680d58207f9e
  "https://github.com/zsh-users/zsh-autosuggestions" 85919cd1ffa7d2d5412f6d3fe437ebdbeeec4fc5
  "https://github.com/zsh-users/zsh-syntax-highlighting" 1d85c692615a25fe2293bdd44b34c217d5d2bf04
  "https://github.com/MenkeTechnologies/zsh-expand" 2375f1d6418c82edeed4b85283ef25af687df6fd
)

ZSH_CUSTOM=${ZSH_CUSTOM:-$ZSH/custom}
netfail="${XDG_CACHE_HOME:-$HOME/.cache}/zsh-plugin-net-fail"

# $failed: git failed within the last hour, so leave the network alone.
failed=($netfail(Nmh-1))

for repo pin in $pins; do
  (( $#failed )) && break

  name="${${repo:t}%.git}"
  if [ "$name" = ohmyzsh ]; then
    dir="$ZSH"
  else
    dir="${ZSH_CUSTOM}/plugins/${name}"
  fi

  [ -r "$dir/.git/HEAD" ] && [ "$(<$dir/.git/HEAD)" = "$pin" ] && continue

  if [ -d "$dir/.git" ]; then
    # Update in place, so that untracked files inside the work tree (Oh My Zsh's
    # custom/, cache/ and completions/) survive. Fetch only when the commit is
    # not already there (e.g. HEAD is on a branch that points at the pin).
    if git -C "$dir" cat-file -e "${pin}^{commit}" 2>/dev/null ||
      git -C "$dir" fetch -q --depth 1 "$repo" "$pin"; then
      # A local problem (e.g. edited tracked files), not a network one: warn
      # and move on to the other pins without suppressing the network.
      git -C "$dir" checkout -q --detach "$pin" ||
        print -u2 -r -- "plugins.sh: could not check out ${pin[1,7]} in ${dir}"
      continue
    fi
  else
    # Fresh install: assemble in a temp dir and move it into place, so that a
    # failed fetch cannot leave a half-installed checkout behind.
    tmp="${dir}.tmp.$$"
    if git init -q "$tmp" &&
      git -C "$tmp" fetch -q --depth 1 "$repo" "$pin" &&
      git -C "$tmp" checkout -q --detach "$pin"; then
      # Never delete what is already at $dir: remove it only when it is an
      # empty directory, and otherwise move it aside.
      if [ -e "$dir" ] && ! rmdir "$dir" 2>/dev/null; then
        mv "$dir" "${dir}.bak.$$" &&
          print -u2 -r -- "plugins.sh: moved ${dir} (not a git checkout) to ${dir}.bak.$$"
      fi
      [ -e "$dir" ] || mv "$tmp" "$dir"
      rm -rf "$tmp"
      continue
    fi
    rm -rf "$tmp"
  fi

  mkdir -p "${netfail:h}" && : >| "$netfail"
  failed=($netfail)
done

unset repo pin name dir tmp netfail failed pins
