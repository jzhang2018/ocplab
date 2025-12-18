# Run in python virtual environment (alias: py312)

# install collections under ansible directory
ansible-galaxy collection install -r requirements.yml --ignore-certs

# install pre-requisites under ansible directory
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/install-pre-req.yml

# install artifactory under ansible directory
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/install-artifactory.yml