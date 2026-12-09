set shell := ["bash", "-euo", "pipefail", "-c"]

REPO_ROOT  := source_directory() + "/.."
TALOS_DIR  := source_directory()

# Generate Talos machine configuration files (offline, to talos/output/)
render:
    cd "{{TALOS_DIR}}" && topf render --output ./output

# Show pending config changes without applying (dry-run diff)
diff:
    cd "{{TALOS_DIR}}" && topf apply --dry-run

# Apply Talos config to all nodes
apply MODE="auto":
    cd "{{TALOS_DIR}}" && topf apply --mode "{{MODE}}"

# Apply Talos config to a single node (usage: just talos apply-node m900-ctrl)
apply-node NODE MODE="auto":
    cd "{{TALOS_DIR}}" && topf apply --nodes-filter "^{{NODE}}$" --mode "{{MODE}}"

# Both upgrade recipes mirror the Tuppr policy: powercycle gives Longhorn a clean
# shutdown (no Multi-Attach), and the delete fallback bypasses the instance-manager
# PDBs (ALLOWED DISRUPTIONS: 0) that otherwise block the drain.

# Upgrade Talos on all nodes to the version in talos/topf.yaml
upgrade: _talosconfig
    cd "{{TALOS_DIR}}" && TOPF_REBOOT_MODE=powercycle TOPF_DELETE_IF_EVICTION_FAILS=true topf upgrade

# Upgrade Talos on a single node (usage: just talos upgrade-node m900-ctrl)
upgrade-node NODE: _talosconfig
    cd "{{TALOS_DIR}}" && TOPF_REBOOT_MODE=powercycle TOPF_DELETE_IF_EVICTION_FAILS=true topf upgrade --nodes-filter "^{{NODE}}$"

# List all nodes and their current state (version, stage, schematic)
nodes: _talosconfig
    cd "{{TALOS_DIR}}" && topf nodes

# Regenerate kubeconfig from the live cluster
kubeconfig:
    cd "{{TALOS_DIR}}" && topf kubeconfig > "{{REPO_ROOT}}/kubeconfig"

# Regenerate talosconfig from the secrets bundle
talosconfig:
    cd "{{TALOS_DIR}}" && topf talosconfig > talosconfig.tmp && mv talosconfig.tmp talosconfig

# Run talosctl against this cluster (usage: just talos ctl -n 192.168.1.160 version)
ctl *ARGS: _talosconfig
    cd "{{TALOS_DIR}}" && TALOSCONFIG="{{TALOS_DIR}}/talosconfig" talosctl {{ARGS}}

# talosctl silently creates an empty talosconfig, or falls back to ~/.talos/config
# (another cluster, hence "certificate signed by unknown authority"). Recreate the
# file when it is missing or has no contexts. The write is atomic so a failed
# topf run can never leave an empty file behind.
[private]
_talosconfig:
    @cd "{{TALOS_DIR}}" && if ! grep -q "ca:" talosconfig 2>/dev/null; then echo "talosconfig missing or empty, regenerating"; topf talosconfig > talosconfig.tmp && mv talosconfig.tmp talosconfig; fi

# Reset all nodes back to maintenance mode (destroys cluster state)
[confirm("This will destroy your cluster and reset nodes to maintenance mode... continue?")]
reset:
    cd "{{TALOS_DIR}}" && topf reset
