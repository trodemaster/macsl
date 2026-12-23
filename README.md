# MacSL - Lima VM for linux services on macOS

MacSL provides a streamlined Lima-based Linux virtual machine setup optimized for hosting docker containers macOS

## Requirements

- **macOS** (Intel or Apple Silicon)
- **Lima** - https://lima-vm.io
- **Docker** -  Install via package manager

## Available Commands

```bash
make help          # Show this help
make build         # Build and start the Lima VM using lima.yaml
make rebuild       # Erase and rebuild the Lima VM
make check         # Test the VM's setup
make update        # Update dotfiles and machine-cfg in the VM
make clean         # Stop and remove the Lima VM
make status        # Show status of the Lima VM
make logs          # Show logs for the Lima VM
make shell         # Open shell in the Lima VM
```

### Lima Shorthand Commands

Since MacSL uses Lima's default instance, you can also use Lima's built-in commands:

```bash
lima              # Open shell (same as 'make shell')
lima uname -a     # Run commands directly
limactl list      # List all instances
```

## VM Configuration

The VM is configured via `lima.yaml` and runs as Lima's default instance:

- **Ubuntu 26.04 LTS** (Resolute, ARM64/x86_64)
- **Resources**: 8 CPUs, 16GB RAM, 100GB disk
- **SSH access** on port 6666
- **VM Type**: Apple Virtualization (VZ)
- **Network**: NAT with VZ networking
- **Automatic file sharing** with macOS host
- **Docker support** with rootful configuration
- **Development tools** via chezmoi dotfiles

### Key Features

- **Automatic image updates**: Uses the latest Ubuntu 26.04 image
- **Host integration**: Access host directories and Docker
- **Login auto-start**: VM starts automatically on login
- **Rosetta support**: Intel emulation on Apple Silicon
- **SSH key loading**: Automatic loading of SSH public keys

### Directory Mounts

- `~/Developer` - Development workspace
- `~/Downloads` - File sharing
- `~/scratch` - Temporary workspace

These are writable, and appear in the VM at the same path as on the Mac. Deleting a file there deletes it on the Mac.

## Dotfiles and machine-cfg

On its first boot the VM installs [dotfiles](https://github.com/trodemaster/dotfiles), and `machine-cfg` if the Mac has it in `~/Developer`. The VM is named `macsl`, so it uses the `macsl` folder in `machine-cfg`.

`machine-cfg` is private and the VM has no GitHub login. The VM copies the version the Mac last downloaded, so make changes to it on the Mac.

To choose the branch of both, change `branch` in `lima.yaml`, or name it for one rebuild:

```bash
make rebuild BRANCH=main
```

Later boots don't change these files. To update them, run `make update`.

## Docker Setup

The VM includes automatic Docker installation with:

- **Rootful Docker** with socket forwarding to macOS
- **Host socket forwarding** for macOS Docker CLI access
- **Service management** with systemd

### Using Docker from macOS

After VM setup, the Lima startup message will show the exact commands to run. Copy and execute the Docker context commands from the message:

```bash
# Commands shown in VM startup (example):
docker context create lima --docker "host=unix:///Users/blake/.lima/default/sock/docker.sock"
docker context use lima
docker run --rm hello-world
```


## Customization

Edit `lima.yaml` to modify:

- VM resources (CPUs, memory, disk)
- Network settings and port forwards
- Additional mounts or services
- Container configurations

## Troubleshooting

### Check VM status
```bash
make status
limactl list
```

### View VM logs
```bash
make logs
```

### Reset VM completely
```bash
make rebuild
```

### Access VM directly
```bash
lima                    # Open shell
lima uname -a          # Run commands
limactl show-ssh       # Get SSH details
```

### Common Issues

- **Port conflicts**: Change SSH port in `lima.yaml` if 6666 is in use
- **Permission issues**: Ensure Lima has proper macOS permissions
- **Network issues**: Check Virtualization framework settings in macOS
- **VM not found**: Run `make build` to create the VM first

## File Structure

```
.
├── lima.yaml           # VM configuration (Lima format)
├── Makefile           # Build and management commands
├── LICENSE            # License information
└── README.md          # This documentation
```
