# Odoo development sandbox

Run AI coding agents in a disposable sandbox for Odoo development.
With [Docker Sandboxes](https://docs.docker.com/ai/sandboxes/), agents can
install dependencies and run tests in an isolated microVM. Changes to mounted
files persist on your machine after you remove the sandbox.

Run any Odoo version from **6.1 to the latest release** by mounting its source code.
Odoo 17 and later run directly in the sandbox. For older versions, the agent
starts a Docker container inside the sandbox with the dependencies that version needs.

![Docker Sandboxes dashboard showing a running Odoo sandbox and its network log](docs/sbx-dashboard.png)

## Install sbx

#### Ubuntu 24.04 or later
```sh
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(lsb_release -cs)
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
sudo apt install docker-sbx
```

#### macOS
```sh
brew trust docker/tap
brew install docker/tap/sbx
```

#### Windows
```sh
winget install -h Docker.sbx
```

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
