extends Node
# Aktualizace hry z GitHubu. Čtyři kroky:
#   1. zeptat se, jaká verze je nejnovější (malý soubor verze.json)
#   2. když je novější, stáhnout novou hru vedle té staré
#   3. ověřit otisk SHA-256, že se stáhla celá a správná
#   4. vyměnit soubory a spustit novou hru
# Když cokoli nevyjde, hráč prostě hraje dál tu verzi, kterou má.

signal zprava(text: String)

const REPO := "nacelnik028/mini-hra"
const SOUBOR := "MiniHra.exe"

# „latest“ vede vždycky na nejnovější vydání, proto se adresa nikdy nemění.
var adresa := "https://github.com/%s/releases/latest/download/" % REPO
var stahovani: HTTPRequest

func spust():
	# Zkouška bez GitHubu: MiniHra.exe -- --aktualizace-z=http://127.0.0.1:8000/
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--aktualizace-z="): adresa = argument.trim_prefix("--aktualizace-z=")

	var hra := OS.get_executable_path()
	var moje: String = ProjectSettings.get_setting("application/config/version")
	if OS.has_feature("editor"):
		zprava.emit("V editoru se hra neaktualizuje.")
		return
	if "--aktualizovano" in OS.get_cmdline_user_args():
		zprava.emit("Hotovo! Hra se sama aktualizovala na %s." % moje)
		uklid(hra + ".stara")
		return

	zprava.emit("1. Ptám se GitHubu na nejnovější verzi…")
	var odpoved: Dictionary = await stahni("verze.json")
	var info = JSON.parse_string(odpoved.text) if odpoved.ok else null
	if not info is Dictionary or not info.has_all(["verze", "sha256"]):
		zprava.emit("    Nepovedlo se. Jsi offline, nebo ještě nic nevyšlo.")
		return
	if not je_novejsi(str(info.verze), moje):
		zprava.emit("    Máš nejnovější verzi.")
		return

	zprava.emit("2. Vyšla verze %s, stahuji ji…" % info.verze)
	var nova := hra + ".nova"
	if not (await stahni(SOUBOR, nova)).ok:
		zprava.emit("    Stažení se nepovedlo, zkusím to příště.")
		DirAccess.remove_absolute(nova)
		return

	zprava.emit("3. Kontroluji otisk SHA-256…")
	if FileAccess.get_sha256(nova) != str(info.sha256).to_lower():
		zprava.emit("    Nesedí! Soubor mažu a nespouštím.")
		DirAccess.remove_absolute(nova)
		return

	zprava.emit("4. Měním soubory a spouštím novou verzi…")
	if not vymen(hra, nova):
		zprava.emit("    Do složky s hrou nejde zapisovat.")
		return
	OS.create_process(hra, OS.get_cmdline_args() + PackedStringArray(["--"]) + OS.get_cmdline_user_args() + PackedStringArray(["--aktualizovano"]))
	get_tree().quit()

# Windows nedovolí běžící EXE přepsat ani smazat, ale přejmenovat ho dovolí.
func vymen(hra: String, nova: String) -> bool:
	var stara := hra + ".stara"
	if FileAccess.file_exists(stara): DirAccess.remove_absolute(stara)
	if DirAccess.rename_absolute(hra, stara) != OK: return false
	if DirAccess.rename_absolute(nova, hra) != OK:
		DirAccess.rename_absolute(stara, hra)  # vrátit zpátky
		return false
	return true

# Stará verze se ještě chvilku vypíná, proto to zkoušíme opakovaně.
func uklid(stara: String):
	for pokus in 20:
		if not FileAccess.file_exists(stara) or DirAccess.remove_absolute(stara) == OK: return
		await get_tree().create_timer(0.5).timeout

func stahni(soubor: String, kam := "") -> Dictionary:
	stahovani = HTTPRequest.new()
	stahovani.use_threads = true
	stahovani.download_file = kam  # prázdné = nechat v paměti
	stahovani.timeout = 8.0 if kam == "" else 600.0
	add_child(stahovani)
	var vysledek := {"ok": false, "text": ""}
	if stahovani.request(adresa + soubor) == OK:
		var odpoved: Array = await stahovani.request_completed
		vysledek.ok = odpoved[0] == HTTPRequest.RESULT_SUCCESS and odpoved[1] == 200
		vysledek.text = odpoved[3].get_string_from_utf8()
	stahovani.queue_free()
	stahovani = null
	return vysledek

func procenta() -> int:
	if stahovani == null or stahovani.download_file == "" or stahovani.get_body_size() <= 0: return -1
	return int(100.0 * stahovani.get_downloaded_bytes() / stahovani.get_body_size())

# Porovnává čísla, ne text. Jako text by totiž „1.10.0“ bylo menší než „1.9.0“.
static func je_novejsi(nova: String, moje: String) -> bool:
	return cisla(nova) > cisla(moje)

static func cisla(verze: String) -> Array:
	var vysledek := []
	for dil in verze.split("."):
		if not dil.is_valid_int(): return []
		vysledek.append(dil.to_int())
	return vysledek
