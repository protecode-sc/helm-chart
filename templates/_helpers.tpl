{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "bdba.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "bdba.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{ define "bdba.rootURL" -}}
{{- if .Values.frontend.web.rootURL -}}
{{- printf "%s" .Values.frontend.web.rootURL -}}
{{- else -}}
{{- if .Values.ingress.enabled -}}
{{- if .Values.ingress.tls.enabled -}}
{{- printf "https://%s" .Values.ingress.host -}}
{{- else -}}
{{- printf "http://%s" .Values.ingress.host -}}
{{- end -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "bdba.postgresql.fullname" -}}
{{- printf "%s-%s" .Release.Name "postgresql" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "bdba.postgresql.passwordSecretName" -}}
    {{- if .Values.global.postgresql.existingSecret -}}
        {{- printf "%s" .Values.global.postgresql.existingSecret -}}
    {{- else -}}
        {{- printf "%s" (include "bdba.postgresql.fullname" .) -}}
    {{- end -}}
{{- end -}}

{{- define "bdba.minio.secretName" -}}
    {{- if .Values.minio.existingSecret -}}
        {{- printf "%s" .Values.minio.existingSecret -}}
    {{- else -}}
        {{- printf "%s" (include "bdba.minio.fullname" .) -}}
    {{- end -}}
{{- end -}}

{{- define "bdba.objstore.secretName" -}}
    {{- printf "bdba-objstore-secret" -}}
{{- end -}}

{{- define "bdba.s3.secretName" -}}
    {{- if .Values.s3ExistingSecret -}}
        {{- printf "%s" .Values.s3ExistingSecret -}}
    {{- else -}}
        {{- printf "%s-s3-secrets" (include "bdba.fullname" .) -}}
    {{- end -}}
{{- end -}}

{{/*
Validate object storage configuration - MinIO and VersityGW are mutually exclusive
*/}}
{{- define "bdba.objstore.validate" -}}
{{- if and .Values.minio.enabled .Values.versitygw.enabled -}}
{{- fail "ERROR: MinIO and VersityGW cannot both be enabled. They are mutually exclusive object storage solutions. Please set either minio.enabled=true OR versitygw.enabled=true, but not both." -}}
{{- end -}}
{{- end -}}

{{- define "bdba.frontend.serviceAccountName" -}}
    {{- if .Values.frontend.serviceAccount.name -}}
        {{- printf "%s" .Values.frontend.serviceAccount.name -}}
    {{- else -}}
        {{- printf "%s-manage-secrets" (include "bdba.fullname" .) -}}
    {{- end -}}
{{- end -}}

{{- define "bdba.worker.serviceAccountName" -}}
    {{- if .Values.worker.serviceAccount.name -}}
        {{- printf "%s" .Values.worker.serviceAccount.name -}}
    {{- else -}}
        {{- printf "%s-worker" (include "bdba.fullname" .) -}}
    {{- end -}}
{{- end -}}

{{- define "bdba.fluentd.serviceAccountName" -}}
    {{- if .Values.fluentd.serviceAccount.name -}}
        {{- printf "%s" .Values.fluentd.serviceAccount.name -}}
    {{- else -}}
        {{- printf "%s-fluentd" (include "bdba.fullname" .) -}}
    {{- end -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "bdba.minio.fullname" -}}
{{- printf "%s-%s" .Release.Name "minio" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "bdba.versitygw.fullname" -}}
{{- printf "%s-%s" .Release.Name "versitygw" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "bdba.fluentd.fullname" -}}
{{- printf "%s-%s" .Release.Name "fluentd" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create django secret key
*/}}
{{- define "bdba.generated.djangoSecretKey" -}}
  {{- randAlphaNum 50 -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "bdba.rabbitmq.fullname" -}}
{{- printf "%s-%s" .Release.Name "rabbitmq" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Name of the scan job queue. Workers and frontends must use the same name. RabbitMQ cannot change
the type or arguments of an existing queue, so late ack (a quorum queue) gets its own name.
*/}}
{{- define "bdba.jobqueue.name" -}}
{{- if .Values.jobQueue.name -}}
{{- .Values.jobQueue.name -}}
{{- else if .Values.jobQueue.lateAck -}}
appcheck-quorum
{{- else -}}
appcheck
{{- end -}}
{{- end -}}

