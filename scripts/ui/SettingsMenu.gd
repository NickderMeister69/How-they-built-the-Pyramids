class_name SettingsMenu
extends Control
## Einstellungen: Spiel, Steuerung (Tasten frei belegen), Grafik, Audio, Hilfe.
## Änderungen werden sofort angewendet und gespeichert.

signal closed

var open_tab := ""          # z. B. "Hilfe": mit diesem Reiter öffnen
var _tabs: TabContainer
var _wait_action := ""      # Aktion, für die gerade eine Taste erwartet wird
var _key_buttons := {}      # action -> Button
var _key_warn := {}         # action -> Label (Konflikt-Hinweis)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Ui.theme()
	var cc := Ui.overlay(self)
	var v := Ui.panel(cc, "Einstellungen")
	v.custom_minimum_size = Vector2(900, 0)
	var tabs := TabContainer.new()
	tabs.custom_minimum_size = Vector2(880, 540)
	v.add_child(tabs)
	_tabs = tabs
	# --- Spiel
	var g := _page(tabs, "Spiel")
	var name_edit := LineEdit.new()
	name_edit.text = Settings.player_name
	name_edit.max_length = 20
	name_edit.text_changed.connect(func(t): Settings.player_name = t.strip_edges() if t.strip_edges() != "" else "Spieler")
	_row(g, "Spielername", name_edit)
	_slider(g, "Mausempfindlichkeit", 0.02, 0.5, 0.01, Settings.mouse_sensitivity, func(x): Settings.mouse_sensitivity = x)
	_slider(g, "Sichtfeld (FOV)", 60, 110, 1, Settings.fov, func(x): Settings.fov = x)
	var vm := OptionButton.new()
	for t in ["Ego-Ansicht", "Third-Person von hinten", "Third-Person von vorne"]:
		vm.add_item(t)
	vm.selected = Settings.view_mode
	vm.item_selected.connect(func(i):
		Settings.view_mode = i
		Settings.save_settings()
		var w = get_tree().get_first_node_in_group("world")
		if w and w.local_player:
			w.local_player.set_view_mode(i))
	_row(g, "Ansicht (Taste %s schaltet durch)" % Settings.key_name("view_toggle"), vm)
	_build_console(g)
	# --- Grafik
	var gr := _page(tabs, "Grafik")
	_check(gr, "Vollbild", Settings.fullscreen, func(b): Settings.fullscreen = b)
	_check(gr, "VSync", Settings.vsync, func(b): Settings.vsync = b)
	var sh := OptionButton.new()
	for s in ["Aus", "Mittel", "Hoch"]:
		sh.add_item(s)
	sh.selected = Settings.shadows
	sh.item_selected.connect(func(i): Settings.shadows = i)
	_row(gr, "Schatten (ab nächster Welt)", sh)
	var fps := OptionButton.new()
	var fps_vals := [60, 120, 144, 165, 0]
	for f in fps_vals:
		fps.add_item("Unbegrenzt" if f == 0 else str(f))
	fps.selected = maxi(0, fps_vals.find(Settings.max_fps))
	fps.item_selected.connect(func(i): Settings.max_fps = fps_vals[i])
	_row(gr, "FPS-Limit", fps)
	var q := OptionButton.new()
	for t in ["Standard (wie im Original)", "Realistisch (indirektes Licht, Spiegelungen, Lichtstrahlen)"]:
		q.add_item(t)
	q.selected = Settings.quality
	q.item_selected.connect(func(i): Settings.quality = i; Settings.apply(); Settings.save_settings())
	_row(gr, "Grafikqualität", q)
	_check(gr, "Globale Beleuchtung SDFGI (nur Realistisch, kostet FPS)", Settings.sdfgi, func(b): Settings.sdfgi = b)
	var up := OptionButton.new()
	for t in ["Aus", "AMD FSR 1.0", "AMD FSR 2.2 (empfohlen, wie DLSS)"]:
		up.add_item(t)
	up.selected = Settings.upscaler
	up.item_selected.connect(func(i):
		Settings.upscaler = i
		if i == 2 and Settings.render_scale > 0.8:
			Settings.render_scale = 0.77   # FSR-2-„Qualität“
		Settings.apply()
		Settings.save_settings())
	_row(gr, "Hochskalierung", up)
	var aa := OptionButton.new()
	for t in ["Aus", "FXAA", "TAA", "MSAA 4×"]:
		aa.add_item(t)
	aa.selected = Settings.antialias
	aa.item_selected.connect(func(i): Settings.antialias = i; Settings.apply(); Settings.save_settings())
	_row(gr, "Kantenglättung (bei FSR 2.2 automatisch)", aa)
	_slider(gr, "Renderauflösung", 0.5, 1.0, 0.01, Settings.render_scale, func(x): Settings.render_scale = x)
	# --- Audio
	var au := _page(tabs, "Audio")
	_check(au, "Ton an", Settings.sound_on, func(b): Settings.sound_on = b)
	_slider(au, "Gesamtlautstärke", 0.0, 1.0, 0.05, Settings.master_volume, func(x): Settings.master_volume = x; Settings.apply_audio())
	_slider(au, "Effekte", 0.0, 1.0, 0.05, Settings.sfx_volume, func(x): Settings.sfx_volume = x; Settings.apply_audio(); Sfx.play("click", 0.0))
	_slider(au, "Stimmen (Zurufe)", 0.0, 1.0, 0.05, Settings.voice_volume, func(x): Settings.voice_volume = x; Settings.apply_audio())
	_slider(au, "Musik", 0.0, 1.0, 0.05, Settings.music_volume, func(x): Settings.music_volume = x; Settings.apply_audio())
	au.add_child(Ui.label("0 = stumm. Gilt sofort; gespeichert beim Schließen.", 13, Color(0.5, 0.4, 0.3)))
	# --- Steuerung (Tasten belegen) und Hilfe
	_build_controls(_page(tabs, "Steuerung"))
	_build_help(_page(tabs, "Hilfe"))
	if open_tab != "":
		for i in tabs.get_tab_count():
			if tabs.get_tab_title(i) == open_tab:
				tabs.current_tab = i
	v.add_child(Ui.button("Zurück", _close))

