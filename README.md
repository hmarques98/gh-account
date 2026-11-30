# gh-account

Use more than one GitHub account on the same computer, one account per folder, with a single command.

```bash
gh-account add acme ~/Acme you@acme.com
```

After that, every repo under `~/Acme/` commits as `you@acme.com` and pushes with its own SSH key. You keep cloning with the normal `git@github.com:...` or `https://github.com/...` URLs that GitHub shows you.

## Install

```bash
mkdir -p ~/.local/bin
curl -fsSL https://raw.githubusercontent.com/hmarques98/gh-account/main/gh-account -o ~/.local/bin/gh-account
chmod +x ~/.local/bin/gh-account
```

Make sure `~/.local/bin` is on your `PATH`.

Needs `git`, `ssh` and the [GitHub CLI](https://cli.github.com) (`gh`). Works on macOS, Linux, and Git Bash on Windows.

## Usage

```bash
gh-account add <name> <folder> <email>   # set up an account for every repo under <folder>
gh-account list                          # show configured accounts
gh-account remove <name>                 # undo the local setup
```

`add` asks you for two things: a passphrase for the new SSH key (you can leave it empty), and a GitHub login, in the browser or by pasting a token. Log in as the account you are setting up.

Example with a personal and a work account:

```bash
gh-account add personal ~/Personal me@example.com
gh-account add acme ~/Acme me@acme.com
```

## What it changes

For `add acme ~/Acme you@acme.com`:

| File | Change |
|---|---|
| `~/.ssh/id_ed25519_acme` | New SSH key, only if it doesn't exist yet. |
| GitHub | Public key uploaded to the logged-in account with `gh ssh-key add`. |
| `~/.ssh/config` | `Host github-acme` block that uses only that key. |
| `~/.gitconfig-acme` | Commit email, plus rules that rewrite `github.com` URLs to `github-acme`. |
| `~/.gitconfig` | One `includeIf "gitdir:~/Acme/"` line that loads `~/.gitconfig-acme`. |

Running `add` again for the same name is safe. It doesn't duplicate anything.

`remove` undoes the local changes and keeps the key files. Delete the key on GitHub yourself if you still have access to the account.

## Good to know

- The settings apply only inside git repos under the folder. In the folder itself, `git config user.email` still shows your global email.
- `add` makes the new account the active one in `gh`. Switch back with `gh auth switch`.
- Pass a real folder path. `includeIf` doesn't match folders reached through a symlink.
- Your default `github.com` setup (global email and key) keeps working for every repo outside the configured folders. If ssh-agent holds several keys, add `IdentitiesOnly yes` to your `Host github.com` block so GitHub always gets the right one.

## Development

```bash
./test.sh
```

Runs `add`, `list` and `remove` in a temporary home folder with stand-ins for `gh`, `ssh` and `ssh-add`. It never touches GitHub, your keychain or your real config.

AI agents: see [`AGENTS.md`](AGENTS.md).

## License

MIT
