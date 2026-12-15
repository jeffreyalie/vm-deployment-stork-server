# Makefile for Stork server deployment

ANSIBLE_PLAYBOOKS = ansible/playbooks
ANSIBLE_INVENTORY = ansible/inventory/inventory.yml

.PHONY: install configure

install:
	@echo "Running Stork installation playbook..."
	ansible-playbook $(ANSIBLE_PLAYBOOKS)/install_stork.yml -i $(ANSIBLE_INVENTORY)

configure:
	@echo "Running Stork configuration playbook..."
	ansible-playbook $(ANSIBLE_PLAYBOOKS)/configure_stork.yml -i $(ANSIBLE_INVENTORY)

lint:
	@echo "Linting Ansible playbooks..."
	ansible-lint $(ANSIBLE_PLAYBOOKS)/*.yml

syntax-check:
	@echo "Checking Ansible playbook syntax..."
	ansible-playbook $(ANSIBLE_PLAYBOOKS)/install_stork.yml --syntax-check
	ansible-playbook $(ANSIBLE_PLAYBOOKS)/configure_stork.yml --syntax-check

help:
	@echo "Available commands:"
	@echo "  make install     - Run Stork installation playbook"
	@echo "  make configure   - Run Stork configuration playbook"
	@echo "  make lint        - Lint Ansible playbooks"
	@echo "  make syntax-check - Check Ansible playbook syntax"