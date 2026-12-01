extends Node
# KROMA 계정 · 클라우드 저장 (SOROK과 같은 Firebase 계정 · 기록은 servers/kroma 에 따로)
const FBK := "AIzaSyASPfEvwyTI9HtXAQzXa3pydetYTBr7fjQ"
const FBDB := "https://firestore.googleapis.com/v1/projects/sorok-77548/databases/(default)/documents"
const SRV := "kroma"
const SES_P := "user://kroma_fb.dat"
var g: Node = null
var ses = null          # {uid, it, rt, exp, email, nick, ev, ut, h}
var state := ""         # ok · sync · off · err
var busy := false
var dirty := false
var push_acc := 0.0
var mode := ""          # login · create · verify · nick · ""
var msg := ""

func logged_in() -> bool:
	return ses != null and str(ses.get("nick", "")) != ""

# ── 세션 ──
func load_ses() -> void:
	ses = null
	if FileAccess.file_exists(SES_P):
		var f := FileAccess.open(SES_P, FileAccess.READ)
		var d = f.get_var()
		if d is Dictionary and d.has("rt"):
			ses = d

func keep() -> void:
	if ses == null:
		return
	var f := FileAccess.open(SES_P, FileAccess.WRITE)
	if f != null:
		f.store_var(ses)

func clear() -> void:
	ses = null
	if FileAccess.file_exists(SES_P):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SES_P))

func now_ms() -> int:
	return int(Time.get_unix_time_from_system() * 1000.0)

# ── HTTP ──
func http(method: int, url: String, headers: PackedStringArray, body: String = "") -> Dictionary:
	var rq := HTTPRequest.new()
	rq.timeout = 20.0
	add_child(rq)
	var e := rq.request(url, headers, method, body)
	if e != OK:
		rq.queue_free()
		return {"ok": false, "st": 0, "j": {}, "net": true}
	var res: Array = await rq.request_completed
	rq.queue_free()
	var code: int = res[1]
	var txt: String = (res[3] as PackedByteArray).get_string_from_utf8()
	var j = JSON.parse_string(txt) if txt != "" else {}
	if not (j is Dictionary):
		j = {}
	return {"ok": res[0] == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300, "st": code, "j": j, "net": res[0] != HTTPRequest.RESULT_SUCCESS}

func idt(path: String, body: Dictionary) -> Dictionary:
	var r := await http(HTTPClient.METHOD_POST, "https://identitytoolkit.googleapis.com/v1/accounts:" + path + "?key=" + FBK,
		PackedStringArray(["Content-Type: application/json", "X-Firebase-Locale: ko"]), JSON.stringify(body))
	if not r.ok:
		var m := "NETWORK" if r.get("net", false) else str(r.j.get("error", {}).get("message", "HTTP " + str(r.st)))
		return {"err": m}
	return r.j

func set_tok(j: Dictionary) -> void:
	if ses == null:
		ses = {}
	ses.uid = j.get("localId", j.get("user_id", ses.get("uid", "")))
	ses.it = j.get("idToken", j.get("id_token", ""))
	ses.rt = j.get("refreshToken", j.get("refresh_token", ses.get("rt", "")))
	ses.exp = now_ms() + (int(j.get("expiresIn", j.get("expires_in", "3600"))) - 120) * 1000
	if j.has("email"):
		ses.email = j.email

func tok() -> String:
	if ses == null:
		return ""
	if str(ses.get("it", "")) != "" and now_ms() < int(ses.get("exp", 0)):
		return ses.it
	var r := await http(HTTPClient.METHOD_POST, "https://securetoken.googleapis.com/v1/token?key=" + FBK,
		PackedStringArray(["Content-Type: application/x-www-form-urlencoded"]), "grant_type=refresh_token&refresh_token=" + str(ses.rt).uri_encode())
	if not r.ok:
		return ""
	set_tok(r.j)
	keep()
	return ses.it

func fs(method: int, path: String, body = null, qs: String = "") -> Dictionary:
	var t := await tok()
	if t == "":
		return {"ok": false, "st": 401, "j": {}, "tok": true}
	return await http(method, FBDB + "/" + path + ("?" + qs if qs != "" else ""),
		PackedStringArray(["Authorization: Bearer " + t, "Content-Type: application/json"]), JSON.stringify(body) if body != null else "")

