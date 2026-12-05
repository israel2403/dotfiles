# Dotfiles

Personal Omarchy setup, managed with GNU Stow.

## Fresh Omarchy 4 (Quattro) install

All you need is the **passphrase of the encrypted GitHub token** in
`secrets/github-token.age`. Your git name and email are already set in
`git/.gitconfig`.

Omarchy already ships `git`. Everything else `install` needs (`stow`, `gh`,
`openssh`, build tools) it installs itself. Then:

```bash
git clone https://github.com/israel2403/dotfiles.git ~/dotfiles
~/dotfiles/install          # same as: cd ~/dotfiles && make
```

`install` asks for your sudo password and the token passphrase at the start,
then runs on its own:

1. installs the prerequisites (`git`, `stow`, `github-cli`, `openssh`, `age`, ...);
2. decrypts the token and signs `gh` in with it, creates `~/.ssh/id_ed25519`, adds it to your
   GitHub account and switches `~/dotfiles` to SSH so you can push;
3. links every config (local files that differ are kept as
   `<file>.pre-stow.<time>`), installs the package lists, Docker, Zsh, Java,
   Node, Angular, Lean and the other tools;
4. runs `doctor-dev-env` to check that everything works.

Every step can be re-run safely. Failed steps are listed at the end, with the
full log in `~/.local/state/dotfiles/`. When it finishes, log out and back in.

### The encrypted GitHub token

