#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")" && pwd)
t=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$t"' EXIT

mkdir -p "$t/home/.ssh" "$t/stub"
for c in gh ssh ssh-add; do printf '#!/bin/sh\nexit 0\n' > "$t/stub/$c"; chmod +x "$t/stub/$c"; done
export HOME="$t/home" PATH="$t/stub:$PATH"

printf '[user]\n\tname = Test User\n\temail = work@example.com\n[includeIf "gitdir:~/Personal/"]\n\tpath = ~/.gitconfig-personal\n' > "$HOME/.gitconfig"
printf 'Host github.com\n  IdentityFile ~/.ssh/id_ed25519\n  IdentitiesOnly yes\n' > "$HOME/.ssh/config"
ssh-keygen -q -t ed25519 -N "" -C test -f "$HOME/.ssh/id_ed25519_acme"

fail() { echo "FAIL: $*"; exit 1; }
g="$root/gh-account"

"$g" add acme "$HOME/Acme/" dev@acme.com >/dev/null
"$g" add acme "$HOME/Acme" dev@acme.com >/dev/null

[ "$(grep -c '^Host github-acme$' "$HOME/.ssh/config")" = 1 ] || fail "ssh host block missing or duplicated"
[ "$(grep -c 'gitconfig-acme' "$HOME/.gitconfig")" = 1 ] || fail "includeIf missing or duplicated"

git init -q "$HOME/Acme/repo"
[ "$(git -C "$HOME/Acme/repo" config user.email)" = dev@acme.com ] || fail "email inside folder"
[ "$(git -C "$HOME/Acme/repo" ls-remote --get-url git@github.com:o/r.git)" = git@github-acme:o/r.git ] || fail "ssh url rewrite"
[ "$(git -C "$HOME/Acme/repo" ls-remote --get-url https://github.com/o/r.git)" = git@github-acme:o/r.git ] || fail "https url rewrite"

git init -q "$HOME/other"
[ "$(git -C "$HOME/other" config user.email)" = work@example.com ] || fail "email outside folder"
[ "$(git -C "$HOME/other" ls-remote --get-url git@github.com:o/r.git)" = git@github.com:o/r.git ] || fail "url outside folder"

"$g" remove acme >/dev/null
! grep -q 'github-acme' "$HOME/.ssh/config" || fail "ssh block not removed"
! grep -q 'gitconfig-acme' "$HOME/.gitconfig" || fail "includeIf not removed"
[ ! -e "$HOME/.gitconfig-acme" ] || fail "gitconfig-acme not removed"
grep -q 'gitconfig-personal' "$HOME/.gitconfig" || fail "remove touched another account"
grep -q '^Host github.com$' "$HOME/.ssh/config" || fail "remove touched github.com block"

echo "all tests passed"
