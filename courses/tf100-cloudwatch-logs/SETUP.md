# Host-Specific Setup and Troubleshooting

Use this guide for operating-system-specific installation details or when a
baseline check in [README.md](README.md) fails. The lab commands themselves are
in the README and assume a POSIX-compatible shell.

## macOS

Install [Homebrew](https://brew.sh/) if needed, then install Git, AWS CLI v2,
and Terraform:

```sh
brew install git awscli python
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
```

Install Docker Desktop from the
[official macOS instructions](https://docs.docker.com/desktop/setup/install/mac-install/):

1. Download the installer for Apple silicon or Intel, as appropriate.
2. Open `Docker.dmg` and drag Docker into Applications.
3. Open Docker Desktop and accept its terms.
4. Wait for Docker Desktop to finish starting.

Docker Desktop includes Docker Compose v2; do not install the legacy
`docker-compose` v1 separately.

If Docker is not running, open Docker Desktop and wait for it to finish
starting before retrying `docker info`.

## Ubuntu Linux

Install Git and packages used by the installers:

```sh
sudo apt-get update
sudo apt-get install -y ca-certificates curl git gnupg lsb-release python3 unzip wget
```

Add Docker's official APT repository:

```sh
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
sudo apt-get update
```

Install Docker Engine and its Compose plugin:

```sh
sudo apt-get install docker-ce docker-ce-cli containerd.io \
  docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
```

For other Linux distributions, follow Docker's official
[installation instructions](https://docs.docker.com/engine/install/).

If Docker commands require `sudo`, either use the documented
[Linux post-install options](https://docs.docker.com/engine/install/linux-postinstall/)
or prefix Docker commands in the README with `sudo`. Membership in the `docker`
group grants root-equivalent privileges; understand that tradeoff before
changing group membership.

Install Terraform using HashiCorp's official APT repository:

```sh
wget -O - https://apt.releases.hashicorp.com/gpg \
  | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" \
  | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt-get update
sudo apt-get install -y terraform
```

Install AWS CLI v2 using the
[official AWS Linux installer](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html):

```sh
curl -fsSL https://awscli.amazonaws.com/v2/install.sh | bash
```

The user installer places the AWS CLI under `$HOME/.local/bin`. If `aws` is not
found, add that directory to your `PATH` using your shell's startup file, then
open a new terminal.

## Windows

Use Ubuntu in WSL 2 for the POSIX shell commands in this course. Install Docker
Desktop on Windows and enable WSL integration for your Ubuntu distribution.
Install Git, Terraform, and AWS CLI v2 inside WSL using the Ubuntu instructions
above. Follow Microsoft's
[WSL installation guide](https://learn.microsoft.com/windows/wsl/install) and
Docker's [WSL 2 backend guide](https://docs.docker.com/desktop/features/wsl/).

If Docker is unavailable inside WSL, check that Docker Desktop is running and
that WSL integration is enabled for the distribution.

## Troubleshooting

- **Docker daemon unavailable:** Start Docker Desktop on macOS/Windows, or run
  `sudo systemctl start docker` on Ubuntu, then rerun `docker info`.
- **Docker permission error on Ubuntu:** Prefix Docker commands with `sudo` or
  follow the Docker Linux post-install documentation linked above.
- **Port 4566 is unavailable:** Check whether another local service is using
  the port, stop that service if appropriate, then retry `docker compose up`.
- **Floci is unhealthy:** From the repository root, inspect
  `docker compose logs floci`.
- **AWS CLI cannot connect:** Confirm the `AWS_ACCESS_KEY_ID`,
  `AWS_SECRET_ACCESS_KEY`, `AWS_DEFAULT_REGION`, and `AWS_ENDPOINT_URL`
  variables from the README are set in the current terminal and Floci is
  running.
- **Terraform cannot initialize:** Confirm Internet access, then rerun
  `terraform -chdir=terraform init`.
- **A tool is not found after installation:** Reopen the terminal so it reloads
  the updated `PATH`; on Ubuntu, the AWS CLI user install may require adding
  `$HOME/.local/bin`.
