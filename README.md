# Run in python virtual environment (alias: py312)

# install collections under ansible directory
<!-- ansible-galaxy collection install -r requirements.yml --ignore-certs  -->
ansible-galaxy collection install -r requirements.yml -p ~/.ansible/collections --force --ignore-certs

# setup provisioner under ansible directory
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/provisioner.yml

# install artifactory under ansible directory
# ansible-playbook -i inventory/dtlab/hosts.yml playbooks/install-artifactory.yml

# Bare-Metal Out of Band tests
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/baremetal_oob.yml --vault-id dtlab@~/.vp

# Test Create VM on VMWaaS
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/create_vm.yml

# Enrionment Infrastructure Verification
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/env_infra.yml