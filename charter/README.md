Copy the kubeconfig by clicking "Download kubeconfig" on this page:

https://console-openshift-console.apps.oc-bmclu.gslabs.lab.emc.com/multicloud/infrastructure/clusters/details/oc-bmclu2/oc-bmclu2/overview

Save kubeconfig to ~/kubeconfig.yaml on your linux machine.

Run the following to install uv and prereqs for running Ansible + OpenShift:
```bash
./bootstrap-ansible-ocp.sh ~/kubeconfig.yaml
```

If that does not execute, first run 
```bash
chmod +x bootstrap-ansible-ocp.sh
```
then run
```bash
./bootstrap-ansible-ocp.sh ~/kubeconfig.yaml
```