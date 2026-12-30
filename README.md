# Overwatch Competitive Pi Tracker - OWCPiT

![OWCPiT Logo](/assets/images/OWCPIT-logo.png)

Track your competitive progress using the Overwatch Competitive Tracker and host the database in your Orange Pi Zero 3

## Hardware

### Orange Pi Zero 3
- OS: Ubuntu 22.04.5 LTS (Jammy Jellyfish)
- Architecture: ARM64 (aarch64)
- Kernel: 6.1.31-sun50iw9
- Processor: Allwinner H618 64bit
- RAM: 4GB LPDDR4

## Initial server configuration

Run the script inside the folder `server-setup` called `setup-owcpit.sh` to pre configure your Orange Pi Zero 3 Ubuntu 22 server.

The script is designed for your Orange Pi Zero 3 running Ubuntu 22.04.5 LTS (ARM64). It installs:
- Essential Linux utilities and development tools.
- Docker Engine.
- Docker Compose.
- Docker Buildx.
- SQLite CLI.
- Tailscale.
- Automatic startup for Docker and Tailscale.
- Docker permissions for your current user.
- It also checks that the system is compatible before proceeding.

After the installation reconnect through SSH. This is important because the script adds your user to the Docker group. You need a new login session for that permission to take effect.

### Authenticate Tailscale
```
sudo tailscale up
```
Follow the authentication link displayed in the terminal.


>One important consideration: I deliberately haven't installed Node.js, Vue, Express or other application dependencies globally. We'll install those in their respective Docker containers, keeping your Orange Pi's operating system clean and easier to maintain.