func err_txt(m: String) -> String:
	var M := {"EMAIL_EXISTS": "이미 가입된 이메일이에요 (SOROK 계정이면 로그인으로 들어가요)", "INVALID_EMAIL": "이메일 형식이 올바르지 않아요", "EMAIL_NOT_FOUND": "이메일 또는 비밀번호가 틀렸어요",
		"INVALID_PASSWORD": "이메일 또는 비밀번호가 틀렸어요", "INVALID_LOGIN_CREDENTIALS": "이메일 또는 비밀번호가 틀렸어요", "USER_DISABLED": "정지된 계정이에요",
		"TOO_MANY_ATTEMPTS_TRY_LATER": "시도가 너무 많아요. 잠시 후 다시 해 주세요", "MISSING_PASSWORD": "비밀번호를 입력해 주세요", "MISSING_EMAIL": "이메일을 입력해 주세요",
		"WEAK_PASSWORD": "비밀번호는 6자 이상이어야 해요", "TOKEN_EXPIRED": "로그인이 만료됐어요. 다시 로그인해 주세요", "INVALID_REFRESH_TOKEN": "로그인이 만료됐어요. 다시 로그인해 주세요",
		"NETWORK": "서버에 연결할 수 없어요. 인터넷을 확인해 주세요"}
	for k in M:
		if m.begins_with(k):
			return M[k]
	return "오류: " + m

# ── 기록 ↔ 서버 ──
func _ijson(v):
	if v is float and is_equal_approx(v, roundf(v)) and absf(v) < 1e15:
		return int(v)
	if v is Array:
		return v.map(func(x): return _ijson(x))
	if v is Dictionary:
		var o := {}
		for k in v:
			o[k] = _ijson(v[k])
		return o
	return v

func pack() -> String:
	return JSON.stringify(g.REC)

func fields_of(d: String) -> Dictionary:
	return {"fields": {"nick": {"stringValue": str(ses.get("nick", ""))}, "d": {"stringValue": d}, "t": {"integerValue": str(now_ms())},
		"email": {"stringValue": str(ses.get("email", ""))}, "tag": {"stringValue": "KR"}}}

func apply_cloud(d: String) -> void:
	var v = JSON.parse_string(d) if d != "" else null
	if v is Dictionary and not v.is_empty():
		g.cloud_apply(_ijson(v))

func push(force: bool = false) -> void:
	if not logged_in() or busy:
		return
	var d := pack()
	var h := str(d.hash()) + "." + str(d.length())
	if not force and h == str(ses.get("h", "")):
		dirty = false
		return
	busy = true
	state = "sync"
	var q := ("currentDocument.updateTime=" + str(ses.ut).uri_encode()) if str(ses.get("ut", "")) != "" else ""
	var r := await fs(HTTPClient.METHOD_PATCH, "servers/" + SRV + "/users/" + str(ses.uid), fields_of(d), q)
	if r.ok:
		ses.ut = r.j.get("updateTime", "")
		ses.h = h
		keep()
		state = "ok"
		dirty = false
	elif r.st in [400, 409, 412]:
		# 다른 기기에서 더 최신 기록을 저장했어요 → 서버 기록을 받아와요
		var g2 := await fs(HTTPClient.METHOD_GET, "servers/" + SRV + "/users/" + str(ses.uid))
		if g2.ok and g2.j.has("fields"):
			ses.ut = g2.j.get("updateTime", "")
			ses.h = ""
			keep()
			apply_cloud(str(g2.j.fields.get("d", {}).get("stringValue", "")))
			g.acc_note("다른 기기의 더 최신 기록을 불러왔어요")
		state = "ok"
	elif r.get("net", false):
		state = "off"
	else:
		state = "err"
	busy = false

func tick(dt: float) -> void:
	if not logged_in():
		return
	push_acc += dt
	if push_acc > 30.0:
		push_acc = 0.0
		if dirty:
			push()

func mark() -> void:
	dirty = true

# ── 들어가기 ──
func boot() -> void:
	load_ses()
	if ses == null:
		return
	if not ses.get("ev", false) or str(ses.get("nick", "")) == "":
		return
	enter()

func verified():
	if ses.get("ev", false):
		return true
	var t := await tok()
	if t == "":
		return null
	var j := await idt("lookup", {"idToken": t})
	if j.has("err"):
		if str(j.err) == "NETWORK":
			return null
		clear()
		return false
	var us: Array = j.get("users", [])
	if us.size() > 0 and us[0].get("emailVerified", false):
		ses.ev = true
		ses.exp = 0
		await tok()
		keep()
		return true
	return false

