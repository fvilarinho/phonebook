#!/bin/bash

# Check the dependencies of this script.
function checkDependencies() {
  if [ ! -e "$DOCKER_CMD" ]; then
    echo "docker is not installed! Please install it first to continue!"

    exit 1
  fi

  if [ ! -e "$OPENSSL_CMD" ]; then
    echo "openssl is not installed! Please install it first to continue!"

    exit 1
  fi

  if [ ! -e "$HTPASSWD_CMD" ]; then
    echo "openssl is not installed! Please install it first to continue!"

    exit 1
  fi
}

# Prepares the environment to execute this script.
function prepareToExecute() {
  source functions.sh

  showBanner
}

# Creates the credentials of the UI.
function generateCredentials() {
  if [ -n "$FRONTEND_USER" ] && [ -n "$FRONTEND_PASSWORD" ]; then
    CREDENTIALS_FILENAME=etc/.htpasswd

    if [ ! -e "$CREDENTIALS_FILENAME" ]; then
      echo "Generating frontend credentials..."

      $HTPASSWD_CMD -cbB etc/.htpasswd "$FRONTEND_USER" "$FRONTEND_PASSWORD" || exit 1
    fi
  fi
}

# Creates the TLS certificate for the UI.
function generateCertificate() {
  mkdir -p etc/tls/certs \
           etc/tls/private

  CERTIFICATE_FILENAME=etc/tls/certs/selfsigned_cert.pem
  CERTIFICATE_KEY_FILENAME=etc/tls/private/selfsigned_cert.key

  if [ ! -e "$CERTIFICATE_FILENAME" ] || [ ! -e "$CERTIFICATE_KEY_FILENAME" ]; then
    echo "Generating frontend TLS certificate..."

    $OPENSSL_CMD req -x509 \
                  -newkey rsa:4096 \
                  -keyout $CERTIFICATE_KEY_FILENAME \
                  -out $CERTIFICATE_FILENAME \
                  -days 365 \
                  -nodes \
                  -subj "/CN=$BUILD_NAME.$FRONTEND_DOMAIN" || exit 1
  fi
}

# Starts the stack locally.
function start() {
  $DOCKER_CMD compose up -d $1
}

# Main function.
function main() {
  prepareToExecute
  checkDependencies
  generateCertificate
  generateCredentials
  start $1
}

main $1