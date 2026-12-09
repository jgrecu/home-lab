# machine.kubelet stays in v1alpha1: Talos 1.14 has no document equivalent for
# kubelet extraMounts (needed for Longhorn, see 51-longhorn.yaml), and the two
# forms are mutually exclusive. The auto-generated KubeletConfig is therefore
# deleted and its image / seccomp settings are carried over here.
machine:
  kubelet:
    image: ghcr.io/siderolabs/kubelet:{{ .KubernetesVersion }}
    defaultRuntimeSeccompProfileEnabled: true
    extraArgs:
      allowed-unsafe-sysctls: "net.ipv4.conf.all.src_valid_mark,net.ipv4.ip_forward"
    extraConfig:
      serializeImagePulls: false
---
apiVersion: v1alpha1
kind: KubeletConfig
$patch: delete
---
apiVersion: v1alpha1
kind: KubeNodeConfig
nodeIP:
  validSubnets:
    - 192.168.1.0/24