func enter() -> void:
	var r := await fs(HTTPClient.METHOD_GET, "servers/" + SRV + "/users/" + str(ses.uid))
	if r.st == 404:
		mode = "nick"
		msg = ""
		g.acc_open()
		return
	if not r.ok:
		state = "off" if (r.get("net", false) or r.get("tok", false)) else "err"
		if r.st == 403:
			msg = "서버 권한이 없어요 (403) · 운영자에게 알려 주세요"
		return
	var f: Dictionary = r.j.fields
	ses.nick = f.get("nick", {}).get("stringValue", "")
	ses.ut = r.j.get("updateTime", "")
	ses.h = ""
	keep()
	apply_cloud(str(f.get("d", {}).get("stringValue", "")))
	state = "ok"
	mode = ""
	g.acc_done(str(ses.nick) + " 님 환영해요")

# ── 화면에서 누르는 것 ──
func do_login(em: String, pw: String) -> void:
	if em == "" or pw == "":
		msg = "이메일과 비밀번호를 입력해 주세요"
		return
	msg = "로그인 중…"
	var j := await idt("signInWithPassword", {"email": em, "password": pw, "returnSecureToken": true})
	if j.has("err"):
		msg = err_txt(j.err)
		return
	ses = {}
	set_tok(j)
	keep()
	var vok = await verified()
	if vok == null:
		msg = "서버에 연결할 수 없어요"
		return
	if not vok:
		mode = "verify"
		msg = ""
		return
	msg = "들어가는 중…"
	await enter()

func do_create(em: String, pw: String, pw2: String) -> void:
	if em == "":
		msg = "이메일을 입력해 주세요"
		return
	if pw.length() < 6 or pw.length() > 32:
		msg = "비밀번호는 6~32자로 해 주세요"
		return
	if pw != pw2:
		msg = "비밀번호 확인이 달라요"
		return
	msg = "가입 중…"
	var j := await idt("signUp", {"email": em, "password": pw, "returnSecureToken": true})
	if j.has("err"):
		msg = err_txt(j.err)
		return
	ses = {}
	set_tok(j)
	keep()
	await idt("sendOobCode", {"requestType": "VERIFY_EMAIL", "idToken": ses.it})
	mode = "verify"
	msg = ""

func do_vchk() -> void:
	msg = "확인 중…"
	var vok = await verified()
	if vok:
		msg = "인증 확인! 들어가는 중…"
		await enter()
	elif vok == null:
		msg = "서버에 연결할 수 없어요"
	else:
		msg = "아직 인증이 안 됐어요. 메일의 링크를 누른 뒤 다시 눌러 주세요"

func do_vsend() -> void:
	var j := await idt("sendOobCode", {"requestType": "VERIFY_EMAIL", "idToken": await tok()})
	msg = err_txt(j.err) if j.has("err") else "인증 메일을 다시 보냈어요. 스팸함도 확인해 주세요"

func do_reset(em: String) -> void:
	if em == "":
		msg = "이메일 칸에 이메일을 먼저 입력해 주세요"
		return
	var j := await idt("sendOobCode", {"requestType": "PASSWORD_RESET", "email": em})
	msg = err_txt(j.err) if j.has("err") else "비밀번호 재설정 메일을 보냈어요 (스팸함 포함 확인)"

func do_nick(n: String) -> void:
	n = n.strip_edges()
	if n.length() < 2 or n.length() > 12:
		msg = "닉네임은 2~12자로 해 주세요"
		return
	for c in ["#", "/", "?", "%", "\\"]:
		if n.contains(c):
			msg = "닉네임에 # / ? % 는 쓸 수 없어요"
			return
	msg = "만드는 중…"
	ses.nick = n
	var w := await fs(HTTPClient.METHOD_PATCH, "servers/" + SRV + "/users/" + str(ses.uid), fields_of(pack()), "currentDocument.exists=false")
	if not w.ok:
		ses.nick = ""
		msg = "계정 만들기 실패 (" + str(w.st) + ")"
		return
	ses.ut = w.j.get("updateTime", "")
	ses.h = ""
	keep()
	state = "ok"
	mode = ""
	g.acc_done(n + " 님 환영해요 · 기록이 서버에 저장돼요")

func logout() -> void:
	if logged_in():
		await push(true)
	clear()
	state = ""
	mode = "login"
	msg = ""