{{/*
Job queue environment shared by workers and every frontend component, so that both sides declare
the queue identically. Nothing is emitted for the default (early ack) setup.
*/}}
{{- define "bdba.jobqueue.env" -}}
{{- $name := include "bdba.jobqueue.name" . }}
{{- if and .Values.jobQueue.lateAck (eq $name "appcheck") }}
{{- fail "jobQueue.lateAck needs a job queue name other than 'appcheck': an existing classic queue cannot be turned into a quorum queue. Leave jobQueue.name empty or choose a new name." }}
{{- end }}
{{- if ne $name "appcheck" }}
- name: APPCHECK_JOB_QUEUE
  value: {{ $name | quote }}
{{- end }}
{{- if .Values.jobQueue.lateAck }}
- name: LATE_ACK
  value: "true"
- name: JOB_QUEUE_QUORUM
  value: "true"
- name: JOB_QUEUE_DELIVERY_LIMIT
  value: {{ .Values.jobQueue.deliveryLimit | quote }}
{{- end }}
{{- end -}}

{{/*
The RabbitMQ management plugin is only enabled for the bundled broker when something needs it:
explicitly, or because KEDA scales on the management API.
*/}}
{{- define "bdba.rabbitmq.managementEnabled" -}}
{{- if and .Values.rabbitmq.enabled (or .Values.rabbitmq.management.enabled (and .Values.worker.keda.enabled (eq .Values.worker.keda.protocol "http"))) -}}
true
{{- end -}}
{{- end -}}

{{/* Secret with the read-only monitoring user (keys: username, password) used for the management API. */}}
{{- define "bdba.rabbitmq.monitoringSecretName" -}}
{{- if .Values.rabbitmq.enabled -}}
{{- .Values.rabbitmq.management.monitoring.existingSecret -}}
{{- else -}}
{{- required "worker.keda.http.existingSecret is required for KEDA protocol http with an external broker" .Values.worker.keda.http.existingSecret -}}
{{- end -}}
{{- end -}}

{{- define "bdba.rabbitmq.brokerUrl" -}}
{{ $rabbithost := include "bdba.rabbitmq.fullname" . }}
{{- printf "amqp://%s:%%s@%s.%s/" .Values.rabbitmq.rabbitmq.username $rabbithost .Release.Namespace }}
{{- end -}}

{{- define "bdba.rabbitmq.passwordSecretName" -}}
    {{- if .Values.rabbitmq.rabbitmq.existingPasswordSecret -}}
        {{- printf "%s" .Values.rabbitmq.rabbitmq.existingPasswordSecret -}}
    {{- else -}}
        {{- printf "%s" (include "bdba.rabbitmq.fullname" .) -}}
    {{- end -}}
{{- end -}}

{{- define "bdba.rabbitmq.erlangSecretName" -}}
    {{- if .Values.rabbitmq.rabbitmq.existingErlangSecret -}}
        {{- printf "%s" .Values.rabbitmq.rabbitmq.existingErlangSecret -}}
    {{- else -}}
        {{- printf "%s" (include "bdba.rabbitmq.fullname" .) -}}
    {{- end -}}
{{- end -}}

{{- define "bdba.configchecksum" -}}
checksum/services: {{ include (print $.Template.BasePath "/configmap-services.yaml") . | sha256sum }}
checksum/config: {{ include (print $.Template.BasePath "/configmap-user.yaml") . | sha256sum }}
checksum/secrets: {{ include (print $.Template.BasePath "/secrets-user.yaml") . | sha256sum }}
checksum/s3: {{ include (print $.Template.BasePath "/secrets-s3.yaml") . | sha256sum }}
checksum/fluentbit: {{ include (print $.Template.BasePath "/configmap-fluentbit.yaml") . | sha256sum }}
{{- end }}

{{- define "bdba.s3endpoint" -}}
  {{- if .Values.versitygw.enabled -}}
    {{ $versitygwhost := include "bdba.versitygw.fullname" . }}
    {{- printf "http://%s:%s" $versitygwhost (.Values.versitygw.service.port | toString) -}}
  {{- else if .Values.minio.enabled -}}
    {{ $miniohost := include "bdba.minio.fullname" . }}
    {{- printf "http://%s:%s" $miniohost (.Values.minio.service.port | toString) -}}
  {{- else -}}
    {{- printf "%s" .Values.s3Endpoint -}}
  {{- end -}}
{{- end -}}

