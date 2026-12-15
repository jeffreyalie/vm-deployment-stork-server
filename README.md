# Stork Server Deployment

This repository contains the infrastructure and configuration for deploying an ISC Stork server using Terraform and Ansible.

## Directory Structure

```
ansible/
├── cfg
├── inventory/
│   ├── inventory.yml
│   ├── group_vars/
│   │   └── stork_servers.yml
│   └── host_vars/
│       └── stork01.yml
├── roles/
│   ├── stork_install/
│   │   ├── tasks/
│   │   │   └── main.yml
│   │   ├── templates/
│   │   └── ...
│   └── stork_config/
│       ├── tasks/
│       │   └── main.yml
│       ├── templates/
│       │   ├── stork-config.yaml.j2
│       │   └── stork-postgresql.conf.j2
│       └── ...
├── playbooks/
│   ├── install_stork.yml
│   └── configure_stork.yml
└── cfg

.gitea/workflows/
├── install-stork.yml
└── configure-stork.yml
```

## Ansible Roles

### stork_install
- Installs isc-stork-server and PostgreSQL
- Checks installed package versions

### stork_config
- Configures PostgreSQL connection for Stork
- Sets up Stork server settings
- Initializes the database
- Configures authentication and administrator access
- Enables and starts services

## GitHub Actions Workflows

1. `install-stork.yml` - Installs Stork server components
2. `configure-stork.yml` - Configures Stork server after installation

Both workflows:
- Fetch SSH key from OpenBao
- Fetch Stork secrets from OpenBao 
- Connect to stork01 using the provided IP
- Run respective Ansible playbooks