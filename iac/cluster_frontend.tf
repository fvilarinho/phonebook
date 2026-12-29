locals {
  frontend_settings_filename        = abspath(pathexpand("../etc/nginx.conf"))
  frontend_credentials_filename     = abspath(pathexpand("../etc/.htpasswd"))
  frontend_certificate_filename     = abspath(pathexpand("../etc/tls/certs/cert.pem"))
  frontend_certificate_key_filename = abspath(pathexpand("../etc/tls/private/cert.key"))
}

locals {
  frontend_assets_manifest_filename   = abspath(pathexpand("../etc/frontend-assets.yaml"))
  frontend_settings_manifest_filename = abspath(pathexpand("../etc/frontend-settings.yaml"))
  frontend_manifest_filename          = abspath(pathexpand("../etc/frontend.yaml"))
}

resource "local_file" "phonebook_frontend_assets_manifest" {
  filename = local.frontend_assets_manifest_filename
  content  = <<EOT
apiVersion: v1
kind: ConfigMap
metadata:
  name: frontend-assets
  namespace: ${local.build.name}
  
binaryData:
  logo.png: |
      ${indent(6, filebase64(abspath(pathexpand("../src/main/static/images/logo.png"))))}
  bootstrap.min.css: |
      ${indent(6, filebase64(abspath(pathexpand("../src/main/static/css/bootstrap.min.css"))))}
  bootstrap.bundle.min.js: |
      ${indent(6, filebase64(abspath(pathexpand("../src/main/static/js/bootstrap.bundle.min.js"))))}
  jquery.inputmask.min.js: |
      ${indent(6, filebase64(abspath(pathexpand("../src/main/static/js/jquery.inputmask.min.js"))))}
  jquery.min.js: |
      ${indent(6, filebase64(abspath(pathexpand("../src/main/static/js/jquery.min.js"))))}
EOT
}

resource "local_sensitive_file" "phonebook_frontend_settings_manifest" {
  filename = local.frontend_settings_manifest_filename
  content  = <<-EOT
apiVersion: v1
kind: ConfigMap
metadata:
  name: frontend-settings
  namespace: ${local.build.name}
binaryData:
  default.conf.template: |
      ${indent(6, filebase64(local.frontend_settings_filename))}
  .htpasswd: |
      ${indent(6, base64encode(local_sensitive_file.phonebook_frontend_credentials.content))}
  cert.pem: |
      ${indent(6, base64encode(local_sensitive_file.phonebook_frontend_certificate.content))}
  cert.key: |
      ${indent(6, base64encode(local_sensitive_file.phonebook_frontend_certificate_key.content))}
EOT

  depends_on = [
    local_sensitive_file.phonebook_frontend_credentials,
    local_sensitive_file.phonebook_frontend_certificate,
    local_sensitive_file.phonebook_frontend_certificate_key,
  ]
}

resource "local_file" "phonebook_frontend_manifest" {
  filename = local.frontend_manifest_filename
  content  = <<-EOT
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: frontend
  namespace: ${local.build.name}
spec:
  selector:
    matchLabels:
      app: frontend
  template:
    metadata:
      labels:
        app: frontend
    spec:
      containers:
        - name: frontend
          imagePullPolicy: Always
          image: nginx:1.29.3
          env:
            - name: FRONTEND_HOST
              value: ${local.secrets.app.frontend.host}
            - name: FRONTEND_DOMAIN
              value: ${local.secrets.acme.domain}
            - name: BACKEND_HOST
              value: ${local.secrets.app.backend.host}.${local.build.name}.svc.cluster.local
          volumeMounts:
            - name: frontend-assets
              mountPath: /var/www/static/images/logo.png
              subPath: logo.png
            - name: frontend-assets
              mountPath: /var/www/static/css/bootstrap.min.css
              subPath: bootstrap.min.css
            - name: frontend-assets
              mountPath: /var/www/static/js/bootstrap.bundle.min.js
              subPath: bootstrap.bundle.min.js
            - name: frontend-assets
              mountPath: /var/www/static/js/jquery.inputmask.min.js
              subPath: jquery.inputmask.min.js
            - name: frontend-assets
              mountPath: /var/www/static/js/jquery.min.js
              subPath: jquery.min.js
            - name: frontend-settings
              mountPath: /etc/nginx/templates/default.conf.template
              subPath: default.conf.template
            - name: frontend-settings
              mountPath: /etc/nginx/conf.d/.htpasswd
              subPath: .htpasswd
            - name: frontend-settings
              mountPath: /etc/tls/certs/cert.pem
              subPath: cert.pem
            - name: frontend-settings
              mountPath: /etc/tls/private/cert.key
              subPath: cert.key
          ports:
            - name: http
              containerPort: 80
              protocol: TCP
            - name: https
              containerPort: 443
              protocol: TCP
      volumes:
        - name: frontend-assets
          configMap:
            name: frontend-assets
        - name: frontend-settings
          configMap:
            name: frontend-settings
---
apiVersion: v1
kind: Service
metadata:
  name: frontend
  namespace: ${local.build.name}
spec:
  type: ClusterIP
  selector:
    app: frontend
  ports:
    - name: http
      port: 80
      targetPort: 80
      protocol: TCP
    - name: https
      port: 443
      targetPort: 443
      protocol: TCP
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: ingress
  namespace: ${local.build.name}
spec:
  ingressClassName: traefik
  rules:
    - host: ${local.secrets.app.frontend.host}.${local.secrets.acme.domain}
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: frontend
                port:
                  name: http
EOT

  depends_on = [
    local_file.phonebook_frontend_assets_manifest,
    local_sensitive_file.phonebook_frontend_settings_manifest
  ]
}