{{- define "bdba.frontendenv" }}
envFrom:
  - configMapRef:
      name: {{ include "bdba.fullname" . }}-services-configmap
  - configMapRef:
      name: {{ include "bdba.fullname" . }}-user-configmap
  {{- if or
    (and .Values.frontend.email.smtpPassword (not .Values.frontend.email.existingSecret))
    (and .Values.frontend.ldap.bindPassword (not .Values.frontend.ldap.existingSecret))
    (and .Values.frontend.licensing.username .Values.frontend.licensing.password (not .Values.frontend.licensing.existingSecret))
    (and .Values.frontend.licensing.bdportal.tenantId .Values.frontend.licensing.bdportal.clientId .Values.frontend.licensing.bdportal.clientSecret (not .Values.frontend.licensing.existingSecret))
  }}
  - secretRef:
      name: {{ include "bdba.fullname" . }}-user-secrets
  {{- end }}
  {{- if and (not .Values.minio.enabled) (not .Values.versitygw.enabled) }}
  - secretRef:
      name: {{ include "bdba.s3.secretName" . }}
  {{- end }}
  - secretRef:
      {{- if .Values.frontend.web.secretKey }}
      name: {{ include "bdba.fullname" . }}-django-secrets
      {{- else }}
      name: {{ include "bdba.fullname" . }}-django-secrets-generated
      {{- end }}
  {{- if not .Values.postgresql.enabled }}
  - secretRef:
      name: {{ include "bdba.fullname" . }}-postgresql-secrets
  {{- end }}
env:
  - name: HOME
    value: "/home/appcheck"
  {{- with include "bdba.jobqueue.env" . }}{{ . | nindent 2 }}{{ end }}
  {{- if .Values.tasks.concurrency }}
  - name: FRONTEND_WORKER_CONCURRENCY
    value: {{ .Values.tasks.concurrency | quote }}
  {{- end }}
  {{- if .Values.frontend.disableEc2Metadata }}
  - name: AWS_EC2_METADATA_DISABLED
    value: {{ .Values.frontend.disableEc2Metadata | quote }}
  {{- end }}
  {{- if .Values.frontend.web.csrfTrustedOrigins }}
  - name: TRUSTED_ORIGINS
    value: {{ .Values.frontend.web.csrfTrustedOrigins }}
  {{- end }}
  {{- if .Values.frontend.web.forcedHttpsUrls }}
  - name: FORCED_HTTPS_URLS
    value: {{ .Values.frontend.web.forcedHttpsUrls | quote }}
  {{- end }}
  {{ if .Values.rabbitmq.enabled }}
  - name: BROKER_URL
    valueFrom:
      secretKeyRef:
        name: bdba-rabbitmq-broker-url
        key: host
  {{ else }}
  - name: BROKER_URL
    valueFrom:
      secretKeyRef:
        name: {{ include "bdba.fullname" . }}-rabbitmq-secrets
        key: BROKER_URL
  {{- end }}
  {{- if .Values.postgresql.enabled }}
  - name: PGPASSWORD
    valueFrom:
      secretKeyRef:
        name: {{ include "bdba.postgresql.passwordSecretName" . }}
        key: postgresql-password
  {{- end }}
  {{- if .Values.minio.enabled }}
  - name: AWS_ACCESS_KEY_ID
    valueFrom:
      secretKeyRef:
        name: {{ include "bdba.objstore.secretName" . }}
        key: accesskey
  - name: AWS_SECRET_ACCESS_KEY
    valueFrom:
      secretKeyRef:
        name: {{ include "bdba.objstore.secretName" . }}
        key: secretkey
  {{- else if .Values.versitygw.enabled }}
  - name: AWS_ACCESS_KEY_ID
    valueFrom:
      secretKeyRef:
        name: {{ include "bdba.objstore.secretName" . }}
        key: accesskey
  - name: AWS_SECRET_ACCESS_KEY
    valueFrom:
      secretKeyRef:
        name: {{ include "bdba.objstore.secretName" . }}
        key: secretkey
  {{- end }}
  {{ if .Values.brokerTls }}
  - name: BROKER_USE_SSL
    value: {{ .Values.brokerTls | quote }}
  {{- end }}
  {{- if .Values.frontend.email.existingSecret }}
  - name: EMAIL_HOST_PASSWORD
    valueFrom:
      secretKeyRef:
        name: {{ .Values.frontend.email.existingSecret }}
        key: {{ .Values.frontend.email.existingSecretKey }}
  {{- end }}
  {{- if .Values.frontend.ldap.existingSecret }}
  - name: LDAP_BIND_DN
    valueFrom:
      secretKeyRef:
        name: {{ .Values.frontend.ldap.existingSecret }}
        key: {{ .Values.frontend.ldap.existingSecretBindDNKey }}
  - name: LDAP_BIND_PASSWORD
    valueFrom:
      secretKeyRef:
        name: {{ .Values.frontend.ldap.existingSecret }}
        key: {{ .Values.frontend.ldap.existingSecretKey }}
  {{- end }}
  {{- if .Values.frontend.licensing.existingSecret }}
  - name: BDPORTAL_TENANT_ID
    valueFrom:
      secretKeyRef:
        name: {{ .Values.frontend.licensing.existingSecret }}
        key: {{ .Values.frontend.licensing.bdportal.existingSecretTenantIdKey }}
        optional: true
  - name: BDPORTAL_CLIENT_ID
    valueFrom:
      secretKeyRef:
        name: {{ .Values.frontend.licensing.existingSecret }}
        key: {{ .Values.frontend.licensing.bdportal.existingSecretClientIdKey }}
        optional: true
  - name: BDPORTAL_CLIENT_SECRET
    valueFrom:
      secretKeyRef:
        name: {{ .Values.frontend.licensing.existingSecret }}
        key: {{ .Values.frontend.licensing.bdportal.existingSecretClientSecretKey }}
        optional: true
  - name: LICENSING_USERNAME
    valueFrom:
      secretKeyRef:
        name: {{ .Values.frontend.licensing.existingSecret }}
        key: {{ .Values.frontend.licensing.existingSecretUsernameKey }}
        optional: true
  - name: LICENSING_PASSWORD
    valueFrom:
      secretKeyRef:
        name: {{ .Values.frontend.licensing.existingSecret }}
        key: {{ .Values.frontend.licensing.existingSecretPasswordKey }}
        optional: true
  {{- end }}
{{- end }}

