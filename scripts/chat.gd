extends Panel
class_name ShadowChat
## Welt-Chat (Version 1.1). Chat-Log + Eingabe + Senden.
## Spieler-Nachrichten (weiß), System-Nachrichten (gold).
## Befehl: /hilfe zeigt die Chat-Hilfe. Gilden-Chat kommt mit Gilde (v1.3).
## (Echter Multiplayer-Chat mit anderen Spielern braucht später einen Server.)
## Hinweis: RichTextLabel.text spiegelt append_text() NICHT wider (Godot 4.3).
## Darum werden die Zeilen in _lines gehalten; get_parsed_text() liest den Inhalt.

const MAX_LINES := 100

var _lines: Array[String] = []
## Aktiver Titel des Spielers (aus Erfolgen). Steht vor dem Namen im Chat.
var player_title := ""

@onready var _log: RichTextLabel = $VBox/ChatLog
@onready var _input: LineEdit = $VBox/InputRow/ChatInput
@onready var _send: Button = $VBox/InputRow/SendButton

func _ready() -> void:
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_send.pressed.connect(_on_send)
	_input.text_submitted.connect(_on_send_text)
	add_system("Willkommen im Schatten-Reich, Bruda!")
	add_system("Tippe /hilfe für Chat-Befehle.")

func add_message(sender: String, text: String, color: Color = Color(1, 1, 1)) -> void:
	var hex := color.to_html(false)
	_push_line("[color=#%s][b]%s:[/b] %s[/color]\n" % [hex, sender, text])

func add_system(text: String) -> void:
	_push_line("[color=#ffd25a][b]System:[/b] %s[/color]\n" % text)

func _push_line(bbcode_line: String) -> void:
	_lines.append(bbcode_line)
	_log.append_text(bbcode_line)
	if _lines.size() > MAX_LINES:
		_lines = _lines.slice(_lines.size() - MAX_LINES)
		_rebuild_log()

func _rebuild_log() -> void:
	_log.clear()
	for line in _lines:
		_log.append_text(line)

## Für Tests + Suche: enthält der Chat diesen Text? (ohne BBCode-Tags)
func has_text(needle: String) -> bool:
	return _log.get_parsed_text().contains(needle)

func _on_send() -> void:
	_on_send_text(_input.text)

func _on_send_text(text: String) -> void:
	var msg := text.strip_edges()
	if msg.is_empty():
		return
	_input.text = ""
	if msg == "/hilfe":
		add_system("Befehle: /hilfe = diese Hilfe. Welt-Chat: einfach tippen + Senden.")
		return
	if msg.begins_with("/"):
		add_system("Unbekannter Befehl. Tippe /hilfe.")
		return
	var display_name := "Brudi"
	if not player_title.is_empty():
		display_name = "[%s] Brudi" % player_title
	add_message(display_name, msg, Color(0.75, 0.85, 1.0))