`secrets/github-token.age` holds a classic GitHub token (scopes `repo`,
`read:org`, `admin:public_key`) encrypted with [age](https://age-encryption.org)
and a passphrase. Without that file, or after 3 wrong passphrases, `install`
asks you to paste a token instead.

When the token expires (or to replace it), create a new one at
<https://github.com/settings/tokens/new>, then:

```bash
encrypt-github-token        # asks for the token (hidden) and a passphrase
git add secrets/github-token.age && git commit -m "Update encrypted GitHub token" && git push
```

The repo is public, so anyone can try to guess the passphrase offline: use a
long one (5-6 random words, or let age generate it) and keep it in your password
manager. If it ever leaks, revoke the token on GitHub; the old file is then
useless.

## Daily Use

```bash
make sync        # git pull + restow + install packages newly added to the lists
make dry-run     # preview make sync
make doctor      # re-check tools and zsh helpers
make restow      # refresh config links only
make status      # git status + links into the repo
```

`make sync` never upgrades the system (use `omarchy-update`) and only asks for
sudo when a listed package is missing. Pull conflicts stop the sync instead of
silently dropping either side.

The profile packages are defined in `scripts/.local/bin/stow-profile`. The
`hypr` package carries the intentionally managed Hyprland fragments, including
`input.lua` (current Omarchy) and `input.conf` (older installs), both set to
English (US) only, with the AltGr-international variant: Right Alt types
international characters (AltGr+n = ñ, AltGr+e = é).

## Packages

### Shells

* `bash/.bashrc` sources every `*.sh` file under `~/.config/profile.d/`.
* `zsh/.zshrc` initializes Oh My Zsh and explicitly loads focused modules from
  `~/.config/zsh/functions`, `~/.config/zsh/integrations`, and
  `~/.config/zsh/keybindings.zsh`.
* `fff/.config/profile.d/fff.sh` keeps the shared FFF environment available to
  Bash; native Zsh wrappers live in `integrations/fff.zsh`.

Zsh sources each module explicitly in responsibility order: general functions,
tool integrations, then keybindings. Because all module files belong to the
`zsh` Stow package, a missing file is treated as a startup error rather than
being silently ignored.

### Git Workflow

Interactive Git workflows use the `gf` prefix to avoid common alias collisions:

| Command | Purpose |
| --- | --- |
| `gfshow` | Inspect a historical commit |
| `gfdiff` | Compare a base commit with a target commit |
| `gfbranch` | Select and switch branches |
| `gfdetach` | Temporarily inspect an old project version |
| `gfreturn` | Return to the previous branch |
| `gfnewbranch` | Start a new branch from an old commit |
| `gfrestorefile` | Restore one file from a historical commit |

Recommended workflow for course exercises:

1. Complete one meaningful version of an exercise.
2. Commit it with a descriptive message.
3. Modify the code to implement the next version.
4. Commit the next version.
5. Use `gfshow` to inspect an implementation.
6. Use `gfdiff` to compare implementations.
7. Use `gfdetach` only for temporary read-only inspection.
8. Use `gfnewbranch` when experimentation should continue from an old version.
9. Use `gfreturn` to leave detached HEAD safely.

For example:

```text
java/loops: implement while-loop version
java/loops: replace with do-while version
java/loops: refactor using for-loop
java/loops: extract validation method
```

This preserves each meaningful implementation in Git history instead of keeping
obsolete code commented out.

The selectors return complete object IDs and full refs, so display formatting
never becomes command input. Remote branch selection excludes symbolic `HEAD`
refs for every remote and resolves the configured remote name from the full ref
instead of assuming it is named `origin`. Detached-HEAD transitions require a
clean worktree, and `gfreturn` refuses to run unless HEAD is actually detached.

Optional Homebrew tools are initialized by `integrations/cli-tools.zsh` when
installed. `eza` provides `ls`/`l` for quick listings, `ll` for a Git-aware long
view, `la` to include hidden files, `ld` for directories only, and `lt` for a
two-level tree that omits common generated directories. `zoxide` provides `z`
for ranked directory jumps and `zi` for interactive fuzzy selection without
replacing normal `cd`. `bat` is available even on Ubuntu systems that name the
binary `batcat`; interactive `cat` gains syntax highlighting without decorating
redirected output, while `bcat` provides line numbers, file headers, Git-change
markers, and automatic paging. Git uses `delta` as its global pager; fzf
previews explicitly use `git --no-pager` so they remain non-blocking regardless
of pager configuration.

### Development

* `nvim` contains the LazyVim-based Neovim config, including JSP/HTML/CSS/JavaScript support.
  JSP EL completion discovers request attributes set by Java servlets that
  forward to the current page, so `${mes` can complete to `${message}`.
* `tomee-jsp` installs a minimal Jakarta JSP/TomEE example at `~/Projects/tomee-jsp`.
* `lean` adds `~/.elan/bin` to your shell PATH after `setup-lean` installs elan.
* `sdkman` initializes SDKMAN from `~/.config/profile.d/sdkman.sh`.
* `nvm` initializes NVM from either Ubuntu's `~/.nvm/nvm.sh` or Arch's
  `/usr/share/nvm/init-nvm.sh`.
* `scripts` installs bootstrap helpers into `~/.local/bin`.

### JSP with Apache TomEE

The `tomee-jsp` Stow package provides a minimal Maven WAR project using Jakarta EE 10 and TomEE 10.2.0.
Java, Maven, and Java language tooling are intentionally not installed again.

```bash
cd ~/Projects/tomee-jsp
mvn clean package tomee:run
```

Open <http://localhost:8080/jsp-demo/hello>. Type `quit` in the Maven console
to stop TomEE cleanly.

Create another JSP/TomEE project from any directory with the Zsh helper:

```bash
mvn_tomee_new my-webapp
mvn_tomee_new --group com.acme --java 21 my-webapp
```

Run `mvn_tomee_new --help` for version overrides and environment defaults.

### Terminal Markdown Preview

Browser preview remains available from Neovim, but `md-preview` gives you a
terminal-rendered view for Ghostty and Zellij.

Install Glow:

```bash
setup-glow
```

Use it in another Zellij pane beside Neovim:

```bash
md-preview --watch notes/discrete-math.md
```

For a one-shot rendered pager:

```bash
md-preview notes/discrete-math.md
```

### Lean 4 Proof Workflow

The Neovim config includes Lean 4 editing through `lean.nvim`, Lean LSP,
Tree-sitter highlighting, Telescope integration, and Markdown preview for notes.

Install or refresh the toolchain:

```bash
setup-lean
```

Create a mathlib-backed proof sandbox for discrete mathematics:

```bash
mkdir -p ~/projects/proofs
cd ~/projects/proofs
lake new discrete_math math
cd discrete_math
lake update
lake exe cache get
nvim DiscreteMath/Basic.lean
```

Useful Neovim mappings inside `.lean` files:

```text
<leader>lg  show current proof goal
<leader>li  toggle Lean infoview
<leader>lt  show term goal
<leader>ld  jump to definition
<leader>lh  hover
<leader>la  code action
```

### Apps

* `qutebrowser` stows `~/.config/qutebrowser/config.py`.
* `fff` stows `~/.config/fff`.
* `ghostty` stows `~/.config/ghostty/config` with your Tokyo Night terminal
  setup.

## Package Manifests

* `packages/apt.txt` is used on Ubuntu/Debian.
* `packages/pacman.txt` and `packages/aur.txt` are used on Arch/Omarchy.

Run:

```bash
migrate-packages --dry-run
```

to preview what will be installed for the current OS.
