locals {
  database_settings_manifest_filename    = abspath(pathexpand("../etc/database-settings.yaml"))
  database_credentials_manifest_filename = abspath(pathexpand("../etc/database-credentials.yaml"))
  database_manifest_filename             = abspath(pathexpand("../etc/database.yaml"))
}

resource "local_file" "phonebook_database_settings_manifest" {
  filename = local.database_settings_manifest_filename
  content  = <<-EOT
apiVersion: v1
kind: ConfigMap
metadata:
  name: database-settings
  namespace: ${local.build.name}
data:
  DB_HOST: ${local.secrets.app.database.host}.${local.build.name}.svc.cluster.local
  DB_NAME: ${local.secrets.app.database.name}
EOT
}

resource "local_sensitive_file" "phonebook_database_credentials_manifest" {
  filename = local.database_credentials_manifest_filename
  content  = <<EOT
apiVersion: v1
kind: Secret
metadata:
  name: database-credentials
  namespace: ${local.build.name}
type: Opaque
stringData:
  DB_USER: ${local.secrets.app.database.user}
  DB_PASSWORD: ${local.secrets.app.database.password}
EOT
}

resource "local_file" "phonebook_database_manifest" {
  filename = local.database_manifest_filename
  content  = <<-EOT
apiVersion: apps/v1
kind: Deployment
metadata:
  name: database
  namespace: ${local.build.name}
spec:
  replicas: 1
  selector:
    matchLabels:
      app: database
  template:
    metadata:
      labels:
        app: database
    spec:
      containers:
        - name: database
          imagePullPolicy: Always
          image: mongo:7.0
          env:
          - name: MONGO_INITDB_ROOT_USERNAME
            valueFrom:
              secretKeyRef:
                name: database-credentials
                key: DB_USER
          - name: MONGO_INITDB_ROOT_PASSWORD
            valueFrom:
              secretKeyRef:
                name: database-credentials
                key: DB_PASSWORD
          ports:
            - name: tcp
              containerPort: 27017
              protocol: TCP
---
apiVersion: v1
kind: Service
metadata:
  name: database
  namespace: ${local.build.name}
spec:
  type: ClusterIP
  selector:
    app: database
  ports:
    - name: tcp
      port: 27017
      targetPort: 27017
      protocol: TCP
---
apiVersion: batch/v1
kind: CronJob
metadata:
  name: database-backup
  namespace: ${local.build.name}
spec:
  schedule: "0 * * * *"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 1
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: database-backup
            image: ghcr.io/fvilarinho/mongodb-backup:1.0.0
            imagePullPolicy: Always
            env:
            - name: AWS_ACCESS_KEY_ID
              value: "${linode_object_storage_key.phonebook.access_key}"
            - name: AWS_SECRET_ACCESS_KEY
              value: "${linode_object_storage_key.phonebook.secret_key}"
            - name: STORAGE_BUCKET
              value: "${local.build.name}" 
            - name: STORAGE_ENDPOINT_URL
              value: "${linode_object_storage_bucket.phonebook.s3_endpoint}"
            - name: DB_HOST
              valueFrom:
                configMapKeyRef:
                  name: database-settings
                  key: DB_HOST
            - name: DB_NAME
              valueFrom:
                configMapKeyRef:
                  name: database-settings
                  key: DB_NAME
            - name: DB_USER
              valueFrom:
                secretKeyRef:
                  name: database-credentials
                  key: DB_USER
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: database-credentials
                  key: DB_PASSWORD
EOT

  depends_on = [
    linode_object_storage_bucket.phonebook,
    linode_object_storage_key.phonebook,
    local_file.phonebook_database_settings_manifest,
    local_sensitive_file.phonebook_database_credentials_manifest
  ]
}


