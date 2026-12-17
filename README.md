# Odoo development sandbox

## Install sbx

- **Linux:** On Ubuntu 24.04+, add [Docker’s APT repository](https://docs.docker.com/ai/sandboxes/install/)
  and run `sudo apt install docker-sbx`.
- **macOS:** Run `brew trust docker/tap && brew install docker/tap/sbx`.
- **Windows:** Run `winget install -h Docker.sbx`.

## Prepare your sources

Keep your [extracted Odoo archives](https://www.odoo.com/download) or Git
checkouts in a shared source directory, separate from your projects. This
example uses `~/src`.

```text
~/src/
├── odoo/
│   ├── 18.0/
│   ├── 19.0/
│   └── 20.0/
└── enterprise/    (optional, for separate Git checkouts)
    ├── 18.0/
    ├── 19.0/
    └── 20.0/
```

You only need the versions you use.

## Start the sandbox

Create an empty folder for each project and run `sbx` there. Replace
`my-project` with your project name.

```sh
mkdir -p ~/projects/my-project
cd ~/projects/my-project

sbx run docker.io/beledouxdenis/odoo-dev-sbx:latest . \
    $HOME/src/odoo \
    $HOME/src/enterprise \
    --kit docker.io/sbx/codex-mixin:latest \
    --kit docker.io/sbx/claude-mixin:latest
```

Omit the `enterprise` line if you don't have a separate Enterprise checkout.
Keep only the `--kit` lines for the agents you want.