{{- define "bdba.s3env" -}}
{{- if or (.Values.s3Endpoint) (.Values.minio.enabled) (.Values.versitygw.enabled) }}
- name: S3_ENDPOINT
  valueFrom:
    configMapKeyRef:
      name: {{ include "bdba.fullname" . }}-services-configmap
      key: S3_ENDPOINT
{{- end }}
{{- if .Values.s3Region }}
- name: S3_REGION
  valueFrom:
    configMapKeyRef:
      name: {{ include "bdba.fullname" . }}-services-configmap
      key: S3_REGION
- name: AWS_DEFAULT_REGION
  valueFrom:
    configMapKeyRef:
      name: {{ include "bdba.fullname" . }}-services-configmap
      key: S3_REGION
{{- end }}
{{- if .Values.minio.enabled }}
- name: AWS_ACCESS_KEY_ID
  valueFrom:
    secretKeyRef:
      name: {{ include "bdba.objstore.secretName" . }}
      key: accesskey
- name: AWS_SECRET_ACCESS_KEY
  valueFrom:
    secretKeyRef:
      name: {{ include "bdba.objstore.secretName" . }}
      key: secretkey
{{- else if .Values.versitygw.enabled }}
- name: AWS_ACCESS_KEY_ID
  valueFrom:
    secretKeyRef:
      name: {{ include "bdba.objstore.secretName" . }}
      key: accesskey
