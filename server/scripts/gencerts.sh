#!/usr/bin/env bash
set -euo pipefail
mkdir -p server/certs
cd server/certs

# Кореневий сертифікат (CA)
openssl genrsa -out ca.key 4096
openssl req -x509 -new -nodes -key ca.key -sha256 -days 3650 -subj "/CN=DemoCA" -out ca.crt \
  -extensions v3_ca -config <(cat <<'EOF'
[req]
distinguished_name=req_distinguished_name
[req_distinguished_name]
[v3_ca]
basicConstraints=critical,CA:TRUE
keyUsage=critical,keyCertSign,cRLSign
subjectKeyIdentifier=hash
authorityKeyIdentifier=keyid:always,issuer
EOF
)

# Серверний сертифікат, підписаний CA
openssl genrsa -out server.key 2048
openssl req -new -key server.key -subj "/CN=localhost" -out server.csr
openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out server.crt -days 825 -sha256 \
  -extfile <(cat <<'EOF'
subjectAltName=DNS:localhost,IP:127.0.0.1
basicConstraints=CA:FALSE
keyUsage=critical,digitalSignature,keyEncipherment
extendedKeyUsage=serverAuth
subjectKeyIdentifier=hash
authorityKeyIdentifier=keyid:always,issuer
EOF
)

echo "Certificates generated in server/certs"