func _page(tabs: TabContainer, title: String) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.name = title
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(sc)
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.add_theme_constant_override("margin_left", 12)
	m.add_theme_constant_override("margin_right", 16)
	m.add_theme_constant_override("margin_top", 12)
	m.add_theme_constant_override("margin_bottom", 12)
	sc.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	m.add_child(v)
	return v

func _row(parent: Control, text: String, ctrl: Control) -> void:
	var h := HBoxContainer.new()
	var l := Ui.label(text)
	l.custom_minimum_size.x = 260
	h.add_child(l)
	ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(ctrl)
	parent.add_child(h)

func _slider(parent: Control, text: String, mn: float, mx: float, step: float, val: float, cb: Callable) -> void:
	var s := HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = step
	s.value = val
	s.custom_minimum_size.x = 220
	var vl := Ui.label(str(snappedf(val, step)))
	s.value_changed.connect(func(x):
		vl.text = str(snappedf(x, step))
		cb.call(x)
		Settings.apply())
	var h := HBoxContainer.new()
	h.add_child(s)
	h.add_child(vl)
	_row(parent, text, h)

func _check(parent: Control, text: String, val: bool, cb: Callable) -> void:
	var c := CheckBox.new()
	c.button_pressed = val
	c.toggled.connect(func(b):
		cb.call(b)
		Settings.apply())
	_row(parent, text, c)

func _close() -> void:
	Settings.save_settings()
	Settings.apply()
	closed.emit()
	queue_free()

