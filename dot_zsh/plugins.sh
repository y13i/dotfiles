# Pin Oh My Zsh and every plugin to a commit hash instead of following the
# default branch. Renovate (customManagers in renovate.json) opens a PR when
# upstream HEAD moves; review the diff there before merging.
#
# Oh My Zsh comes first: the plugins are installed inside it ($ZSH/custom).
# Its own updater is disabled in .zshrc, so that it stays at the pin.
pins=(
  "https://github.com/ohmyzsh/ohmyzsh" 8ba0ed4edeee39d4a00796279362a131056ad809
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
    # custom/, cache/ and completions/) survive. A failed fetch changes nothing.
    git -C "$dir" fetch -q --depth 1 "$repo" "$pin" &&
      git -C "$dir" checkout -q --detach "$pin"
  else
    # Fresh install: assemble in a temp dir and move it into place, so that a
    # failed fetch cannot leave a half-installed checkout behind.
    tmp="${dir}.tmp.$$"
    git init -q "$tmp" &&
      git -C "$tmp" fetch -q --depth 1 "$repo" "$pin" &&
      git -C "$tmp" checkout -q --detach "$pin" &&
      rm -rf "$dir" && mv "$tmp" "$dir"
  fi || {
    [ -n "$tmp" ] && rm -rf "$tmp"
    mkdir -p "${netfail:h}" && : >| "$netfail"
    failed=($netfail)
  }
  tmp=
done

unset repo pin name dir tmp netfail failed pins