- name: AWS_SECRET_ACCESS_KEY
  valueFrom:
    secretKeyRef:
      name: {{ include "bdba.objstore.secretName" . }}
      key: secretkey
{{- else }}
{{- if or .Values.s3AccessKeyId .Values.s3ExistingSecret }}
- name: AWS_ACCESS_KEY_ID
  valueFrom:
    secretKeyRef:
      name: {{ include "bdba.s3.secretName" . }}
      key: AWS_ACCESS_KEY_ID
{{- end }}
{{- if or .Values.s3SecretAccessKey .Values.s3ExistingSecret }}
- name: AWS_SECRET_ACCESS_KEY
  valueFrom:
    secretKeyRef:
      name: {{ include "bdba.s3.secretName" . }}
      key: AWS_SECRET_ACCESS_KEY
{{- end }}
{{- end }}
{{- end -}}


{{- define "bdba.frontendmounts" -}}
{{- if .Values.rootCASecret }}
- name: ca-store
  mountPath: /usr/local/share/ca-certificates/appcheck/
  readOnly: true
{{- end }}
{{- if .Values.frontend.ldap.rootCASecret }}
- name: ldapca-store
  mountPath: /ldap/ssl/
  readOnly: true
{{- end }}
{{- if .Values.frontend.database.clientSecretName }}
- name: pgssl-client-store
  mountPath: /postgresql/client-cert/
  readOnly: true
{{- end }}
{{- if .Values.frontend.database.rootCASecretName }}
- name: pgssl-ca-store
  mountPath: /postgresql/ca/
  readOnly: true
{{- end }}
{{- if .Values.memcachedClientSecretName }}
- name: memcached-client-store
  mountPath: /memcached/client-cert/
  readOnly: true
{{- end }}
{{- if .Values.memcachedRootCASecretName }}
- name: memcached-ca-store
  mountPath: /memcached/ca/
  readOnly: true
{{- end }}
{{- if .Values.brokerClientSecretName }}
- name: rabbitmq-client-store
  mountPath: /rabbitmq/client-cert/
  readOnly: true
{{- end }}
{{- if .Values.brokerRootCASecretName }}
- name: rabbitmq-ca-store
  mountPath: /rabbitmq/ca/
  readOnly: true
{{- end }}
- name: tmpdir
  mountPath: /tmp
- name: home
  mountPath: /home/appcheck
{{- end -}}

{{- define "bdba.frontendvolumes" -}}
{{- if .Values.rootCASecret }}
- name: ca-store
  secret:
    secretName: {{ .Values.rootCASecret }}
{{- end }}
{{- if .Values.frontend.ldap.rootCASecret }}
- name: ldapca-store
  secret:
    secretName: {{ .Values.frontend.ldap.rootCASecret }}
{{- end }}
{{- if .Values.frontend.database.clientSecretName }}
- name: pgssl-client-store
  secret:
    secretName: {{ .Values.frontend.database.clientSecretName }}
    defaultMode: 0640
{{- end }}
{{- if .Values.frontend.database.rootCASecretName }}
- name: pgssl-ca-store
  secret:
    secretName: {{ .Values.frontend.database.rootCASecretName }}
{{- end }}
{{- if .Values.memcachedRootCASecretName }}
- name: memcached-ca-store
  secret:
    secretName: {{ .Values.memcachedRootCASecretName }}
{{- end }}
{{- if .Values.memcachedClientSecretName }}
- name: memcached-client-store
  secret:
    secretName: {{ .Values.memcachedClientSecretName }}
    defaultMode: 0640
{{- end }}
{{- if .Values.brokerRootCASecretName }}
- name: rabbitmq-ca-store
  secret:
    secretName: {{ .Values.brokerRootCASecretName }}
{{- end }}
{{- if .Values.brokerClientSecretName }}
- name: rabbitmq-client-store
  secret:
    secretName: {{ .Values.brokerClientSecretName }}
    defaultMode: 0640
{{- end }}
- name: tmpdir
  emptyDir: {}
- name: home
  emptyDir: {}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "bdba.memcached.fullname" -}}
{{- printf "%s-%s" .Release.Name "memcached" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "bdba.webapp.fullname" -}}
{{- printf "%s-%s" .Release.Name "webapp" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "bdba.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create release name and version as used by the chart label.
*/}}
{{- define "bdba.releaseversion" -}}
{{ $fullname := include "bdba.fullname" . }}
{{- printf "%s-%s" $fullname .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define "bdba.labels" -}}
app.kubernetes.io/name: {{ include "bdba.name" . }}
helm.sh/chart: {{ include "bdba.chart" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}