# --- Konsole (0.9.9) -------------------------------------------------------------------
## Nur der Host schaltet die Konsole für Gäste an oder aus (er selbst darf ab 0.9.11 immer). Im Hauptmenü gilt der Schalter für Spiele, die man selbst hostet.
func _build_console(g: VBoxContainer) -> void:
	var w = get_tree().get_first_node_in_group("world") if is_inside_tree() else null
	var host: bool = w == null or w.is_server()
	var cb := CheckBox.new()
	cb.name = "ConsoleToggle"
	cb.button_pressed = bool(w.console_on) if w else Settings.console_enabled
	cb.disabled = not host
	cb.toggled.connect(func(b):
		Settings.console_enabled = b
		Settings.save_settings()
		if w and w.is_server():
			w.set_console(b))
	_row(g, "Konsole für Gäste erlauben (nur der Host)", cb)
	var info := "Der Host öffnet die Konsole immer mit %s. Ist der Schalter an, dürfen auch alle Gäste sie benutzen. Jeder Befehl, der etwas ändert, erscheint für alle im Ereignisfeld. Gedacht für den Notfall, wenn etwas verbuggt ist." % _k("console")
	if not host:
		info = "Nur der Host kann die Konsole für Gäste freigeben. Gerade ist sie für Gäste [b]%s[/b]." % ("an" if bool(w.console_on) else "aus")
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.custom_minimum_size.x = 820
	rt.add_theme_font_size_override("normal_font_size", 14)
	rt.add_theme_font_size_override("bold_font_size", 14)
	rt.text = info + "

[b]Befehle[/b] (auch in docs/KONSOLE.md):
" + ConsoleCmd.help_bbcode()
	g.add_child(rt)

# --- Steuerung ------------------------------------------------------------------------
func _build_controls(p: VBoxContainer) -> void:
	p.add_theme_constant_override("separation", 6)
	p.add_child(Ui.label("Klick auf eine Taste und drück dann die neue Taste oder Maustaste. Esc bricht ab.", 14))
	for pair in Settings.BINDABLE:
		var action: String = pair[0]
		var h := HBoxContainer.new()
		var l := Ui.label(pair[1], 15)
		l.custom_minimum_size.x = 380
		h.add_child(l)
		var b := Button.new()
		b.custom_minimum_size = Vector2(170, 30)
		b.pressed.connect(func(): _start_wait(action))
		h.add_child(b)
		var warn := Ui.label("", 12, Color(1.0, 0.6, 0.4))
		h.add_child(warn)
		p.add_child(h)
		_key_buttons[action] = b
		_key_warn[action] = warn
	var reset := Ui.button("Alle Tasten auf Standard zurücksetzen", func():
		_wait_action = ""
		Settings.reset_keys()
		_refresh_keys())
	p.add_child(reset)
	_refresh_keys()

func _refresh_keys() -> void:
	for a in _key_buttons:
		var b: Button = _key_buttons[a]
		b.text = "… Taste drücken …" if a == _wait_action else Settings.key_name(a)
		var c := Settings.conflicts(a)
		(_key_warn[a] as Label).text = ("auch: " + ", ".join(c)) if c.size() > 0 else ""

func _start_wait(action: String) -> void:
	_wait_action = action
	_refresh_keys()

func _input(event: InputEvent) -> void:
	if _wait_action == "":
		return
	var code := 0
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE and _wait_action != "pause":
			_wait_action = ""
			_refresh_keys()
			get_viewport().set_input_as_handled()
			return
		code = int(event.physical_keycode) if event.physical_keycode != 0 else int(event.keycode)
		# 0.9.11: gehaltene Umschalter mitnehmen (z. B. Strg+K), aber nicht bei der Umschalttaste selbst
		if not code in [KEY_CTRL, KEY_ALT, KEY_SHIFT, KEY_META]:
			if event.ctrl_pressed:
				code |= KEY_MASK_CTRL
			if event.alt_pressed:
				code |= KEY_MASK_ALT
			if event.shift_pressed:
				code |= KEY_MASK_SHIFT
	elif event is InputEventMouseButton and event.pressed:
		code = -int(event.button_index)
	if code == 0:
		return
	get_viewport().set_input_as_handled()
	var a := _wait_action
	_wait_action = ""
	Settings.rebind(a, code)
	_refresh_keys()

# --- Hilfe ------------------------------------------------------------------------------
func _build_help(p: VBoxContainer) -> void:
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.custom_minimum_size.x = 820
	rt.add_theme_font_size_override("normal_font_size", 15)
	rt.add_theme_font_size_override("bold_font_size", 15)
	rt.text = help_text()
	p.add_child(rt)

static func _k(action: String) -> String:
	return "[color=#f3c45a][%s][/color]" % Settings.key_name(action)

