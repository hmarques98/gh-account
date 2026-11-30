# AGENTS.md

`gh-account` is a single bash script that sets up one GitHub account per folder. Keep it a single file with no dependencies beyond `git`, `ssh` and `gh`, so the one-line `curl` install keeps working.

## Files

- `gh-account`: the script.
- `test.sh`: sandboxed test. Run it after every change.
- `README.md`: user docs. Update its "What it changes" table if the script's effects change.

## What the script changes

`add <name> <folder> <email>`:

- `~/.ssh/id_ed25519_<name>` and `.pub`: created only if missing.
- `~/.ssh/config`: appends a `Host github-<name>` block with `IdentitiesOnly yes`, only if missing.
- `~/.gitconfig-<name>`: rewritten each time with the email and `insteadOf` rules.
- `~/.gitconfig`: adds `includeIf "gitdir:<folder>/"`, only if missing.
- GitHub: `gh ssh-key add` to the active `gh` account.

`remove <name>` finds everything by the `github-<name>`, `id_ed25519_<name>` and `.gitconfig-<name>` naming. Don't change that naming without updating `remove` and the test.

`add` must stay safe to run twice.

## Rules for agents helping a user

- Don't run `add` on the user's behalf. It needs them at the keyboard for the key passphrase and the GitHub login. Give them the command.
- Read `~/.ssh/config` and `~/.gitconfig` before and after, and keep a backup before any hand edit.
- Never print or copy a private key (the file without `.pub`).
- After `add`, the new account is the active `gh` account. Tell the user about `gh auth switch`.

## Testing

`./test.sh` sets `HOME` to a temp folder, replaces `gh`, `ssh` and `ssh-add` with no-op stubs on `PATH`, and checks:

- `add` twice creates no duplicates.
- Inside the folder: email and both URL rewrites apply.
- Outside the folder: global email and URLs are untouched.
- `remove` deletes only that account and leaves other accounts and the `github.com` block alone.

Gotcha: `includeIf "gitdir:"` doesn't match through symlinks, and macOS temp folders live under the `/var` symlink. The test resolves its temp folder with `pwd -P`.
