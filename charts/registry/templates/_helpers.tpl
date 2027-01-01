{{- define "registry.fullname" -}}
{{- if regexMatch "^[0-9]" .Release.Name -}}
{{- printf "%s-%s" .Chart.Name .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else if contains .Chart.Name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "registry.selectorLabels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name | quote }}
{{- end -}}

{{- define "registry.labels" -}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version }}
{{ include "registry.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{- define "registry.s3" -}}
{{- eq (dig "storage" "driver" "filesystem" .Values.config) "s3" -}}
{{- end -}}

{{- define "registry.serviceAccount" -}}
{{- if .Values.serviceAccount.create -}}
{{- .Values.serviceAccount.name | default (include "registry.fullname" .) -}}
{{- else -}}
{{- .Values.serviceAccount.name | default "default" -}}
{{- end -}}
{{- end -}}

{{- define "registry.s3Secret" -}}
{{- .Values.s3.existingSecret | default (include "registry.fullname" .) -}}
{{- end -}}

{{- define "registry.backup" -}}
{{- ne (dig "backup" "s3" "bucket" "" .Values.config) "" -}}
{{- end -}}

{{- define "registry.backupSecret" -}}
{{- .Values.backup.existingSecret | default (printf "%s-backup" (include "registry.fullname" .)) -}}
{{- end -}}

{{- define "registry.host" -}}
{{- if .Values.route.enabled -}}
{{- if or .Values.route.host .Values.route.extraHosts -}}
{{- fail "route.hosts replaces route.host and route.extraHosts" -}}
{{- end -}}
{{- first (required "route.hosts is required when route.enabled is true" .Values.route.hosts) -}}
{{- else if .Values.ingress.enabled -}}
{{- .Values.ingress.host -}}
{{- end -}}
{{- end -}}

{{- define "registry.config" -}}
{{- $cfg := deepCopy .Values.config -}}
{{- $server := get $cfg "server" | default (dict) -}}
{{- $host := include "registry.host" . -}}
{{- if and $host (not (get $server "hosts")) -}}
{{- $_ := set $server "hosts" (ternary .Values.route.hosts (list $host) .Values.route.enabled) -}}
{{- $_ := set $cfg "server" $server -}}
{{- end -}}
{{- toYaml $cfg -}}
{{- end -}}
