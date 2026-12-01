"""Teste de ponta a ponta das regras do backend contra um PocketBase LOCAL já rodando.

Uso (de backend/): ./pocketbase serve  e, em outro terminal,  python tests/smoke_test.py [http://127.0.0.1:8090]
Cria usuários descartáveis com e-mail aleatório; nunca rodar contra produção.
"""

import base64
import json
import sys
import urllib.error
import urllib.request
import uuid

sys.stdout.reconfigure(encoding="utf-8")
BASE = sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8090"
if "127.0.0.1" not in BASE and "localhost" not in BASE:
    sys.exit("Só roda contra PocketBase local.")

# PNG 1x1 válido (o PocketBase confere o tipo pelo conteúdo).
PNG = base64.b64decode(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=="
)


def call(method, path, token=None, body=None, files=None):
    headers = {}
    data = None
    if token:
        headers["Authorization"] = token
    if files:
        boundary = uuid.uuid4().hex
        parts = []
        for k, v in (body or {}).items():
            parts.append(f'--{boundary}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'.encode())
        for k, (name, content, mime) in files.items():
            parts.append(
                f'--{boundary}\r\nContent-Disposition: form-data; name="{k}"; filename="{name}"\r\n'
                f"Content-Type: {mime}\r\n\r\n".encode() + content + b"\r\n"
            )
        parts.append(f"--{boundary}--\r\n".encode())
        data = b"".join(parts)
        headers["Content-Type"] = f"multipart/form-data; boundary={boundary}"
    elif body is not None:
        data = json.dumps(body).encode()
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(BASE + path, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req) as r:
            return r.status, json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as err:
        return err.code, json.loads(err.read() or b"{}")


def new_user(name):
    email = f"{name}-{uuid.uuid4().hex[:8]}@teste.local"
    pw = "senha-de-teste-123"
    st, _ = call("POST", "/api/collections/users/records", body={
        "email": email, "password": pw, "passwordConfirm": pw, "name": name,
    })
    assert st == 200, st
    st, auth = call("POST", "/api/collections/users/auth-with-password", body={"identity": email, "password": pw})
    assert st == 200, st
    return auth["token"], auth["record"]["id"]


failures = []


def check(label, cond, detail=""):
    print(("OK   " if cond else "FAIL ") + label + ("" if cond else f"  -> {detail}"))
    if not cond:
        failures.append(label)


ana, ana_id = new_user("ana")
bia, bia_id = new_user("bia")
caio, caio_id = new_user("caio")
duda, _ = new_user("duda")

st, r = call("GET", "/api/nd/today", ana)
check("today sem casal é recusado", st == 400, (st, r))

st, couple = call("POST", "/api/nd/couple/create", ana)
check("cria casal", st == 200 and len(couple.get("invite_code", "")) == 6, (st, couple))
st, r = call("POST", "/api/nd/couple/create", ana)
check("não cria segundo casal", st == 400, (st, r))

st, r = call("POST", "/api/nd/couple/join", bia, {"code": couple["invite_code"].lower()})
check("parceira entra pelo código (minúsculo aceito)", st == 200 and r["members"] == 2, (st, r))
st, r = call("POST", "/api/nd/couple/join", caio, {"code": couple["invite_code"]})
check("terceiro não entra em casal completo", st == 400, (st, r))
st, r = call("POST", "/api/nd/couple/join", caio, {"code": "ZZZZZZ"})
check("código inexistente = 404", st == 404, (st, r))

st, r = call("PATCH", f"/api/collections/users/records/{caio_id}", caio, {"couple": couple["id"]})
check("usuário não se vincula a casal pela API", st in (400, 403, 404), (st, r))
st, r = call("PATCH", f"/api/collections/users/records/{caio_id}", caio, {"name": "Caio"})
check("usuário edita o próprio nome", st == 200, (st, r))

st, today = call("GET", "/api/nd/today", ana)
check("today devolve atividade + conversa", st == 200 and len(today["items"]) == 2, (st, today))
st, again = call("GET", "/api/nd/today", bia)
check("parceira vê as mesmas sugestões",
      st == 200 and [i["id"] for i in again["items"]] == [i["id"] for i in today["items"]], (st, again))
st, r = call("GET", "/api/nd/today?date=2001-01-01", ana)
check("data longe de hoje é recusada", st == 400, (st, r))

ca_id = today["items"][0]["id"]
st, r = call("GET", f"/api/collections/couple_activities/records/{ca_id}", caio)
check("outro usuário não vê atividade do casal", st == 404, (st, r))
st, r = call("PATCH", f"/api/collections/couple_activities/records/{ca_id}", bia, {"status": "done"})
check("casal marca atividade como feita", st == 200 and r["status"] == "done", (st, r))
st, r = call("PATCH", f"/api/collections/couple_activities/records/{ca_id}", bia, {"date": "2020-01-01"})
check("casal não muda a data da atividade", st in (400, 403, 404), (st, r))

st, r = call("POST", "/api/collections/responses/records", ana, {"couple_activity": ca_id, "text": "Foi ótimo", "user": bia_id})
check("resposta grava com dono do token", st == 200 and r["user"] == ana_id, (st, r))
st, r = call("POST", "/api/nd/couple/create", caio)
check("outro casal criado", st == 200, (st, r))
st, r = call("POST", "/api/collections/responses/records", caio, {"couple_activity": ca_id, "text": "intruso"})
check("resposta em atividade de outro casal = 404", st == 404, (st, r))

for n in range(3):
    st, r = call("POST", "/api/collections/photos/records", ana, {"caption": f"foto {n}"}, {"image": ("a.png", PNG, "image/png")})
    check(f"foto {n + 1}/3 aceita", st == 200, (st, r))
photo_id = r.get("id")
st, r = call("POST", "/api/collections/photos/records", ana, {}, {"image": ("a.png", PNG, "image/png")})
check("4ª foto do dia é recusada", st == 400, (st, r))
st, r = call("GET", "/api/collections/photos/records", bia)
check("parceira vê as 3 fotos", st == 200 and r["totalItems"] == 3, (st, r))
st, r = call("GET", "/api/collections/photos/records", caio)
check("outro casal não vê as fotos", st == 200 and r["totalItems"] == 0, (st, r))
st, r = call("DELETE", f"/api/collections/photos/records/{photo_id}", bia)
check("parceira não apaga foto da outra", st in (403, 404), (st, r))

st, r = call("GET", "/api/collections/users/records", duda)
check("usuário sem casal só vê a si mesmo", st == 200 and r["totalItems"] == 1, (st, r))
st, r = call("GET", "/api/collections/users/records", ana)
check("usuária vê a si e à parceira", st == 200 and r["totalItems"] == 2, (st, r))

print()
print(f"{len(failures)} falha(s)" if failures else "Tudo certo.")
sys.exit(1 if failures else 0)
