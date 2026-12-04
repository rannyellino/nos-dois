"""Teste de ponta a ponta das regras do backend contra um PocketBase LOCAL já rodando.

Uso (de backend/): ./pocketbase serve  e, em outro terminal,  python tests/smoke_test.py [http://127.0.0.1:8090]
Cria usuários descartáveis com e-mail aleatório; nunca rodar contra produção.
"""

import base64
import http.client
import threading
import urllib.parse
import datetime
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

# --- Perfil "Sobre você" (validação no servidor) ---
now_br = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(hours=3)
this_month = now_br.strftime("%Y-%m")
next_month = (now_br.replace(day=1) + datetime.timedelta(days=32)).strftime("%Y-%m")
ana_url = f"/api/collections/users/records/{ana_id}"


def ana_profile():
    return call("GET", ana_url, ana)[1]


st, r = call("PATCH", ana_url, ana, {"together_since": "2018-05"})
check("perfil aceita mês passado", st == 200 and r["together_since"] == "2018-05", (st, r))
for bad, label in ((next_month, "mês futuro"), ("2020-13", "mês 13"), ("ontem", "texto livre"), ("1949-12", "antes de 1950")):
    st, r = call("PATCH", ana_url, ana, {"together_since": bad})
    check(f"perfil recusa {label} e não muda", st == 400 and ana_profile()["together_since"] == "2018-05", (st, r))
st, r = call("PATCH", ana_url, ana, {"together_since": this_month})
check("perfil aceita o mês atual", st == 200 and r["together_since"] == this_month, (st, r))
st, r = call("PATCH", ana_url, ana, {"together_since": "1950-01"})
check("perfil aceita 1950-01", st == 200, (st, r))
st, r = call("PATCH", ana_url, ana, {"city": "Recife"})
check("cidade sem estado é recusada", st == 400, (st, r))
st, r = call("PATCH", ana_url, ana, {"state": "XX"})
check("estado inexistente é recusado", st == 400, (st, r))
st, r = call("PATCH", ana_url, ana, {"state": "PE", "city": "Recife", "children": "no"})
check("estado + cidade + filhos aceitos", st == 200 and r["city"] == "Recife", (st, r))
st, r = call("PATCH", ana_url, ana, {"profession": "Designer", "declined": ["profession"]})
check("profissão + prefiro não dizer é recusado", st == 400, (st, r))
st, r = call("PATCH", ana_url, ana, {"profession": "", "declined": ["profession"]})
check("prefiro não dizer com campo vazio é aceito", st == 200 and r["declined"] == ["profession"], (st, r))
st, r = call("PATCH", ana_url, ana, {"declined": ["profession", "location"]})
check("prefiro não dizer com estado preenchido é recusado", st == 400, (st, r))
st, r = call("POST", "/api/collections/users/records", body={
    "email": f"futuro-{uuid.uuid4().hex[:8]}@teste.local", "password": "senha-de-teste-123",
    "passwordConfirm": "senha-de-teste-123", "name": "Futuro", "together_since": next_month,
})
check("cadastro com mês futuro é recusado", st == 400, (st, r))

# --- Quem vê e quem altera o perfil ---
st, r = call("GET", ana_url, duda)
check("conta de fora não lê o perfil (404)", st == 404, (st, r))
st, r = call("GET", ana_url, bia)
check("parceira lê os campos novos do perfil", st == 200 and r.get("city") == "Recife" and "declined" in r, (st, r))
st, r = call("PATCH", ana_url, bia, {"profession": "Intrusa"})
check("parceira não altera o perfil da outra", st in (403, 404) and ana_profile()["profession"] == "", (st, r))


# --- "Juntos desde" do casal ---
def user_since(name, since):
    token, uid = new_user(name)
    if since:
        st, r = call("PATCH", f"/api/collections/users/records/{uid}", token, {"together_since": since})
        assert st == 200, (st, r)
    return token


def couple_since(token, couple_id):
    return call("GET", f"/api/collections/couples/records/{couple_id}", token)[1].get("together_since")


for label, first, second, expected in (
    ("casal fica com a data de quem cria", "2019-04", "2020-01", "2019-04"),
    ("quem entra completa a data que faltava", "", "2021-08", "2021-08"),
    ("sem data dos dois, casal fica sem data", "", "", ""),
):
    t1, t2 = user_since("e1", first), user_since("e2", second)
    st, c = call("POST", "/api/nd/couple/create", t1)
    created = couple_since(t1, c["id"])
    st, r = call("POST", "/api/nd/couple/join", t2, {"code": c["invite_code"]})
    check(label, st == 200 and created == first and couple_since(t2, c["id"]) == expected, (st, created, couple_since(t2, c["id"])))

