#!/usr/bin/env bash
# Generate and validate local PKI and credentials; source after environment.sh.

# Check an existing private file without exposing its contents.
# Input: absolute filename. Reject links, foreign ownership and broad permissions.
pki_private_file() {
  [[ -f $1 && ! -L $1 && -O $1 && $(stat -c '%a' -- "$1") == 600 ]]
}

# Validate certificate/key correspondence using public key digests.
# Inputs: certificate and private key filenames.
pki_match() {
  local cert_key private_key
  pki_private_file "$2" || return 1
  cert_key=$(openssl x509 -in "$1" -pubkey -noout) || return 1
  private_key=$(openssl pkey -in "$2" -pubout) || return 1
  [[ $cert_key == "$private_key" ]]
}

# Create a CA only when both files are absent; preserve existing pairs.
# Uses validated environment paths and configured validity/key size.
pki_ca() (
  umask 077
  if [[ ! -e $CA_CERT_FILE && ! -e $CA_KEY_FILE ]]; then
    mkdir -p -- "$(dirname "$CA_CERT_FILE")" "$(dirname "$CA_KEY_FILE")" || return 1
    openssl req -new -x509 -newkey "rsa:$TLS_KEY_BITS" -nodes -sha256 \
      -days "$CA_VALIDITY_DAYS" -subj '/CN=SpiceDB Validation CA' \
      -addext 'basicConstraints=critical,CA:TRUE,pathlen:0' \
      -addext 'keyUsage=critical,keyCertSign,cRLSign' \
      -keyout "$CA_KEY_FILE" -out "$CA_CERT_FILE" || return 1
  fi
  pki_match "$CA_CERT_FILE" "$CA_KEY_FILE" &&
    openssl verify -CAfile "$CA_CERT_FILE" "$CA_CERT_FILE" &&
    openssl x509 -in "$CA_CERT_FILE" -checkend 0 -noout
)

# Generate a server certificate with DNS and optional loopback SAN.
# Inputs: certificate path, key path, DNS name, optional IPv4 address.
pki_service() (
  umask 077
  local cert=$1 key=$2 host=$3 ip=${4:-} work san
  [[ $host =~ ^[a-zA-Z0-9][a-zA-Z0-9.-]*$ ]] || return 1
  san="DNS:$host"
  if [[ -n $ip ]]; then
    [[ $ip == 127.0.0.1 ]] || return 1
    san+=",IP:$ip,DNS:localhost"
  fi
  if [[ ! -e $cert && ! -e $key ]]; then
    mkdir -p -- "$(dirname "$cert")" "$(dirname "$key")" || return 1
    work=$(mktemp -d "$SPICEDB_TMP/pki.XXXXXXXX") || return 1
    trap 'rm -rf -- "$work"' EXIT
    printf '%s\n' 'basicConstraints=critical,CA:FALSE' 'keyUsage=critical,digitalSignature,keyEncipherment' 'extendedKeyUsage=serverAuth' "subjectAltName=$san" > "$work/extensions" || return 1
    openssl req -new -newkey "rsa:$TLS_KEY_BITS" -nodes -subj "/CN=$host" -keyout "$key" -out "$work/request" || return 1
    openssl x509 -req -in "$work/request" -CA "$CA_CERT_FILE" -CAkey "$CA_KEY_FILE" -set_serial "0x$(openssl rand -hex 16)" -days "$SERVICE_VALIDITY_DAYS" -sha256 -extfile "$work/extensions" -out "$cert" || return 1
  fi
  pki_match "$cert" "$key" || return 1
  openssl verify -purpose sslserver -verify_hostname "$host" -CAfile "$CA_CERT_FILE" "$cert" || return 1
  if [[ -n $ip ]]; then
    openssl verify -purpose sslserver -verify_ip "$ip" -CAfile "$CA_CERT_FILE" "$cert" || return 1
    openssl verify -purpose sslserver -verify_hostname localhost -CAfile "$CA_CERT_FILE" "$cert" || return 1
  fi
)

# Create or validate a 256-bit random hex credential without printing it.
# Input: dedicated secret filename. Existing invalid files are not replaced.
pki_secret() (
  umask 077
  local file=$1
  if [[ ! -e $file && ! -L $file ]]; then
    mkdir -p -- "$(dirname "$file")" || return 1
    (set -o noclobber; openssl rand -hex 32 > "$file") || return 1
  fi
  pki_private_file "$file" && [[ $(wc -c < "$file") == 65 ]] && grep -Eq '^[0-9a-f]{64}$' "$file"
)

# Initialize all PKI and credential files after runtime initialization.
# Returns nonzero on invalid or incomplete existing material.
initialize_security() {
  (( TLS_KEY_BITS >= 2048 && TLS_KEY_BITS <= 8192 && SERVICE_VALIDITY_DAYS <= CA_VALIDITY_DAYS )) || return 1
  pki_ca &&
    pki_service "$POSTGRES_CERT_FILE" "$POSTGRES_KEY_FILE" "$POSTGRES_HOST" &&
    pki_service "$SPICEDB_CERT_FILE" "$SPICEDB_KEY_FILE" "$SPICEDB_HOST" "$SPICEDB_BIND_ADDRESS" &&
    pki_secret "$POSTGRES_PASSWORD_FILE" &&
    pki_secret "$SPICEDB_API_KEY_FILE"
}
