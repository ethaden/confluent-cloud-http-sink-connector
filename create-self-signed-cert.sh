#!/bin/bash

if [ -z "$1" ]; then
echo "Usage: $0 <hostname>"
exit 1
fi

# Make a directory and change into it
mkdir -p ssl/
cd ssl/

# Generate CA Private Key
openssl genrsa -out ca-key.pem 2048

# Create Self-Signed CA Certificate
openssl req -new -x509 -key ca-key.pem -out ca-cert.pem -days 365 \
  -subj "/C=DE/L=Hamburg/O=Test/OU=Test/CN=Test CA"

# Generate a config file for the server cert to allow for SAN
cat <<EOF > san.cnf 
[ req ]
distinguished_name = req_distinguished_name
req_extensions = v3_req
prompt = no

[ req_distinguished_name ]
C = DE
L = Hamburg
O = Test
OU = Test
CN = $1

[ v3_req ]
subjectAltName = @alt_names

[ alt_names ]
DNS.1 = $1
EOF

# Generate Server Private Key
openssl genrsa -out server-key.pem 2048

# Create Server Certificate Signing Request
openssl req -new -key server-key.pem -out server.csr -config san.cnf

# Sign Server Certificate with CA
openssl x509 -req -in server.csr -CA ca-cert.pem -CAkey ca-key.pem \
  -CAcreateserial -out server-cert.pem -days 365 \
  -extfile san.cnf -extensions v3_req

# Create Server PKCS12 Keystore
openssl pkcs12 -export -out server-keystore.p12 \
  -inkey server-key.pem -in server-cert.pem -CAfile ca-cert.pem \
  -chain -passout pass:changeit

# Create Client PKCS12 Truststore**
keytool -import -alias ca -file ca-cert.pem -storetype PKCS12 \
  -keystore client-truststore.p12 -storepass changeit -noprompt

base64 -i client-truststore.p12 | tr -d '\n' > client-truststore-base64.txt