# --- Ritmo do casal e atividade concluída (datas passadas: ver tests/nd_test.js) ---
def new_couple():
    t1, _ = new_user("r1")
    t2, _ = new_user("r2")
    st, c = call("POST", "/api/nd/couple/create", t1)
    call("POST", "/api/nd/couple/join", t2, {"code": c["invite_code"]})
    return t1, t2


r1, r2 = new_couple()
st, rh = call("GET", "/api/nd/rhythm", r1)
check("casal novo: 0 diamantes e 0 dias",
      st == 200 and rh["diamonds"] == 0 and rh["streak"] == 0 and len(rh["week"]) == 7
      and not any(d["done"] for d in rh["week"]) and sum(d["today"] for d in rh["week"]) == 1, (st, rh))
st, td = call("GET", "/api/nd/today", r1)
by_slot = {i["slot"]: i for i in td["items"]}
check("sugestão sem foto traz a foto vazia", st == 200 and all(i["activity"]["image"] == "" for i in td["items"]), (st, td))

conv = by_slot["conversation"]["id"]
call("PATCH", f"/api/collections/couple_activities/records/{conv}", r1, {"status": "skipped"})
st, r = call("PATCH", f"/api/collections/couple_activities/records/{conv}", r1, {"status": "done"})
check("pulada pode virar concluída", st == 200 and r["status"] == "done", (st, r))
st, rh = call("GET", "/api/nd/rhythm", r1)
check("conversa não vale diamante", rh["diamonds"] == 0, rh)

act = by_slot["activity"]["id"]
st, r = call("PATCH", f"/api/collections/couple_activities/records/{act}", r1, {"status": "done"})
st2, _ = call("PATCH", f"/api/collections/couple_activities/records/{act}", r2, {"status": "done"})
st, rh = call("GET", "/api/nd/rhythm", r2)
today_cell = [d for d in rh["week"] if d["today"]][0]
check("concluir hoje: 10 diamantes, 1 dia, hoje marcado (os dois concluindo não dobra)",
      st == 200 and st2 == 200 and rh["diamonds"] == 10 and rh["streak"] == 1 and today_cell["done"], rh)
for back in ("pending", "skipped"):
    st, r = call("PATCH", f"/api/collections/couple_activities/records/{act}", r2, {"status": back})
    check(f"concluída não volta para {back}", st == 400, (st, r))
st, r = call("GET", f"/api/collections/couple_activities/records/{act}", r1)
check("atividade continua concluída", r.get("status") == "done", r)

st, rh = call("GET", "/api/nd/rhythm", caio)
check("outro casal continua com 0", st == 200 and rh["diamonds"] == 0, (st, rh))
st, rh = call("GET", "/api/nd/rhythm", duda)
check("ritmo sem casal é recusado", st == 400, (st, rh))

# --- Realtime do casal: só membro recebe o evento de "par entrou" ---
def listen(token, topic, seconds=4):
    """Assina `topic` pelo SSE do PocketBase e devolve a lista de eventos recebidos em `seconds`."""
    url = urllib.parse.urlparse(BASE)
    conn = http.client.HTTPConnection(url.hostname, url.port, timeout=seconds)
    conn.request("GET", "/api/realtime")
    resp = conn.getresponse()
    events, client_id = [], None
    while client_id is None:
        line = resp.fp.readline().decode()
        if line.startswith("id:"):
            client_id = line[3:].strip()
    st, r = call("POST", "/api/realtime", token, {"clientId": client_id, "subscriptions": [topic]})
    assert st == 204, (st, r)

    def read():
        try:
            while True:
                line = resp.fp.readline().decode()
                if not line:
                    return
                if line.startswith("event:") and topic.split("/")[0] in line:
                    events.append(line)
        except Exception:
            return  # fim do tempo: o socket fecha

    t = threading.Thread(target=read, daemon=True)
    t.start()
    return events, t, conn


owner, _ = new_user("rt1")
partner, _ = new_user("rt2")
outsider, _ = new_user("rt3")
st, c = call("POST", "/api/nd/couple/create", owner)
topic = f"couples/{c['id']}"
owner_events, t1, c1 = listen(owner, topic)
outsider_events, t2, c2 = listen(outsider, topic)
st, r = call("POST", "/api/nd/couple/join", partner, {"code": c["invite_code"]})
t1.join(5)
t2.join(5)
c1.close()
c2.close()
check("quem criou recebe o evento quando o par entra", st == 200 and len(owner_events) >= 1, owner_events)
check("conta de fora não recebe evento do casal alheio", outsider_events == [], outsider_events)

print()
print(f"{len(failures)} falha(s)" if failures else "Tudo certo.")
sys.exit(1 if failures else 0)
