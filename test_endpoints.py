import urllib.request
import urllib.parse
import json

base_url = 'http://127.0.0.1:8000/api/v1'

def do_login(email, password):
    data = json.dumps({'email': email, 'password': password}).encode()
    req = urllib.request.Request(
        f'{base_url}/auth/login',
        data=data,
        headers={'Content-Type': 'application/json'}
    )
    with urllib.request.urlopen(req) as res:
        return json.loads(res.read())['access_token']

def get_json(path, token):
    req = urllib.request.Request(f'{base_url}{path}', headers={'Authorization': f'Bearer {token}'})
    try:
        with urllib.request.urlopen(req) as res:
            return res.status, json.loads(res.read())
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()

print("=== TEST CLIENTE ===")
try:
    tok = do_login('juan@cliente.com', 'password')
    status, body = get_json('/auth/me', tok)
    print(f"/auth/me [{status}]: {body}")
    status, body = get_json('/sucursales/disponibles', tok)
    print(f"/sucursales/disponibles [{status}]: {json.dumps(body, indent=2)[:400]}")
except Exception as e:
    print(f"ERROR CLIENTE: {e}")

print()
print("=== TEST TECNICO ===")
try:
    tok = do_login('tecnico@taller.com', 'password')
    status, body = get_json('/auth/me', tok)
    print(f"/auth/me [{status}]: {body}")
    status, body = get_json('/asignaciones/', tok)
    print(f"/asignaciones/ [{status}]: {json.dumps(body, indent=2)[:300]}")
except Exception as e:
    print(f"ERROR TECNICO: {e}")
