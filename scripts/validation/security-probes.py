"""Read-only HTTPS and gRPC security probes; no credential output."""
import datetime
import http.client
import json
import os
import socket
import ssl
import sys
from pathlib import Path


def main():
    import grpc

    env = os.environ
    host = env['SPICEDB_HOST']
    address = env['SPICEDB_BIND_ADDRESS']
    http_port = int(env['SPICEDB_HTTP_PORT'])
    grpc_port = int(env['SPICEDB_GRPC_PORT'])
    ca = Path(env['CA_CERT_FILE']).read_bytes()
    key = Path(env['SPICEDB_API_KEY_FILE']).read_text().strip()
    report = Path(sys.argv[1])
    failed = []

    def record(requirement, label, expected, actual):
        status = 'PASS' if actual == expected else 'FAIL'
        with report.open('a') as out:
            out.write(f'{datetime.datetime.now(datetime.timezone.utc).isoformat()}\t{requirement}\t{label}\t{expected}\t{actual}\t{status}\n')
        print(f'{status}: {label} ({actual})')
        if status == 'FAIL':
            failed.append(label)

    def https(token):
        context = ssl.create_default_context(cafile=env['CA_CERT_FILE'])
        conn = http.client.HTTPSConnection(host, http_port, context=context, timeout=5)
        conn._create_connection = lambda *args, **kwargs: socket.create_connection((address, http_port), timeout=5)
        headers = {'Content-Type': 'application/json'}
        if token is not None:
            headers['Authorization'] = 'Bearer ' + token
        try:
            conn.request('POST', '/v1/schema/read', '{}', headers)
            response = conn.getresponse()
            body = response.read()
            return response.status, json.loads(body)
        finally:
            conn.close()

    status, body = https(key)
    record('TLS-001', 'HTTPS authenticated schema', True, status == 200 and bool(body.get('schemaText')))
    for label, token in [('invalid', 'invalid-key'), ('missing', None)]:
        status, body = https(token)
        record('SEC-004', f'HTTPS {label} credential', True, status in (401, 403) and body.get('code') in (7, 16))

    def grpc_call(token, trusted=True, name=host, plaintext=False):
        target = f'{address}:{grpc_port}'
        channel = grpc.insecure_channel(target) if plaintext else grpc.secure_channel(
            target, grpc.ssl_channel_credentials(root_certificates=ca if trusted else None),
            options=(('grpc.ssl_target_name_override', name),))
        try:
            call = channel.unary_unary('/authzed.api.v1.SchemaService/ReadSchema')
            metadata = () if token is None else (('authorization', 'Bearer ' + token),)
            response = call(b'', metadata=metadata, timeout=5)
            return 'OK' if response else 'EMPTY'
        except grpc.RpcError as exc:
            return exc.code().name
        finally:
            channel.close()

    record('TLS-001', 'gRPC authenticated schema', 'OK', grpc_call(key))
    for label, token in [('invalid', 'invalid-key'), ('missing', None)]:
        record('SEC-004', f'gRPC {label} credential', True, grpc_call(token) in ('PERMISSION_DENIED', 'UNAUTHENTICATED'))
    for label, options in [('wrong hostname', {'name': 'invalid.example'}), ('untrusted CA', {'trusted': False}), ('plaintext', {'plaintext': True})]:
        # Never send the real credential on negative transport probes.
        record('TLS-004' if label != 'plaintext' else 'TLS-001', f'gRPC {label}', 'UNAVAILABLE', grpc_call(None, **options))
    return bool(failed)


if __name__ == '__main__':
    try:
        sys.exit(main())
    except Exception as exc:
        print(f'ERROR: security probe failed ({type(exc).__name__})', file=sys.stderr)
        sys.exit(1)
