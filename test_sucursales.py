import urllib.request
import urllib.parse
import json

base_url = 'http://127.0.0.1:8000/api/v1'
data = urllib.parse.urlencode({'username': 'juan@cliente.com', 'password': 'password'}).encode()
req = urllib.request.Request(f'{base_url}/auth/login', data=data)
try:
    with urllib.request.urlopen(req) as response:
        token = json.loads(response.read())['access_token']
        print("Token:", token)
        req2 = urllib.request.Request(f'{base_url}/sucursales/', headers={'Authorization': f'Bearer {token}'})
        try:
            with urllib.request.urlopen(req2) as res:
                print("STATUS:", res.status)
                print("RESPONSE:", res.read().decode())
        except urllib.error.HTTPError as e:
            print("STATUS:", e.code)
            print("RESPONSE:", e.read().decode())
except Exception as e:
    print("ERROR:", e)