static func help_text() -> String:
	var h := func(t: String) -> String: return "\n[font_size=20][color=#f5d68a]%s[/color][/font_size]\n" % t
	var t := ""
	t += h.call("Worum geht es?")
	t += "Ihr baut gemeinsam eine Pyramide aus [b]23.426 Ziegeln[/b] in 26 Schichten. Jeder Ziegel, den jemand auf die Pyramide setzt, bringt [b]Münzen in die Teamkasse[/b] – höhere Schichten bringen mehr. Mit den Münzen kauft ihr Baupläne, Verbesserungen und Shabti-Helfer. Nach der ersten fertigen Pyramide gibt es im Hauptmenü die Große Pyramide (105.995 Ziegel).\n"
	t += h.call("So entsteht ein Ziegel")
	t += "1. [b]Lehm holen:[/b] Lehmschale nehmen %s, am Lehmhaufen am Nil %s gedrückt halten.\n" % [_k("tool_bowl"), _k("primary")]
	t += "2. [b]Form füllen:[/b] Am Formgestell mit %s Lehm in eine leere Form gießen.\n" % _k("primary")
	t += "3. [b]Trocknen:[/b] Die Form trocknet von allein. Schneller geht es mit Pusten (leere Hände %s, dann %s), Ventilator, Brennofen oder der Sonnensäule.\n" % [_k("tool_hands"), _k("secondary")]
	t += "4. [b]Herausnehmen:[/b] Ist die Form hell, nimm den Ziegel mit leeren Händen und %s. Eine Ziegelkiste direkt neben dem Regal sammelt fertige Ziegel von selbst.\n" % _k("primary")
	t += h.call("Pyramide bauen")
	t += "Zeig mit Ziegeln in der Hand auf ein freies Feld der Pyramide – die Vorschau zeigt, wo der Ziegel landet – und drück %s. Du kannst überall auf der Pyramide setzen, auch auf höheren Ebenen, wenn die Schicht darunter noch Lücken hat. Zeigst du auf die Oberkante einer Stufe, rastet der Ziegel eine Reihe weiter innen ein, denn dort beginnt die nächste Ebene. Gegen eine Stufe laufen = hochklettern. %s wirft einen Ziegel (auch zu Freunden), %s lässt ihn fallen.\n" % [_k("primary"), _k("secondary"), _k("drop")]
	t += h.call("Hitze und Schatten")
	t += "Oben rechts steht, ob du [b]in der Sonne[/b] oder [b]im Schatten[/b] bist. In der Sonne steigt deine Hitze, bei 100 %% kippst du kurz um. Abkühlen: im Schatten stehen (Schattentuch, Pyramide, Schattenhütte), am Wasserkrug trinken %s (−20 %% Hitze, alle 2 Minuten) oder auf der Ruhematte ein Nickerchen machen. In der [b]Schattenhütte[/b] hinsetzen %s kühlt doppelt so schnell.\n" % [_k("interact"), _k("interact")]
	t += "In der [b]Teeküche[/b] (Ausruhen & Trainieren, 150) braust du Getränke: %s, zwei Zutaten aus dem Teamvorrat wählen (Wasser kostet nichts), dann gießen – %s Zutat 1, %s Zutat 2, Leertaste fertig. Füll bis zum Strich und triff die Farbe des Musterglases, dann wird es gut. %s auf das Feuer facht es an. Fertig nimmst du mit %s das Tablett mit vier Gläsern, stellst es mit %s ab, und jeder trinkt mit %s ein Glas. Jedes Getränk wirkt ein paar Minuten (Segensleiste links), schlecht gemischte haben eine Nebenwirkung. Nach zwei Gläsern ist der Bauch voll. Neue Rezepte stehen nach dem ersten Brauen im Rezeptbuch. Das [b]Zwiebelwasser[/b] (Nilwasser mit Zwiebeln und Rettich vom Händler) lässt dich 3 Minuten lang 15 %% schneller klettern.
