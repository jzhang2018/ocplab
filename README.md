# Run in python virtual environment (alias: py312)

# install collections under Python virtual environment
<!-- ansible-galaxy collection install -r requirements.yml --ignore-certs  -->
<!-- ansible-galaxy collection install -r requirements.yml -p ~/.ansible/collections --force --ignore-certs -->
ansible-galaxy collection install -r requirements.yml -p ~/venvs/py312/lib64/python3.12/site-packages/ansible_collections --force --ignore-certs

# setup provisioner under ansible directory
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/provisioner.yml

# Bare-Metal Out of Band tests
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/baremetal_oob.yml --vault-id dtlab@~/.vp

# Test Create VM on VMWaaS
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/create_vm.yml

# Enrionment Infrastructure Verification
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/env_infra.yml

# Special set up in user's shell profile
vi ~/.bashrc
add:
alias py312='source ~/venvs/py312/bin/activate'

# $ANSIBLE_COLLECTIONS_PATHS should match the -p path that passed to ansible-galaxy collection install.
((py312) ) [iacadm@ocp-provisioner ansible]$ echo $ANSIBLE_COLLECTIONS_PATHS
/home/iacadm/venvs/py312/lib64/python3.12/site-packages/ansible_collections

# Setup Ansible Controller
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/ansible_controller.yml

# Bootstrap Passwordless SSH (first time)
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/bootstrap_ssh.yml --ask-pass