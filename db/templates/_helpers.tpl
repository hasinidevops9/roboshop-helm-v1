{{- define "app.selectorLabels" -}}
app: {{ .name }}
{{- end }}

{{- define "app.labels" -}}
app: {{ .name }}
app.kubernetes.io/name: {{ .name }}
app.kubernetes.io/instance: {{ .context.Release.Name }}
app.kubernetes.io/part-of: {{ .context.Values.partOf | default "roboshop" }}
app.kubernetes.io/managed-by: {{ .context.Release.Service }}
helm.sh/chart: {{ .context.Chart.Name }}-{{ .context.Chart.Version | replace "+" "_" }}
{{- end }}

{{- define "app.image" -}}
{{- $tag := required (printf "%s: image.tag is required" .name) .image.tag -}}
{{- if .image.repository -}}
{{- printf "%s:%s" .image.repository $tag -}}
{{- else -}}
{{- $registry := required "imageRegistry is required (set it in env-<env>/common.yaml)" .context.Values.imageRegistry -}}
{{- $imageName := required (printf "%s: image.name is required when image.repository is unset" .name) .image.name -}}
{{- printf "%s/%s:%s" $registry $imageName $tag -}}
{{- end -}}
{{- end }}
