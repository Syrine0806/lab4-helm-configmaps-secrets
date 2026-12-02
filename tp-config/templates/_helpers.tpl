{{/*
Expand the name of the chart.
*/}}
{{- define "tp-config.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "tp-config.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "tp-config.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "tp-config.labels" -}}
helm.sh/chart: {{ include "tp-config.chart" . }}
{{ include "tp-config.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "tp-config.selectorLabels" -}}
app.kubernetes.io/name: {{ include "tp-config.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Name of the ConfigMap / Secret (kept as <release>-config / <release>-secret)
*/}}
{{- define "tp-config.configMapName" -}}
{{- printf "%s-config" (include "tp-config.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "tp-config.secretName" -}}
{{- printf "%s-secret" (include "tp-config.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Checksum annotations: any change to the ConfigMap or Secret changes the pod
template, so Deployments are rolled out automatically on "helm upgrade".
*/}}
{{- define "tp-config.checksumAnnotations" -}}
checksum/config: {{ include (print .Template.BasePath "/configmap.yaml") . | sha256sum }}
checksum/secret: {{ include (print .Template.BasePath "/secret.yaml") . | sha256sum }}
{{- end }}

{{/*
Container image reference
*/}}
{{- define "tp-config.image" -}}
{{- printf "%s:%s" .Values.image.repository .Values.image.tag }}
{{- end }}
