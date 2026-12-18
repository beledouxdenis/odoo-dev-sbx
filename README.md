# Odoo development sandbox

Run AI coding agents in a disposable sandbox for Odoo development.
With [Docker Sandboxes](https://docs.docker.com/ai/sandboxes/), agents can
install dependencies and run tests in an isolated microVM. Changes to mounted
files persist on your machine after you remove the sandbox.

Run any Odoo version from **6.1 to the latest release** by mounting its source code.
Odoo 17 and later run directly in the sandbox. For older versions, the agent
starts a Docker container inside the sandbox with the dependencies that version needs.

This repository contains only sandbox configuration and Dockerfiles. There is no code.
It uses Docker images from [odoo-dev-container-images](https://github.com/beledouxdenis/odoo-dev-container-images).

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

## Disable SSH agent forwarding

By default, sandbox processes can ask your host's SSH agent to authenticate
or sign data. Run this once on the host to disable forwarding for all your
local sandboxes:

```sh
sbx settings set ssh.agentForwardingEnabled false
```

## Enable copy and paste (optional)

To use `/copy` in Codex, enable `clipboard.textCopy`. This lets any sandbox
process overwrite the text on your host clipboard.

With all three settings off, you can still drag to select text in your
host terminal and use its shortcuts to copy the selection or paste text
into Codex.

| Terminal | Copy selection | Paste into Codex |
| --- | --- | --- |
| Most Linux terminals and Windows Terminal | Ctrl+Shift+C | Ctrl+Shift+V |
| macOS Terminal | Command+C | Command+V |

If dragging doesn't select text, try holding Shift while you drag.

Run only the commands you need on the host.

```sh
# Allow Codex's /copy command to write to the host clipboard (default: false)
sbx settings set clipboard.textCopy true

# Paste screenshots into Codex or Claude Code with Ctrl+V (default: false)
sbx settings set clipboard.imagePaste true

# Paste host clipboard text into graphical apps in the sandbox (default: false)
sbx settings set clipboard.textPaste true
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

## Connect over SSH

In another terminal on the host, configure SSH once and list your sandboxes:

```sh
sbx setup ssh
sbx ls
```

Append `.sbx` to the sandbox name shown by `sbx ls`. For the example above:

```sh
ssh odoo-dev-sbx-my-project.sbx
```

## Create a ChatGPT project over SSH

Start the sandbox with the Codex mixin and [configure SSH](#connect-over-ssh).
Then open the ChatGPT desktop app.

1. Click **+** next to **Projects** in the sidebar.

   <img src="docs/chatgpt-projects.png" width="245" alt="Projects heading with the plus button on the right">

2. Name the project `my-project`. Under **Source folders**, open the **This computer**
   menu and select **Add remote**.

   <img src="docs/chatgpt-add-remote.png" width="506" alt="Create project dialog with Add remote highlighted in the source folder menu">

3. Enter a display name and the sandbox hostname, such as `odoo-dev-sbx-my-project.sbx`.
   Leave **SSH port** blank, keep **No Auth** selected, and click **Save**.

   <img src="docs/chatgpt-ssh-connection.png" width="503" alt="SSH connection named my-project with the sandbox hostname and No Auth selected">

4. Select the new remote and choose the mounted project folder. Use the same
   absolute path as on the host, such as `/Users/dle/projects/my-project`.
   Click **Create project** and check that the project shows **Connected**.

   <img src="docs/chatgpt-connected.png" width="573" alt="Connected ChatGPT project showing the mounted my-project folder">
