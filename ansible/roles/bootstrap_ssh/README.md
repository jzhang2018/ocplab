# bootstrap_ssh

## Description

The `bootstrap_ssh` role automates the setup of passwordless SSH from the Ansible controller to remote target hosts. It ensures that:

1. The controller's SSH public key exists.
2. Remote hosts’ SSH fingerprints are preloaded into the controller’s `known_hosts`.
3. Passwordless SSH is configured for a specified target user on each remote host.
4. The role handles cases where the connection user and the target user differ, using privilege escalation (`become`) when necessary.
5. Provides a verification step to confirm SSH connectivity.

This role is particularly useful for initial bootstrapping of new hosts or establishing a secure, key-based communication channel for subsequent automation.

---

## Requirements

- Ansible 2.12 or newer.
- Python 3.x on controller and target hosts.
- SSH access from controller to target hosts using a connection user (defined as `ansible_user`) with password authentication for the first-time bootstrap.
- `openssh-server` installed on target hosts.
- The controller user running Ansible must have a valid home directory to store the SSH key (`~/.ssh`).

---

## Role Variables

| Variable | Description | Default / Notes |
|----------|-------------|----------------|
| `target_user` | The target host user to receive the controller’s SSH public key. Can be same or different from connection user. | **Required** |
| `controller_key_type` | Type of SSH key to generate on the controller. | `ed25519` |
| `controller_key_size` | Size of the key (used only for RSA). | `4096` |
| `controller_key_dir` | Path to controller user's `.ssh` directory. | `{{ lookup('env','HOME') }}/.ssh` |
| `controller_prikey_path` | Path to the controller private key. | `{{ controller_key_dir }}/id_{{ controller_key_type }}` |
| `controller_pubkey_path` | Path to the controller public key. | `{{ controller_prikey_path }}.pub` |
| `ssh_known_hosts_targets` | List of target hosts whose SSH fingerprints will be preloaded into the controller's `known_hosts`. | **Required** |

**Notes on users:**

- `ansible_user` (connection user) – must exist on target host with password authentication for bootstrap.
- `target_user` – the user whose `authorized_keys` will receive the controller public key.
- `ssh_need_become` – automatically computed by the role if `ansible_user != target_user`.

---

## Dependencies

- No external roles are required.
- Uses Ansible core modules: `file`, `stat`, `getent`, `known_hosts`, `assert`, `openssh_keypair`, `posix.authorized_key`, `ping`.

---

## Example Playbook

```yaml
# Playbook: Bootstrap passwordless SSH from controller to target hosts
- name: Preload SSH fingerprints on controller
  hosts: ansible_controller
  gather_facts: false
  vars:
    ssh_known_hosts_targets: "{{ groups['ck8s_node'] }}"
    target_user: ck8sadm
  roles:
    - role: bootstrap_ssh

- name: Configure passwordless SSH on target hosts
  hosts: ck8s_node
  gather_facts: true
  vars:
    target_user: ck8sadm
    controller_key_type: ed25519
    controller_key_size: 4096
    controller_key_dir: "{{ lookup('env','HOME') }}/.ssh"
    controller_prikey_
```

---

## Running the Playbook
```yaml
ansible-playbook -i inventory/dtlab/hosts.yml playbooks/bootstrap_ssh.yml --ask-pass
```
--ask-pass prompts for the connection user (ansible_user) password on target hosts for the first-time bootstrap


