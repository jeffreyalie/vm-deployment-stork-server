# vm-deployment-stork-server

Ansible deployment for ISC Stork Server on `stork01` (`10.206.213.235`).

## Design

Two separate Gitea Actions workflows:

1. **Install**: installs PostgreSQL, configures the official ISC Stork APT repository, installs `isc-stork-server`, and reports package versions.
2. **Configure**: reads PostgreSQL credentials from OpenBao, creates the Stork database/user with `stork-tool`, writes `/etc/stork/server.env`, and enables/starts the Stork service.

No Ansible Galaxy requirements or collection downloads are used. The runner is expected to already have `ansible-playbook`, `curl`, and `jq`.

## Repository layout

```text
.gitea/workflows/
  stork-install.yml
  stork-configure.yml
ansible/
  ansible.cfg
  inventory/
    inventory.yml
    group_vars/stork_servers/main.yml
    host_vars/stork01/main.yml
  roles/
    stork_install/tasks/main.yml
    stork_config/tasks/main.yml
    stork_config/templates/server.env.j2
  playbooks/
    stork_install.yml
    stork_configure.yml
```

## OpenBao KV v2 secret

Mount: `homelab`  
Secret path: `stork`  
API endpoint: `${VAULT_ADDR}/v1/homelab/data/stork`

Store these fields:

```yaml
stork_db_name: stork
stork_db_user: stork
stork_db_password: "<strong-unique-password>"
stork_server_token: "<generated-in-Stork-Web-UI>"
```

The install workflow only needs the SSH key secret at `homelab/data/ansible`.
The configure workflow reads `stork_db_name`, `stork_db_user`, and `stork_db_password`.
The `stork_server_token` is for your separate DNS and DHCP agent workflows. Generate it in the Stork UI under **Services -> Machines -> Installing Stork Agent on a New Machine**, then save it in OpenBao. It is not a Stork server database or server.env setting.

There are deliberately no `stork_admin_username` or `stork_admin_password` fields. Stork's initial local login is `admin` / `admin`; change it in the Web UI at first login.

## Gitea Actions secrets

Configure these repository or organization secrets:

- `VAULT_ADDR`
- `VAULT_ROLE_ID`
- `VAULT_SECRET_ID`

The AppRole policy must allow reading:

- `homelab/data/ansible`
- `homelab/data/stork`

## Deployment

1. Run **Stork - Install server**.
2. Run **Stork - Configure server**.
3. Browse to `http://10.206.213.235:8080`.
4. Sign in with `admin` / `admin` and change the password when prompted.
5. Generate the Stork server token in the UI and store it as `stork_server_token` in OpenBao.
6. Run the DNS and DHCP agent workflows.

## Database behavior

The configure role uses `stork-tool db-create --db-name ... --db-user ... --db-password ...` on a fresh database. It checks whether the database already exists first, so subsequent runs do not try to recreate it. Stork automatically applies database migrations when the server starts.

If you change the database password in OpenBao after the database has already been created, update the PostgreSQL role password as well; simply changing `/etc/stork/server.env` is not sufficient.

## References

- [ISC Stork installation documentation](https://stork.readthedocs.io/en/stable/install.html)
- [ISC Stork quickstart](https://kb.isc.org/docs/stork-quickstart-guide)
