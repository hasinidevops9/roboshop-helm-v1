{{- define "app.name" -}}
{{- .Values.name | default .Release.Name -}}
{{- end }}

{{- define "app.selectorLabels" -}}
app: {{ include "app.name" . }}
{{- end }}

{{- define "app.labels" -}}
app: {{ include "app.name" . }}
app.kubernetes.io/name: {{ include "app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/part-of: {{ .Values.partOf | default "roboshop" }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
{{- end }}

{{- define "app.image" -}}
{{- $tag := required (printf "%s: image.tag is required" (include "app.name" .)) .Values.image.tag -}}
{{- if .Values.image.repository -}}
{{- printf "%s:%s" .Values.image.repository $tag -}}
{{- else -}}
{{- $registry := required "imageRegistry is required (set it in env-<env>/common.yaml)" .Values.imageRegistry -}}
{{- $imageName := required (printf "%s: image.name is required when image.repository is unset" (include "app.name" .)) .Values.image.name -}}
{{- printf "%s/%s:%s" $registry $imageName $tag -}}
{{- end -}}
{{- end }}
