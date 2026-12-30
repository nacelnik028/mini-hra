extends SceneTree
# Testy. GitHub je pustí před každým sestavením. Když některý selže, nová verze nevyjde.
# U sebe: godot --headless --path . --script test.gd

const Aktualizace := preload("res://aktualizace.gd")
const Hra := preload("res://hra.gd")

var chyby := 0

func _init():
	# Verze se porovnávají po číslech, ne jako text: 1.10.0 je novější než 1.9.0.
	over(Aktualizace.je_novejsi("1.0.1", "1.0.0"), "1.0.1 je novější než 1.0.0")
	over(Aktualizace.je_novejsi("1.10.0", "1.9.0"), "1.10.0 je novější než 1.9.0")
	over(not Aktualizace.je_novejsi("1.0.0", "1.0.0"), "stejná verze není novější")
	over(not Aktualizace.je_novejsi("1.0.0", "1.1.0"), "starší verze není novější")
	over(not Aktualizace.je_novejsi("nesmysl", "1.0.0"), "nesmysl není verze")

	# Pravidla hry.
	over(Hra.je_v_kosi(400, 420), "hvězda nad košem se počítá")
	over(not Hra.je_v_kosi(400, 600), "hvězda vedle koše se nepočítá")

	print("VŠECHNY TESTY PROŠLY" if chyby == 0 else "SELHALO TESTŮ: %d" % chyby)
	quit(0 if chyby == 0 else 1)

func over(plati: bool, popis: String):
	print("  ok     " if plati else "  CHYBA  ", popis)
	if not plati: chyby += 1
