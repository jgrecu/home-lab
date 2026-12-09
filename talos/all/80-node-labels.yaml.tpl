{{- if .Node.Data.mediaNode }}
apiVersion: v1alpha1
kind: KubeNodeConfig
labels:
  media-node: "true"
{{- end }}