" % [_k("interact"), _k("primary"), _k("secondary"), _k("secondary"), _k("interact"), _k("primary"), _k("primary")]
	t += h.call("Stärker und schneller werden")
	t += "Im Fitnessstudio: [b]Hantelbank[/b] → Stärke (mehr Ziegel auf einmal tragen), [b]Laufband[/b] → Tempo. Mit %s starten, dann %s drücken, wenn die Nadel im goldenen Bereich ist. Treffer hintereinander geben eine Kombo und mehr XP. Upgrades mit %s.\n" % [_k("interact"), _k("primary"), _k("inspect")]
	t += h.call("Münzen, Werkbude und Baupläne")
	t += "Die Teamkasse gehört allen. An der [b]Werkbude[/b] %s gibt es Team-Verbesserungen (für alle) und eigene Upgrades. Mit dem Baumeisterhammer %s oder %s öffnet %s die [b]Baupläne[/b]: %s baut, %s dreht, %s gedrückt halten reißt ab. Neue Baupläne werden mit mehr gesetzten Ziegeln freigeschaltet.\n" % [_k("interact"), _k("tool_hammer"), _k("hammer_b"), _k("secondary"), _k("primary"), _k("rotate"), _k("demolish")]
	t += h.call("Shabti – eure Helfer")
	t += "Ab 400 Ziegeln öffnet der [b]Shabti-Markt[/b]. Auf drei Podesten stehen Shabti aus Ton, Fayence, Lapis oder [b]Gold[/b] – über jedem schwebt ein Schild mit Name, Preis und Eigenschaften. %s auf eine Figur kauft sie, und sie landet gleich in deinen Armen. %s setzt sie an einen Arbeitsplatz (Arbeitsposten, Polierstein, Maschinen, Gebetsmatten …). Am Polierstein arbeitet anfangs 1 Shabti; das Upgrade „Mannschaft“ gibt ihm einen zweiten Platz. Sie bekommen Lohn pro Minute aus der Teamkasse – ist sie leer, streiken sie. %s zeigt das Profil; dort kannst du eigene Shabti auch umbenennen.\n" % [_k("primary"), _k("primary"), _k("inspect")]
	t += "Am [b]Arbeitsposten[/b] stellst du im F-Fenster mit dem Regler [b]Arbeitsbereich[/b] ein, wie weit die Shabti vom Posten aus arbeiten (4 m bis zum gekauften Radius). Getragene Shabti bremsen dich etwas; mit „Kräftiger Bau“ zählt ein Shabti in den Armen wie zwei.\n"
	t += "Jeder Shabti im Markt kann eine Sache [b]besonders gut[/b] (★), z. B. Lehm doppelt so schnell schöpfen oder Ziegel schneller verbauen. Jeder Kauf macht die nächsten Shabti [b]18 % teurer[/b]. Ein gekaufter Platz bleibt leer, bis alle fünf Minuten neue Gesichter kommen. Wer nicht warten will, schlägt den [b]Gong[/b] am Stand: sofort drei neue Shabti, das erste Mal für 40 Münzen, danach jedes Mal teurer.\n"
	t += "Dazu haben Shabti [b]Eigenschaften[/b] (grün gut, rot schlecht): Manche lernen schneller, essen weniger oder heben die Stimmung am Platz, andere [b]nicken oft ein[/b], [b]stolpern[/b] mit vollem Korb oder vergessen, was sie tun wollten. Alle Eigenschaften stehen im Profil und in docs/SHABTI.md.\n"
	t += "[b]Antreiberpeitsche[/b] (jeder kauft seine eigene im Reiter „Spaß und Chaos“) %s: %s knallt – Shabti vor dir arbeiten 8 Sekunden lang 50 %% schneller. Übertreib es nicht: Wer in kurzer Zeit zu oft getroffen wird, [b]protestiert[/b] und legt die Arbeit kurz nieder. %s ruft dem Team etwas zu.\n" % [_k("tool_whip"), _k("primary"), _k("secondary")]
	t += h.call("Förderbänder und Antrieb")
	t += "Bänder legst du mit dem Hammer: %s gedrückt halten und ziehen. Rampen führen eine Stufe hoch, Splitter verteilen, Merger führen zusammen, Sortierer trennen nach Ziegelsorte. Maschinen mit Zahnrad brauchen [b]Antrieb[/b]: Handkurbel, Tretrad oder Strömungsrad, verbunden über Wellen. Jede Maschine braucht Kraft – reicht sie nicht, steht alles still. [b]Ton[/b] fährt als Klumpen (1 kg) auf Bändern: Lehmhaufen → Band → Lehmtrichter. Tonklumpen von einem Band landen in deiner Lehmschale. Der [b]Lehmbagger[/b] (ab 6.000 Ziegeln) gräbt am Ufer viel Ton und wirft ihn direkt in Formen und Lehmtrichter in der Nähe: Welle anschließen, dann einen Shabti hineinsetzen oder selbst mit %s antreiben. %s öffnet seine Verbesserungen.\n" % [_k("primary"), _k("interact"), _k("inspect")]
	t += "Mit %s auf ein Bauteil öffnest du ein Fenster mit Infos und – wo es welche gibt – Verbesserungen.\n" % _k("inspect")
	t += h.call("Bessere Ziegel")
	t += "Polieren ×2 Münzen, Glasieren ×5, Vergolden ×30. Schnitzen an der Ritzbank geht mit jeder Ziegelart und vervielfacht deren Wert je nach Qualität (×0,5 bei 0 %, ×3 bei 100 %): E drücken, die blasse Vorlage mit gedrückter Maustaste nachfahren, Mausrad wechselt den Meißel, Enter schließt ab. Linksklick legt bis zu 6 Ziegel ins Eingangsfach, Geschnitztes sammelt sich im Ausgangsfach (6) – ist es voll, erst Ziegel nehmen. Gold wäschst du an der Waschpfanne aus Ton (im Takt drücken) und schmilzt es in der Goldschmelze – heiß halten mit %s. Ein Band, das von der Waschpfanne wegführt, fährt die Splitter einzeln in eine Schatzkiste; ein Band, das hineinführt, bringt Tonklumpen. Zur Goldschmelze trägst du das Gold von Hand. Schleifrad, Fayenceofen, Musterpresse, Waschpfanne, Schüttelsieb und Goldschmelze, dazu Lehmtrichter, Lehmhaufen und Ziegelspeicher lassen sich mit %s verbessern (bezahlt das Team); an Ofen, Waschpfanne und Schüttelsieb helfen auch Shabti. Die Musterpresse prägt Ziegel mit 85–100 %% Qualität – je besser, desto mehr zählt die Hieroglyphen-Galerie am Ende. Mit etwas Glück trocknet in einer Form ein [b]goldener Ziegel[/b].\n" % [_k("secondary"), _k("inspect")]
	t += h.call("Spaß und Chaos")
	t += "Im Bauplan-Reiter „Spaß und Chaos“: Das [b]Weckhorn[/b] (ab 500 Ziegeln, %s) treibt eine Minute lang das ganze Team an – Formen trocknen und alle laufen schneller. [b]Miu[/b] (%s streicheln) schnurrt und lässt Formen in der Nähe schneller trocknen. Die [b]Palmenwippe[/b] (%s) schießt dich samt deinen Ziegeln hoch auf die Pyramide. [b]Wurfmaschinen[/b]: Die [b]Ziegelblide[/b] schleudert alle 5 s eine Salve aus 5 Ziegeln auf die Pyramide, der [b]Brieftaubenturm[/b] schickt alle 2 s eine Taube mit einem Ziegel los – beide füllst du von Hand (%s) oder per Band. Die [b]Lehmschleuder[/b] klatscht Ton auf alle leeren Formen in der Nähe auf einmal. Die [b]Tanztrommel[/b] hebst du mit %s auf; %s trommelt, und Shabti in der Nähe lassen alles fallen und tanzen Polonaise hinter dir her – nochmal %s, und sie bleiben stehen. In die [b]Prunksänfte[/b] (ab 400 Ziegeln) setzt du vier Shabti als Träger (%s mit einem Shabti in der Hand), dann steigst du mit %s ein. Du lenkst, die Träger laufen in ihrem Tempo; ein Peitschenknall treibt alle vier an – zu oft, und sie setzen dich ab. %s oder Leertaste: aussteigen. An der [b]Spiegelecke[/b] (Ausruhen & Trainieren) wählst du die Farbe deiner Handschuhe und Schuhe. Mit dem [b]Ziegelbrecher[/b] (Reiter „Pyramide“, einmal 150 Münzen) schlägst du einen Ziegel wieder heraus – er ist dann weg.\n" % [_k("interact"), _k("interact"), _k("interact"), _k("primary"), _k("interact"), _k("primary"), _k("primary"), _k("primary"), _k("interact"), _k("interact")]
	t += "Die [b]Stufenrampe[/b] (Reiter „Pyramide“, 25) ist drei Felder lang und steigt eine Stufe an; %s dreht sie beim Bauen in die Richtung, in die es hinaufgehen soll. Wer einen Wagen schiebt, kann nicht klettern – über Rampen kommt er trotzdem nach oben: Rampe hinauf, oben seitlich auf die nächste Stufe, dort die nächste Rampe in die Gegenrichtung (Zickzack).\n" % _k("rotate")
	t += "Das [b]Baugerüst[/b] (40) und das [b]breite Baugerüst[/b] (70) schaffen Platz auf der Pyramide: Zeig mit dem Hammer auf eine Stufe oder ihre Wand, dann hängt ein Holzdeck außen an dieser Stufenkante (2×2 bzw. 4×2 Felder). Darauf darfst du Bänder, Lager, Maschinen und Wurfgeräte stellen – auch halb auf der Stufe, halb auf dem Deck. Jedes weitere Gerüst kostet 8 % mehr. Abreißen geht erst, wenn das Deck leer ist und niemand darauf steht; die Kantenziegel darunter lassen sich so lange nicht wegmeißeln.\n"
	t += "[b]Gebäude versetzen:[/b] Halte %s auf einem Gebäude gedrückt (mit jedem Werkzeug), dann trägst du es – samt Inhalt. Vor dir zeigt eine Vorschau den neuen Platz: grün = frei, rot = blockiert. %s setzt es ab, %s dreht, %s gedrückt halten packt es ein (Münzen wie beim Abreißen). %s bleibt fürs Benutzen. Monumente, Händlerstände, Karren und Trommel bleiben stehen. Steht etwas auf Plätzen der aktuellen Schicht, wird es rot, und oben steht, was blockiert und wie du es wegbekommst.\n" % [_k("carry"), _k("primary"), _k("rotate"), _k("demolish"), _k("interact")]
	t += "Der [b]Schrägaufzug[/b] (Reiter „Pyramide“, ab 800 Ziegeln, 200) gehört direkt vor die unterste Schicht und dreht sich von selbst zur Pyramide. %s: einsteigen – der Käfig zieht dich die Stufen hinauf bis zur obersten fertigen Stufe davor, dann fährt er leer zurück. Was du trägst, fährt mit: Ziegel oder ein aufgehobenes Gebäude.\n" % [_k("interact")]
	t += "[b]Ton:[/b] Unter Einstellungen → Audio schaltest du den Ton ganz aus oder regelst Gesamtlautstärke, Effekte, Stimmen (Zurufe) und Musik einzeln – 0 ist stumm. Die Musik ist eine eigene, berechnete Melodie und läuft als Schleife.\n"
	t += h.call("Nil-Kai und Händler")
	t += "Ab 2.000 Ziegeln gibt es den Bauplan [b]Nil-Kai[/b] (1.500 Münzen, nur direkt am Flussufer, einer pro Team). Steht er, legt alle paar Minuten ein [b]Händlerboot[/b] an und bleibt 4 Minuten. Am Kai %s öffnest du sein Angebot: Nimm eine Karte an(Münzen sofort), dann bring die Waren von Hand (%s am Kai) oder per Förderband hin. Jeder Besuch bringt drei Karten, zum Beispiel Handschuhe (2 oder 4 Ziegel pro Klick), Wissen fürs ganze Team, Binsensohlen (schneller laufen), Zutaten für die Teeküche, den Bauplan für die Glutnadel oder einen [b]Segen[/b], der 10 Minuten wirkt (Shabti lernen schneller, schnellere Bänder oder heißere Öfen). Eine [b]Kiste Perlbrause[/b] stellt er an den Kai: sechs Flaschen für alle, mit Ziegeln läuft man schneller und schöpft mehr Lehm. Trägst du Kiste oder Tablett, schau einen Freund an und reich ihm mit %s etwas, mit %s trinkst du selbst. Manchmal bietet er die Mittagsglut oder die Goldfäustlinge gegen reine Münzen an, ganz ohne Waren – dafür wird es nach dem Kauf teurer. Was ihr schon habt, bietet er nicht mehr an. Den Kai kannst du wie andere Gebäude tragen und an einer anderen Stelle am Ufer absetzen – ein wartendes Boot wartet so lange.\n" % [_k("interact"), _k("primary"), _k("primary"), _k("rotate")]
	t += h.call("Die Spitze krönen")
	t += "Jede fertige Schicht bringt einen [b]Bonus[/b] fürs Team; er wächst mit der Spielerzahl (allein 80 %%, zu zweit etwa 106 %%, zu viert etwa 128 %%, ab fünf etwa 137 %% des Ziegelwerts der Schicht) und gilt auch für die Ziegel-Meilensteine. Der [b]Schlussstein[/b] kommt ganz zum Schluss: Wenn alles andere steht, steigen [b]alle[/b] auf den Gipfel (oben rechts: „ZUM GIPFEL 1 / 2“). Wer einen Ziegel in den Händen hat, zeigt auf die Spitze und drückt %s, gibt der Pyramide einen Namen und krönt sie. Ein goldener Schlussstein gibt extra Prestige, ebenso ein [b]Zierband[/b]: mindestens 20 geschnitzte Ziegel am Stück rund um den Außenrand einer Schicht. Danach zeigt die [b]Prestige-Tafel[/b], was ihr gebaut habt – später wieder über Esc → Prestige-Tafel. Zum Schluss kommt das [b]Mutterschiff[/b] und beamt das Lager hoch: %s halten und übers Lager ziehen hilft mit. Ist alles weg, hebt es ab.\n" % [_k("interact"), _k("primary")]
	t += h.call("Monumente")
	t += "Sonnensäule, Schakalwächter, Handwerkertor, Löwenwächter und Steinkönig gibt es je einmal pro Team. Füllt sie mit Ziegeln – ist eines voll, gilt sein [b]Segen für immer[/b] (z. B. schneller trocknen, mehr Münzen, mehr tragen). Bessere Ziegel geben einen stärkeren Segen. Vor jedem Monument liegen [b]Gebetsmatten[/b] (F: mehr Matten kaufen). Setzt dort Shabti ein: Sobald das Monument voll ist, knien sie und beten – das macht den Segen noch stärker.\n"
	t += "[b]Bauen:[/b] Die Vorschau zeigt grün, wo es passt, und rot mit Grund, wo nicht. Mittelklick mit dem Hammer auf ein Gebäude, Band oder eine Welle nimmt denselben Bauplan in derselben Drehung.\n"
	t += h.call("Zusammen spielen")
	t += "Host: [b]Neue Welt[/b] erstellen, dann Esc → [b]Freunde einladen[/b] und den Code weitergeben. Freunde: [b]Spiel beitreten[/b] und den Code eingeben. Alle brauchen dieselbe Spielversion. Klappt es nicht, hilft ein VPN wie Tailscale (Schritt für Schritt in HILFE.md im Spielordner).\n"
	t += h.call("Ton")
	t += "Mit %s schaltest du den Ton sofort aus und wieder an (wie der Schalter „Ton an“ unter Einstellungen → Audio). Lautstärken stellst du dort einzeln ein.\n" % _k("mute")
	t += h.call("Konsole (für den Notfall)")
	t += "Wenn etwas verbuggt ist, öffnet der Host die [b]Konsole[/b] mit %s, tippt einen Befehl und drückt Enter. Unter Einstellungen → Spiel kann er sie auch für alle Gäste freigeben. Alles, was etwas ändert, sehen alle im Ereignisfeld.
" % _k("console")
	t += ConsoleCmd.help_bbcode()
	t += h.call("Alle Tasten")
	for pair in Settings.BINDABLE:
		t += "%s  %s\n" % [_k(pair[0]), pair[1]]
	t += "Tasten ändern: Reiter [b]Steuerung[/b].\n"
	return t

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_close()
