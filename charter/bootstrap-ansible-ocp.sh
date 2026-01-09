
#!/usr/bin/env bash
set -euo pipefail

# ------------------------------------------------------------------------------
# Bootstrap Ansible + Kubernetes/OpenShift prerequisites using uv
# Creates a venv, installs packages, collections, and runs a smoke test
# Usage:
#   ./bootstrap-ansible-ocp.sh ~/kubeconfig.yaml
# ------------------------------------------------------------------------------

KUBECONFIG_PATH="${1:-}"
WORKDIR="${WORKDIR:-$PWD}"
VENV_DIR="${VENV_DIR:-$WORKDIR/.venv}"

if [[ -z "${KUBECONFIG_PATH}" ]]; then
  echo "ERROR: Provide kubeconfig path as the first argument."
  echo "Example: ./bootstrap-ansible-ocp.sh ~/kubeconfig.yaml"
  exit 1
fi

if [[ ! -f "${KUBECONFIG_PATH}" ]]; then
  echo "ERROR: kubeconfig not found at: ${KUBECONFIG_PATH}"
  exit 1
fi

echo "==> Workdir: ${WORKDIR}"
mkdir -p "${WORKDIR}"
cd "${WORKDIR}"

# ------------------------------------------------------------------------------
# 1) Install uv if missing
# ------------------------------------------------------------------------------
if ! command -v uv >/dev/null 2>&1; then
  echo "==> Installing uv..."
  # Official installer: https://astral.sh/uv
  curl -LsSf https://astral.sh/uv/install.sh | sh
  # Make sure uv is on PATH for this session if installer adds to ~/.local/bin
  export PATH="${HOME}/.local/bin:${PATH}"
fi

echo "==> uv version:"
uv --version || { echo "uv not found on PATH after install"; exit 1; }

# ------------------------------------------------------------------------------
# 2) Create and activate venv
# ------------------------------------------------------------------------------
echo "==> Creating venv at ${VENV_DIR}"
uv venv "${VENV_DIR}" --clear

# shellcheck disable=SC1090
source "${VENV_DIR}/bin/activate"

# ------------------------------------------------------------------------------
# 3) Install Ansible + Python prerequisites
# ------------------------------------------------------------------------------
echo "==> Installing Python packages with uv (ansible>=9, kubernetes, openshift, etc.)"
uv pip install \
  "ansible>=9" \
  kubernetes \
  openshift \
  requests \
  pyyaml \
  jinja2 \
  cryptography

echo "==> ansible --version"
ansible --version

# Verify python clients are importable
python - <<'PY'
import kubernetes, openshift
print("kubernetes:", getattr(kubernetes, "__version__", "installed"))
print("openshift:", getattr(openshift, "__version__", "installed"))
PY

# ------------------------------------------------------------------------------
# 4) Install Ansible collections
# ------------------------------------------------------------------------------
echo "==> Installing Ansible collections (kubernetes.core, community.general)"
ansible-galaxy collection install kubernetes.core
ansible-galaxy collection install community.general

echo "==> Collections installed:"
ansible-galaxy collection list

# ------------------------------------------------------------------------------
# 5) Create smoke test playbook to list VMs (KubeVirt VirtualMachines)
# ------------------------------------------------------------------------------
PLAYBOOK_FILE="${WORKDIR}/namespaces_vms.yaml"
echo "==> Writing smoke test playbook to ${PLAYBOOK_FILE}"

cat > "${PLAYBOOK_FILE}" <<'YAML'
---
- name: List KubeVirt VirtualMachines from OpenShift
  hosts: localhost
  gather_facts: false
  tasks:
    - name: Get VirtualMachines across all namespaces
      kubernetes.core.k8s_info:
        kubeconfig: "{{ lookup('env', 'KUBECONFIG') | default(kubeconfig_path, true) }}"
        api_version: kubevirt.io/v1
        kind: VirtualMachine
      vars:
        kubeconfig_path: "{{ kubeconfig_path | default('~/kubeconfig.yaml') }}"
      register: vms

    - name: Show VM names (concise loop label)
      ansible.builtin.debug:
        msg: "{{ item.metadata.namespace }} / {{ item.metadata.name }}"
      loop: "{{ vms.resources | default([]) }}"
      loop_control:
        label: "{{ item.metadata.namespace }} / {{ item.metadata.name }}"
YAML

# ------------------------------------------------------------------------------
# 6) Run smoke test
# ------------------------------------------------------------------------------
echo "==> Running smoke test to list KubeVirt VirtualMachines..."
export KUBECONFIG="${KUBECONFIG_PATH}"
ansible-playbook "${PLAYBOOK_FILE}" -e "kubeconfig_path=${KUBECONFIG_PATH}"

echo "==> Done."
``
ALINE="alias venv='source .venv/bin/activate'"
CONF_FILE="$([ -n "${ZSH_VERSION-}" ] && printf %s ~/.zshrc || printf %s ~/.bashrc)"
grep -qxF "$ALINE" "$CONF_FILE" || { tail -c1 "$CONF_FILE" | read -r _ || echo >> "$CONF_FILE"; echo "$ALINE" >> "$CONF_FILE"; }
. "$CONF_FILE"

echo "To activate your environment, without rerunning this script, run:"
echo "bash" then press Enter -- only first time to establish alias.
echo "venv" then press Enter
