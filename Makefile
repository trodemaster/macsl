.PHONY: help build rebuild update check clean status logs shell check-deps

# Branch of dotfiles and machine-cfg to install. Empty: the one in lima.yaml
BRANCH ?=
MACHINE_CFG := $(HOME)/Developer/machine-cfg

# Default target
help: ## Show this help message
	@echo "MacSL VM Management (Simplified)"
	@echo "Uses lima.yaml as the default configuration for the Lima VM"
	@echo ""
	@echo "Available targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

# Reset or create the VM from lima.yaml, then start it
define fresh_vm
	@if [ -d $(MACHINE_CFG)/.git ]; then cd $(MACHINE_CFG) && git fetch -q origin || echo "Warning: could not fetch machine-cfg, using what is there"; fi
	@if [ -f ~/.lima/default/lima.yaml ]; then \
		echo "Resetting existing VM..."; \
		limactl factory-reset default && cp lima.yaml ~/.lima/default/lima.yaml; \
	else \
		echo "Creating new VM..."; \
		limactl create --name=default --tty=false lima.yaml; \
	fi
	@if [ -n "$(BRANCH)" ]; then limactl edit --tty=false --param branch="$(BRANCH)" default; fi
	@echo "Starting VM (timeout 20m for first-boot provisioning)..."
	limactl start --tty=false --timeout 20m default
	@# the first connection is older than the docker group; open a new one that has it
	@limactl shell --reconnect --workdir / default true </dev/null
endef

build: check-deps ## Build and start the Lima VM, erasing an existing one (BRANCH=name picks a branch)
	$(fresh_vm)
	limactl start-at-login default
	@echo "Lima VM is ready! 'make shell' or 'lima' opens a shell, 'make check' tests it"

rebuild: check-deps ## Erase and rebuild the Lima VM (BRANCH=name picks a branch)
	@if launchctl list 2>/dev/null | grep -q "launchd_docker"; then \
		echo "Stopping launchd_docker service..."; \
		launchctl bootout gui/$$(id -u) ~/Developer/machine-cfg/$$(hostname -s)/launchd_docker.plist 2>/dev/null || true; \
	fi
	$(fresh_vm)
	@echo "Lima VM rebuilt! 'make shell' or 'lima' opens a shell, 'make check' tests it"

update: ## Update dotfiles and machine-cfg in the VM
	@if [ -d $(MACHINE_CFG)/.git ]; then cd $(MACHINE_CFG) && git fetch -q origin; fi
	limactl shell --workdir / default bash -lc 'chezmoi update --init --no-tty && chezmoi apply --no-tty' </dev/null

check: ## Test the VM's setup
	@limactl shell --workdir / default bash -lc macsl-check </dev/null

clean: ## Stop and remove the Lima VM
	@echo "Cleaning up Lima VM..."
	@if limactl list | grep -q default; then \
		limactl stop default 2>/dev/null || true; \
		limactl delete default; \
		echo "Lima VM removed"; \
	else \
		echo "Lima VM not found"; \
	fi

status: ## Show status of the Lima VM
	@echo "VM Status:"
	@echo "=========="
	@if limactl list | grep -q default; then \
		echo "Lima VM:"; \
		limactl list | grep default | head -1; \
	else \
		echo "Lima VM: Not found"; \
	fi

logs: ## Show logs for the Lima VM
	@if limactl list | grep -q default; then \
		limactl show-ssh default --format config | grep -E "(HostName|Port)" | head -1 | \
		awk '{print "ssh -p " $$2 " " $$1}' | sh -c 'ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null $$0 "journalctl -f -u docker"'; \
	else \
		echo "Lima VM not running"; \
	fi

shell: ## Open shell in the Lima VM
	@if limactl list | grep -q default; then \
		limactl shell default; \
	else \
		echo "Lima VM not running. Run 'make build' first."; \
	fi

# Check for required dependencies
check-deps:
	@if ! command -v limactl > /dev/null 2>&1; then \
		echo "Error: limactl not found. Install from https://lima-vm.io/docs/installation/"; \
		exit 1; \
	fi
