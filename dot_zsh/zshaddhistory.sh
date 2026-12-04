function zshaddhistory() {
  emulate -L zsh
  # Case-sensitive so that variable names like GITHUB_TOKEN and
  # AWS_SECRET_ACCESS_KEY are caught while everyday commands such as
  # `kubectl get secret` still reach the history.
  if [[ $1 = *(PASSWORD|TOKEN|SECRET|API_KEY)* ]] ; then
    return 1
  fi
  return 0
}
