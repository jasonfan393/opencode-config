# opencode-config

My portable [OpenCode](https://opencode.ai) V2 configuration: the global
`opencode.jsonc` + `cli.json`, with plugins vendored as **git submodules**
under `plugins/`.

The idea: on a fresh machine, clone this repo straight into the global
config location and OpenCode picks everything up — no manual copying.

## Install (fresh machine)

Requires OpenCode v2 on `PATH`.

```bash
# If ~/.config/opencode already exists, back it up first (see below).
git clone --recurse-submodules https://github.com/jasonfan393/opencode-config.git ~/.config/opencode
opencode --version   # sanity check; start a session and run /models
```

If `~/.config/opencode` is not empty, move it aside first, clone, then
restore only the per-install files listed under “Never committed”:

```bash
mv ~/.config/opencode ~/.config/opencode.backup-$(date +%Y%m%d%H%M%S)
git clone --recurse-submodules https://github.com/jasonfan393/opencode-config.git ~/.config/opencode
cp -p ~/.config/opencode.backup-*/service.json ~/.config/opencode/service.json 2>/dev/null || true
cp -p ~/.config/opencode.backup-*/auth.json ~/.config/opencode/auth.json 2>/dev/null || true
```

## Update

```bash
git -C ~/.config/opencode pull --ff-only
git -C ~/.config/opencode submodule update --init --recursive
```

## Never committed

These stay per-machine and are gitignored — restore them from your old
install (above) rather than copying them into the repo:

- `service.json` — background-service password generated per install
- `auth.json` — provider/account credentials
- `.env*`, `*.bak`, `node_modules/`

## Plugins

| Path                            | Repo                                                       |
| ------------------------------- | ---------------------------------------------------------- |
| `plugins/opencode-model-router` | https://github.com/jasonfan393/opencode-model-router |

Bump a plugin to its latest commit:

```bash
git -C ~/.config/opencode/plugins/opencode-model-router pull
git -C ~/.config/opencode add plugins/opencode-model-router
git -C ~/.config/opencode commit -m "Bump opencode-model-router"
```

## Layout

```text
~/.config/opencode/            (this repo when cloned in place)
├── opencode.jsonc             # global config; plugins entry points at ./plugins/…
├── cli.json                   # TUI/CLI preferences
└── plugins/
    └── opencode-model-router/ # git submodule
```
