{{- define "roboshop.namespace" -}}
{{- default "roboshop" .Values.namespace -}}
{{- end -}}

{{- define "roboshop.standard" -}}
{{- $name := .name -}}
{{- $c := .config -}}
{{- $ns := .ns -}}
{{- if $c.configMap }}
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ $name }}-config
  namespace: {{ $ns }}
data:
{{ toYaml $c.env | indent 2 }}
---
{{- end }}
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ $name }}
  namespace: {{ $ns }}
  labels:
    app: {{ $name }}
spec:
  replicas: {{ $c.replicaCount }}
  selector:
    matchLabels:
      app: {{ $name }}
  template:
    metadata:
      labels:
        app: {{ $name }}
    spec:
{{- if $c.initContainers }}
      initContainers:
{{- range $c.initContainers }}
        - name: {{ .name }}
          image: {{ .image }}
          command:
{{ toYaml .command | indent 12 }}
{{- end }}
{{- end }}
      containers:
        - name: {{ $name }}
          image: "{{ $c.image.repository }}:{{ $c.image.tag }}"
{{- with $c.image.pullPolicy }}
          imagePullPolicy: {{ . }}
{{- end }}
          ports:
            - containerPort: {{ $c.service.port }}
              name: {{ $c.service.portName | default "http" }}
{{- if $c.configMap }}
          envFrom:
            - configMapRef:
                name: {{ $name }}-config
{{- end }}
          readinessProbe:
{{ toYaml $c.readinessProbe | indent 12 }}
          livenessProbe:
{{ toYaml $c.livenessProbe | indent 12 }}
          resources:
{{ toYaml $c.resources | indent 12 }}
---
apiVersion: v1
kind: Service
metadata:
  name: {{ $name }}
  namespace: {{ $ns }}
  labels:
    app: {{ $name }}
spec:
{{- with $c.service.type }}
  type: {{ . }}
{{- end }}
  selector:
    app: {{ $name }}
  ports:
    - name: {{ $c.service.portName | default "http" }}
      port: {{ $c.service.port }}
      targetPort: {{ $c.service.portName | default "http" }}
{{- end -}}
