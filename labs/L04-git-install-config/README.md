# L04: Install and Configure Git ⚙️

> **You will:** install Git properly, set your identity, and learn the **3 config scopes**, line-ending handling, the default branch, the credential helper, and SSH keys.

## Concept in 60 seconds: config is layered

```
  --system   <git-install>/etc/gitconfig        all users on the machine
     ▲ overridden by
  --global   ~/.gitconfig                       you, every repo
     ▲ overridden by
  --local    <repo>/.git/config                 this repo only   ← wins
```

Your `user.name` and `user.email` are **written into every commit object** (`author` / `committer` lines). They are not a login. GitHub links a commit to your profile by matching the email.

## Steps

### 1. Install
| OS | Command / action |
|---|---|
| Windows | Installer from <https://git-scm.com/download/win>. Choose: *Git from the command line and 3rd-party software*, *Checkout Windows-style, commit Unix-style* (`core.autocrlf=true`), *Git Credential Manager* |
| macOS | `brew install git` (or `xcode-select --install`) |
| Linux | `sudo apt install -y git` / `sudo dnf install -y git` |

```bash
git --version
which -a git          # Windows Git Bash: /mingw64/bin/git
```

### 2. Identity (global)
```bash
git config --global user.name  "Ada Lovelace"
git config --global user.email "ada@example.com"   # use the email on your GitHub account,
                                                   # or <id>+<user>@users.noreply.github.com
```

### 3. Sensible defaults
```bash
git config --global init.defaultBranch main
git config --global core.editor "code --wait"      # or: nano, vim
git config --global pull.rebase false              # pull = fetch + merge (L08 explores this)
git config --global color.ui auto
git config --global alias.lg "log --graph --oneline --decorate --all"
# line endings
git config --global core.autocrlf true             # Windows
git config --global core.autocrlf input            # macOS / Linux
```

### 4. Inspect what you configured, and where each value comes from
```bash
git config --global --list
git config --list --show-origin --show-scope
git config user.email          # the effective value
```

### 5. Prove that scopes override each other
```bash
mkdir -p sandbox/l04-scope && cd sandbox/l04-scope && git init
git config --local user.email "work@company.com"
git config --show-origin user.email     # → file:.git/config  work@company.com
cd ../.. && git config --show-origin user.email   # in the course repo → which file?
```
> In L00 you set `user.email` *locally* in the course repo, so this prints `file:.git/config`.
> Now that a global identity exists, remove the local override:
> `git config --unset user.name; git config --unset user.email`. Run the command again and it prints `file:~/.gitconfig`.

### 6. Authentication to GitHub (choose one)
**HTTPS + Git Credential Manager** (default on Windows):
```bash
git config --global credential.helper        # → manager
```
**SSH keys** (recommended for engineers):
```bash
ssh-keygen -t ed25519 -C "ada@example.com"   # press Enter to accept the default path; set a passphrase
cat ~/.ssh/id_ed25519.pub                    # copy → GitHub → Settings → SSH and GPG keys → New
ssh -T git@github.com                        # → "Hi <user>! You've successfully authenticated…"
```
> ⚠️ Paste only the **`.pub`** file. The private key never leaves your machine and never goes in the manual.

## Under the hood
```bash
cat ~/.gitconfig          # it is just an INI file
cat sandbox/l04-scope/.git/config
```

## Challenge 🏆
Set up a **conditional include**, so that every repo under `~/work/` automatically uses your work email:
```ini
# ~/.gitconfig
[includeIf "gitdir:~/work/"]
    path = ~/.gitconfig-work
```
Prove it works with `git config --show-origin user.email` inside a repo under `~/work/`.

## Checkpoint
1. Which scope wins if `user.email` is set in both the global and the local config? How did you prove it?
2. Why is `core.autocrlf` different on Windows and Linux? What breaks if you get it wrong?
3. Is `user.email` used for authentication? Explain.

## Evidence
```bash
./scripts/lab.sh capture 04 sandbox/l04-scope    # env.txt records your redacted config
```
Note: `l04-scope` needs at least one commit before capture works:
`echo scope > s.txt && git add . && git commit -m "chore: scope test"`.
