extends Node2D
# Chytej hvězdy do košíku. Myš hýbe košem, tři minuté hvězdy a konec.

# Tohle si klidně měň, ať na nové verzi něco vidíš:
const POZADI := Color("402040")
const BARVA_KOSE := Color("40c060")
const RYCHLOST := 220.0
const SIRKA_KOSE := 120.0

const VYSKA_KOSE := 540.0
const BILA := Color("f0f4f8")
const SEDA := Color("8fa3b5")

var hraje_se := false
var pripraveno := false
var zpravy: PackedStringArray = []
var hvezdy: Array[Vector2] = []
var kos := 400.0
var body := 0
var zivoty := 3
var do_dalsi := 0.0

func _ready():
	RenderingServer.set_default_clear_color(POZADI)
	# Nejdřív aktualizace, pak teprve hra.
	$Aktualizace.zprava.connect(func(text): zpravy.append(text); print(text))
	await $Aktualizace.spust()
	pripraveno = true

func _process(delta: float):
	if hraje_se: posun(delta)
	queue_redraw()

func posun(delta: float):
	kos = clampf(get_global_mouse_position().x, SIRKA_KOSE / 2, 800 - SIRKA_KOSE / 2)
	do_dalsi -= delta
	if do_dalsi <= 0:
		hvezdy.append(Vector2(randf_range(40, 760), -20))
		do_dalsi = maxf(0.35, 1.0 - body * 0.02)
	for i in range(hvezdy.size() - 1, -1, -1):
		hvezdy[i].y += (RYCHLOST + body * 4) * delta
		if hvezdy[i].y < VYSKA_KOSE: continue
		if je_v_kosi(kos, hvezdy[i].x): body += 1
		else: zivoty -= 1
		hvezdy.remove_at(i)
	if zivoty <= 0:
		hraje_se = false
		zpravy = ["Konec hry. Chytil jsi %d hvězd." % body]

static func je_v_kosi(stred_kose: float, hvezda_x: float) -> bool:
		return absf(hvezda_x - stred_kose) <= SIRKA_KOSE / 2

func _unhandled_input(udalost: InputEvent):
	if udalost is InputEventMouseButton and udalost.pressed and pripraveno and not hraje_se:
		hraje_se = true
		body = 0
		zivoty = 3
		hvezdy.clear()

func _draw():
	pis("Mini hra  %s" % ProjectSettings.get_setting("application/config/version"), Vector2(24, 40), 24, BILA)
	if hraje_se:
		pis("Hvězdy: %d    Životy: %d" % [body, zivoty], Vector2(540, 40), 20, SEDA)
		for h in hvezdy: hvezda(h)
		draw_rect(Rect2(kos - SIRKA_KOSE / 2, VYSKA_KOSE, SIRKA_KOSE, 26), BARVA_KOSE)
		return
	var y := 200.0
	for text in zpravy:
		pis(text, Vector2(110, y), 22, BILA)
		y += 38
	var procenta: int = $Aktualizace.procenta()
	if procenta >= 0:
		draw_rect(Rect2(110, y, 580, 14), Color(BILA, 0.15))
		draw_rect(Rect2(110, y, 5.8 * procenta, 14), BARVA_KOSE)
	if pripraveno: pis("Klikni a hraj", Vector2(110, y + 40), 28, BARVA_KOSE)

func hvezda(stred: Vector2):
	var tvar := PackedVector2Array()
	for i in 10:
		tvar.append(stred + Vector2.UP.rotated(i * TAU / 10) * (16.0 if i % 2 == 0 else 7.0))
	draw_colored_polygon(tvar, Color("ffe066"))

func pis(text: String, kde: Vector2, velikost: int, barva: Color):
	draw_string(ThemeDB.fallback_font, kde, text, HORIZONTAL_ALIGNMENT_LEFT, -1, velikost, barva)
