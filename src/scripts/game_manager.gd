class_name GameManager extends Control

@onready var play_button: Button = $SafeMargin/CenterContainer/MenuButtons/PlayButton
@onready var help_button: Button = $SafeMargin/CenterContainer/MenuButtons/HelpButton
@onready var exit_button: Button = $SafeMargin/CenterContainer/MenuButtons/ExitButton
@onready var menu_title_label: Label = $SafeMargin/CenterContainer/MenuButtons/MenuTitle
@onready var menu_buttons_container: VBoxContainer = $SafeMargin/CenterContainer/MenuButtons
@onready var help_panel: MarginContainer = $HelpPanel
@onready var help_card: PanelContainer = $HelpPanel/HelpCenter/HelpCard
@onready var help_title: Label = $HelpPanel/HelpCenter/HelpCard/HelpContent/HelpTitle
@onready var help_text: RichTextLabel = $HelpPanel/HelpCenter/HelpCard/HelpContent/HelpScroll/HelpText
@onready var help_close_button: Button = $HelpPanel/HelpCenter/HelpCard/HelpContent/HelpCloseButton
@onready var menu_panel: CenterContainer = $SafeMargin/CenterContainer
@onready var setup_panel: MarginContainer = $SetupPanel
@onready var setup_content: VBoxContainer = $SetupPanel/CenterContainer/SetupContent
@onready var player_rows_scroll: ScrollContainer = $SetupPanel/CenterContainer/SetupContent/PlayerRowsScroll
@onready var setup_title_label: Label = $SetupPanel/CenterContainer/SetupContent/Title
@onready var player_count_label: Label = $SetupPanel/CenterContainer/SetupContent/PlayerCountRow/PlayerCountLabel
@onready var player_count_row: GridContainer = $SetupPanel/CenterContainer/SetupContent/PlayerCountRow
@onready var decrease_players_button: Button = $SetupPanel/CenterContainer/SetupContent/PlayerCountRow/DecreasePlayersButton
@onready var increase_players_button: Button = $SetupPanel/CenterContainer/SetupContent/PlayerCountRow/IncreasePlayersButton
@onready var player_count_value: Label = $SetupPanel/CenterContainer/SetupContent/PlayerCountRow/PlayerCountValue
@onready var setup_actions: GridContainer = $SetupPanel/CenterContainer/SetupContent/SetupActions
@onready var back_button: Button = $SetupPanel/CenterContainer/SetupContent/SetupActions/BackButton
@onready var start_button: Button = $SetupPanel/CenterContainer/SetupContent/SetupActions/StartButton
@onready var game_panel: MarginContainer = $GamePanel
@onready var pile_overlay: Control = $GamePanel/PileOverlay
@onready var turn_label: Label = $GamePanel/GameContent/TurnLabel
@onready var status_label: Label = $GamePanel/GameContent/StatusLabel
@onready var player_pile_card: TextureRect = $GamePanel/GameContent/CardsRow/PileColumn/PlayerPileCard
@onready var player_pile_count: Label = $GamePanel/GameContent/CardsRow/PileColumn/PlayerPileCount
@onready var center_placeholder: PanelContainer = $GamePanel/PileOverlay/CenterPlaceholder
@onready var center_card: TextureRect = $GamePanel/PileOverlay/CenterCard
@onready var player_counts: Label = $GamePanel/GameContent/PlayerCounts
@onready var round_result_panel: MarginContainer = $RoundResultPanel
@onready var round_result_card: PanelContainer = $RoundResultPanel/RoundResultCenter/RoundResultCard
@onready var round_result_label: Label = $RoundResultPanel/RoundResultCenter/RoundResultCard/RoundResultContent/RoundResultLabel
@onready var round_result_title: Label = $RoundResultPanel/RoundResultCenter/RoundResultCard/RoundResultContent/RoundResultTitle
@onready var next_round_button: Button = $RoundResultPanel/RoundResultCenter/RoundResultCard/RoundResultContent/NextRoundButton
@onready var round_result_menu_button: Button = $RoundResultPanel/RoundResultCenter/RoundResultCard/RoundResultContent/RoundResultMenuButton
@onready var victory_panel: MarginContainer = $VictoryPanel
@onready var victory_card: PanelContainer = $VictoryPanel/VictoryCenter/VictoryCard
@onready var victory_title: Label = $VictoryPanel/VictoryCenter/VictoryCard/VictoryContent/VictoryTitle
@onready var victory_label: Label = $VictoryPanel/VictoryCenter/VictoryCard/VictoryContent/VictoryLabel
@onready var play_again_button: Button = $VictoryPanel/VictoryCenter/VictoryCard/VictoryContent/PlayAgainButton
@onready var victory_menu_button: Button = $VictoryPanel/VictoryCenter/VictoryCard/VictoryContent/VictoryMenuButton
@onready var exit_match_button: Button = $ExitMatchButton
@onready var cpu_timer: Timer = $CpuTimer
@onready var round_result_timer: Timer = $RoundResultTimer
@onready var tap_timer: Timer = $TapTimer

var player_count: int = 2
var player_rows: Array[GridContainer] = []
var player_type_options: Array[OptionButton] = []
var cpu_difficulty_options: Array[OptionButton] = []
var player_types: Array[String] = []
var cpu_difficulties: Array[String] = []
var player_piles: Array = []
var player_active: Array[bool] = []
var player_pile_panels: Array[PanelContainer] = []
var player_pile_labels: Array[Label] = []
var player_pile_card_rects: Array[TextureRect] = []
var player_pile_count_labels: Array[Label] = []
var player_pile_status_labels: Array[Label] = []
var center_pile: Array = []
var active_index: int = 0
var in_penalty: bool = false
var penalty_owner: int = -1
var penalty_remaining: int = 0
var game_finished: bool = false
var pending_round_owner: int = -1
var pending_collected_count: int = 0
var tapet_active: bool = false
var pending_false_tap: bool = false
var pending_valid_tap: bool = false
var pending_cpu_tap_index: int = -1
var pending_penalty_owner: int = -1
var victory_sound_player: AudioStreamPlayer
var false_tap_sound_player: AudioStreamPlayer

var online_socket: WebSocketPeer
var online_connected: bool = false
var online_mode: bool = false
var online_lobby_panel: MarginContainer
var online_name_edit: LineEdit
var online_code_edit: LineEdit
var online_status_label: Label
var online_start_button: Button
var online_ready_button: Button
var online_room_code_label: Label
var online_seat: int = -1
var online_host_seat: int = -1
var online_in_room: bool = false

var suit_names: Array[String] = ["bastos", "copes", "espases", "oros"]
var card_back_texture: Texture2D
var card_sound_player: AudioStreamPlayer

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	help_button.pressed.connect(_on_help_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	help_close_button.pressed.connect(_on_help_close_pressed)
	decrease_players_button.pressed.connect(_on_decrease_players_pressed)
	increase_players_button.pressed.connect(_on_increase_players_pressed)
	back_button.pressed.connect(_on_setup_back_pressed)
	start_button.pressed.connect(_on_start_pressed)
	next_round_button.pressed.connect(_on_next_round_pressed)
	play_again_button.pressed.connect(_on_play_again_pressed)
	victory_menu_button.pressed.connect(_on_exit_match_pressed)
	exit_match_button.pressed.connect(_on_exit_match_pressed)
	round_result_menu_button.pressed.connect(_on_exit_match_pressed)
	cpu_timer.timeout.connect(_on_cpu_timer_timeout)
	round_result_timer.timeout.connect(_on_round_result_timer_timeout)
	tap_timer.timeout.connect(_on_cpu_tap_timer_timeout)
	resized.connect(_on_ui_resized)
	center_card.gui_input.connect(_on_center_pile_gui_input)
	center_card.mouse_filter = Control.MOUSE_FILTER_STOP
	pile_overlay.resized.connect(_update_player_pile_panels)
	var placeholder_style: StyleBoxFlat = StyleBoxFlat.new()
	placeholder_style.bg_color = Color(0.0, 0.0, 0.0, 0.08)
	placeholder_style.border_width_left = 3
	placeholder_style.border_width_top = 3
	placeholder_style.border_width_right = 3
	placeholder_style.border_width_bottom = 3
	placeholder_style.border_color = Color(0.95, 0.88, 0.68, 0.55)
	placeholder_style.corner_radius_top_left = 14
	placeholder_style.corner_radius_top_right = 14
	placeholder_style.corner_radius_bottom_left = 14
	placeholder_style.corner_radius_bottom_right = 14
	center_placeholder.add_theme_stylebox_override("panel", placeholder_style)
	card_back_texture = load("res://assets/cards/spanish/reverso.png")
	player_pile_card.texture = card_back_texture
	_set_empty_center_pile()
	center_card.visible = true
	card_sound_player = AudioStreamPlayer.new()
	card_sound_player.name = "CardSoundPlayer"
	var card_sound_generator: AudioStreamGenerator = AudioStreamGenerator.new()
	card_sound_generator.mix_rate = 22050.0
	card_sound_generator.buffer_length = 0.1
	card_sound_player.stream = card_sound_generator
	card_sound_player.volume_db = -8.0
	add_child(card_sound_player)
	victory_sound_player = AudioStreamPlayer.new()
	victory_sound_player.name = "VictorySoundPlayer"
	var victory_sound_generator: AudioStreamGenerator = AudioStreamGenerator.new()
	victory_sound_generator.mix_rate = 22050.0
	victory_sound_generator.buffer_length = 1.25
	victory_sound_player.stream = victory_sound_generator
	victory_sound_player.volume_db = -6.0
	add_child(victory_sound_player)
	false_tap_sound_player = AudioStreamPlayer.new()
	false_tap_sound_player.name = "FalseTapSoundPlayer"
	var false_tap_sound_generator: AudioStreamGenerator = AudioStreamGenerator.new()
	false_tap_sound_generator.mix_rate = 22050.0
	false_tap_sound_generator.buffer_length = 0.55
	false_tap_sound_player.stream = false_tap_sound_generator
	false_tap_sound_player.volume_db = -4.0
	add_child(false_tap_sound_player)

	var result_style: StyleBoxFlat = StyleBoxFlat.new()
	result_style.bg_color = Color("#f7f1df")
	result_style.border_width_left = 3
	result_style.border_width_top = 3
	result_style.border_width_right = 3
	result_style.border_width_bottom = 3
	result_style.border_color = Color("#b89b5e")
	result_style.corner_radius_top_left = 18
	result_style.corner_radius_top_right = 18
	result_style.corner_radius_bottom_left = 18
	result_style.corner_radius_bottom_right = 18
	result_style.content_margin_left = 24
	result_style.content_margin_top = 24
	result_style.content_margin_right = 24
	result_style.content_margin_bottom = 24
	round_result_card.add_theme_stylebox_override("panel", result_style)
	round_result_title.add_theme_color_override("font_color", Color("#222222"))
	round_result_label.add_theme_color_override("font_color", Color("#222222"))
	victory_card.add_theme_stylebox_override("panel", result_style)
	victory_title.add_theme_color_override("font_color", Color("#222222"))
	victory_label.add_theme_color_override("font_color", Color("#222222"))
	_style_help_panel()
	_style_main_menu()

	for i in range(4):
		var row: GridContainer = get_node(
			"SetupPanel/CenterContainer/SetupContent/PlayerRowsScroll/PlayerRows/Player%dRow" % (i + 1)
		)
		var options: OptionButton = row.get_node("Player%dType" % (i + 1))
		options.clear()
		options.add_item("Humà")
		options.add_item("CPU")
		options.selected = 0 if i == 0 else 1

		var difficulty: OptionButton = row.get_node("Player%dDifficulty" % (i + 1))
		difficulty.clear()
		difficulty.add_item("Fàcil")
		difficulty.add_item("Normal")
		difficulty.add_item("Difícil")
		difficulty.selected = 1
		difficulty.visible = i > 0

		options.item_selected.connect(_on_player_type_selected.bind(i, difficulty))
		player_rows.append(row)
		player_type_options.append(options)
		cpu_difficulty_options.append(difficulty)

	_style_setup_menu()
	_apply_responsive_ui()
	_update_player_count()
	_create_player_pile_panels()

	if OS.has_feature("web"):
		exit_button.visible = false

	_create_online_ui()

func _process(_delta: float) -> void:
	if online_socket == null:
		return
	online_socket.poll()
	var state: WebSocketPeer.State = online_socket.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		if not online_connected:
			online_connected = true
			online_status_label.text = "Connectat."
		while online_socket.get_available_packet_count() > 0:
			var packet: PackedByteArray = online_socket.get_packet()
			var message: Variant = JSON.parse_string(packet.get_string_from_utf8())
			if message is Dictionary:
				_apply_online_message(message)
	elif state == WebSocketPeer.STATE_CLOSING:
		return
	elif state == WebSocketPeer.STATE_CLOSED:
		if online_connected:
			online_connected = false
			online_status_label.text = "Desconnectat del servidor."

func _create_online_ui() -> void:
	var online_button: Button = Button.new()
	online_button.text = ""
	online_button.icon = load("res://assets/icons/online_button.png")
	online_button.expand_icon = true
	online_button.icon_alignment = 1
	online_button.custom_minimum_size = Vector2(240, 72)
	online_button.tooltip_text = "Crear o unir-se a una partida en línia"
	online_button.pressed.connect(_on_online_menu_pressed)
	menu_buttons_container.add_child(online_button)
	menu_buttons_container.move_child(online_button, 2)
	_style_main_menu_button(online_button, Color("#6d4bb1"), Color("#8564c4"))

	online_lobby_panel = MarginContainer.new()
	online_lobby_panel.visible = false
	online_lobby_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(online_lobby_panel)

	var center: CenterContainer = CenterContainer.new()
	online_lobby_panel.add_child(center)
	var content: VBoxContainer = VBoxContainer.new()
	content.custom_minimum_size = Vector2(360, 0)
	content.add_theme_constant_override("separation", 12)
	center.add_child(content)

	var title: Label = Label.new()
	title.text = "Multijugador en línia"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	content.add_child(title)

	online_name_edit = LineEdit.new()
	online_name_edit.placeholder_text = "Nom del jugador"
	online_name_edit.max_length = 24
	online_name_edit.text = "Jugador"
	content.add_child(online_name_edit)

	var create_button: Button = Button.new()
	create_button.text = "Crear sala"
	create_button.pressed.connect(_on_online_create_pressed)
	content.add_child(create_button)

	online_code_edit = LineEdit.new()
	online_code_edit.placeholder_text = "Codi de 6 caràcters"
	online_code_edit.max_length = 6
	content.add_child(online_code_edit)

	var join_button: Button = Button.new()
	join_button.text = "Unir-se"
	join_button.pressed.connect(_on_online_join_pressed)
	content.add_child(join_button)

	online_room_code_label = Label.new()
	online_room_code_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(online_room_code_label)

	online_status_label = Label.new()
	online_status_label.text = ""
	online_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	online_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(online_status_label)

	var ready_row: HBoxContainer = HBoxContainer.new()
	ready_row.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_child(ready_row)

	online_ready_button = Button.new()
	online_ready_button.text = "Preparat"
	online_ready_button.pressed.connect(_on_online_ready_pressed)
	ready_row.add_child(online_ready_button)

	online_start_button = Button.new()
	online_start_button.text = "Començar"
	online_start_button.pressed.connect(_on_online_start_pressed)
	ready_row.add_child(online_start_button)

	var lobby_back_button: Button = Button.new()
	lobby_back_button.text = "Tornar"
	lobby_back_button.pressed.connect(_on_online_back_pressed)
	content.add_child(lobby_back_button)

	online_ready_button.visible = false
	online_start_button.visible = false

func _online_server_url() -> String:
	var url: String = str(ProjectSettings.get_setting("multiplayer/websocket_url", "ws://localhost:8080"))
	if url.is_empty():
		url = "ws://localhost:8080"
	return url

func _connect_online() -> void:
	if online_socket != null and online_connected:
		return
	online_socket = WebSocketPeer.new()
	online_status_label.text = "Connectant..."
	var error: Error = online_socket.connect_to_url(_online_server_url())
	if error != OK:
		online_status_label.text = "No s'ha pogut connectar."

func _send_online(action: Dictionary) -> void:
	if online_socket == null or not online_connected:
		_connect_online()
		await get_tree().create_timer(0.25).timeout
	if online_socket == null or not online_connected:
		online_status_label.text = "El servidor no està disponible."
		return
	var packet: String = JSON.stringify(action)
	online_socket.send_text(packet)

func _on_online_menu_pressed() -> void:
	menu_panel.visible = false
	setup_panel.visible = false
	online_lobby_panel.visible = true
	online_mode = true
	online_status_label.text = ""
	_connect_online()

func _on_online_create_pressed() -> void:
	await _send_online({"action": "create", "name": online_name_edit.text})

func _on_online_join_pressed() -> void:
	if online_code_edit.text.strip_edges().is_empty():
		online_status_label.text = "Introdueix el codi de la sala."
		return
	await _send_online({
		"action": "join",
		"name": online_name_edit.text,
		"code": online_code_edit.text,
	})

func _on_online_ready_pressed() -> void:
	await _send_online({"action": "ready"})

func _on_online_start_pressed() -> void:
	await _send_online({"action": "start"})

func _on_online_back_pressed() -> void:
	if online_in_room:
		await _send_online({"action": "leave"})
	online_in_room = false
	online_mode = false
	online_lobby_panel.visible = false
	menu_panel.visible = true

func _apply_online_message(message: Dictionary) -> void:
	if message.get("type") == "error":
		online_status_label.text = str(message.get("message", "Error desconegut"))
		return
	if message.get("type") != "snapshot":
		return

	online_in_room = true
	online_seat = int(message.get("seat", -1))
	online_host_seat = int(message.get("host_seat", -1))
	var phase: String = str(message.get("phase", "lobby"))
	var code: String = str(message.get("code", ""))
	online_room_code_label.text = "Sala: %s" % code

	if phase == "lobby":
		online_ready_button.visible = true
		online_start_button.visible = online_seat == online_host_seat
		game_panel.visible = false
		online_lobby_panel.visible = true
		var lobby_text: Array[String] = []
		for player_value in message.get("players", []):
			if player_value is Dictionary:
				var player: Dictionary = player_value
				lobby_text.append("%s%s" % [
					str(player.get("name", "Jugador")),
					" (preparat)" if bool(player.get("ready", false)) else "",
				])
		online_status_label.text = "\n".join(lobby_text)
		return

	online_lobby_panel.visible = false
	game_panel.visible = true
	exit_match_button.visible = true
	player_count = int(message.get("players", []).size())
	player_types.clear()
	cpu_difficulties.clear()
	player_piles.clear()
	player_active.clear()
	for i in range(player_count):
		player_types.append("Humà")
		cpu_difficulties.append("Normal")
		player_piles.append([])
		player_active.append(true)

	var count_index: int = 0
	for player_value in message.get("players", []):
		if player_value is Dictionary:
			var player: Dictionary = player_value
			var seat: int = int(player.get("seat", count_index))
			var count: int = int(player.get("count", 0))
			player_active[seat] = bool(player.get("active", true))
			player_piles[seat].resize(count)
			player_pile_labels[seat].text = str(player.get("name", "Jugador"))
			count_index += 1

	active_index = int(message.get("active_index", 0))
	in_penalty = bool(message.get("in_penalty", false))
	penalty_owner = int(message.get("penalty_owner", -1))
	penalty_remaining = int(message.get("penalty_remaining", 0))
	tapet_active = bool(message.get("tapet", false))
	center_pile.clear()
	var center_card_value: Variant = message.get("center_card")
	if center_card_value is Dictionary:
		center_pile.append(center_card_value)
		center_card.texture = _card_texture(center_card_value)
		center_placeholder.visible = false
	else:
		_set_empty_center_pile()

	_update_game_ui()
	_update_player_pile_panels()

	if phase == "round_result":
		round_result_panel.visible = true
		round_result_title.text = "TAPET!" if str(message.get("round_kind", "")) == "valid" else "Ronda"
		round_result_label.text = str(message.get("round_message", ""))
		next_round_button.text = "Següent ronda"
	elif phase == "victory":
		round_result_panel.visible = false
		victory_panel.visible = true
		var winner: int = int(message.get("winner", -1))
		victory_label.text = "Ha guanyat el jugador %d." % (winner + 1)
	else:
		round_result_panel.visible = false
		victory_panel.visible = false
		status_label.text = "TAPET!" if tapet_active else "Tira una carta."

func _on_play_pressed() -> void:
	menu_panel.visible = false
	setup_panel.visible = true

func _on_decrease_players_pressed() -> void:
	player_count = maxi(2, player_count - 1)
	_update_player_count()

func _on_increase_players_pressed() -> void:
	player_count = mini(4, player_count + 1)
	_update_player_count()

func _update_player_count() -> void:
	player_count_value.text = str(player_count)
	decrease_players_button.disabled = player_count <= 2
	increase_players_button.disabled = player_count >= 4

	for i in range(player_rows.size()):
		player_rows[i].visible = i < player_count

func _on_player_type_selected(_selected_index: int, player_index: int, difficulty: OptionButton) -> void:
	difficulty.visible = player_type_options[player_index].selected == 1

func _on_setup_back_pressed() -> void:
	setup_panel.visible = false
	menu_panel.visible = true

func _on_start_pressed() -> void:
	player_types.clear()
	cpu_difficulties.clear()
	for i in range(player_count):
		player_types.append("CPU" if player_type_options[i].selected == 1 else "Humà")
		var difficulty: String = "Normal"
		if i < cpu_difficulty_options.size():
			match cpu_difficulty_options[i].selected:
				0:
					difficulty = "Fàcil"
				2:
					difficulty = "Difícil"
		cpu_difficulties.append(difficulty)
	_start_game()

func _create_player_pile_panels() -> void:
	for i in range(4):
		var panel: PanelContainer = PanelContainer.new()
		panel.name = "PlayerPilePanel%d" % (i + 1)
		panel.visible = false
		panel.custom_minimum_size = Vector2(220, 220)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
		panel.gui_input.connect(_on_player_pile_gui_input.bind(i))

		var style: StyleBoxFlat = StyleBoxFlat.new()
		style.bg_color = Color(0.12, 0.15, 0.22, 0.94)
		style.border_width_left = 2
		style.border_width_top = 2
		style.border_width_right = 2
		style.border_width_bottom = 2
		style.border_color = Color(0.72, 0.61, 0.37)
		style.corner_radius_top_left = 10
		style.corner_radius_top_right = 10
		style.corner_radius_bottom_left = 10
		style.corner_radius_bottom_right = 10
		style.content_margin_left = 10
		style.content_margin_top = 10
		style.content_margin_right = 10
		style.content_margin_bottom = 10
		panel.add_theme_stylebox_override("panel", style)

		var content: HBoxContainer = HBoxContainer.new()
		content.alignment = BoxContainer.ALIGNMENT_CENTER
		content.add_theme_constant_override("separation", 6)
		panel.add_child(content)

		var pile_card: TextureRect = TextureRect.new()
		pile_card.custom_minimum_size = Vector2(112, 166)
		pile_card.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		pile_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pile_card.texture = card_back_texture
		pile_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(pile_card)

		var info: VBoxContainer = VBoxContainer.new()
		info.alignment = BoxContainer.ALIGNMENT_CENTER
		info.add_theme_constant_override("separation", 6)
		info.custom_minimum_size = Vector2(92, 166)
		content.add_child(info)

		var name_label: Label = Label.new()
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.custom_minimum_size = Vector2(92, 44)
		name_label.add_theme_font_size_override("font_size", 18)
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(name_label)

		var count_label: Label = Label.new()
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count_label.custom_minimum_size = Vector2(92, 30)
		count_label.add_theme_font_size_override("font_size", 18)
		count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(count_label)

		var status_label_for_pile: Label = Label.new()
		status_label_for_pile.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status_label_for_pile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		status_label_for_pile.custom_minimum_size = Vector2(92, 48)
		status_label_for_pile.add_theme_font_size_override("font_size", 16)
		status_label_for_pile.add_theme_color_override("font_color", Color("#ffe2a6"))
		status_label_for_pile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(status_label_for_pile)

		pile_overlay.add_child(panel)
		player_pile_panels.append(panel)
		player_pile_labels.append(name_label)
		player_pile_card_rects.append(pile_card)
		player_pile_count_labels.append(count_label)
		player_pile_status_labels.append(status_label_for_pile)

func _start_game() -> void:
	setup_panel.visible = false
	game_panel.visible = true
	exit_match_button.visible = true
	game_finished = false
	in_penalty = false
	penalty_owner = -1
	penalty_remaining = 0
	pending_round_owner = -1
	pending_collected_count = 0
	tapet_active = false
	pending_false_tap = false
	pending_valid_tap = false
	pending_cpu_tap_index = -1
	pending_penalty_owner = -1
	cpu_timer.stop()
	round_result_timer.stop()
	tap_timer.stop()
	round_result_panel.visible = false
	victory_panel.visible = false
	center_pile.clear()
	_set_empty_center_pile()

	var deck: Array = []
	for suit in suit_names:
		for rank in range(1, 13):
			deck.append({"suit": suit, "rank": rank})
	deck.shuffle()

	player_piles.clear()
	player_active.clear()
	for i in range(player_count):
		player_piles.append([])
		player_active.append(true)

	for i in range(deck.size()):
		player_piles[i % player_count].append(deck[i])

	active_index = 0
	call_deferred("_start_game_layout")

func _start_game_layout() -> void:
	_update_player_pile_panels()
	_begin_turn()

func _begin_turn() -> void:
	if game_finished:
		return
	_remove_empty_players()

	if in_penalty and player_piles[active_index].is_empty():
		_schedule_penalty_resolution(penalty_owner)
		return

	if _check_winner():
		return

	if not player_active[active_index]:
		active_index = _next_active_index(active_index)

	if tapet_active:
		status_label.text = "TAPET!"
	elif not in_penalty:
		status_label.text = "Tira una carta."
	else:
		status_label.text = "Penalització: falten %d cartes especials (10, 11, 12 o 1)." % penalty_remaining
	status_label.visible = false
	turn_label.visible = false
	_update_game_ui()
	_schedule_cpu_tap_check()

	if player_types[active_index] == "CPU":
		cpu_timer.start(0.65)

func _on_player_pile_gui_input(event: InputEvent, player_index: int) -> void:
	if not (event is InputEventMouseButton or event is InputEventScreenTouch):
		return
	if not event.pressed:
		return
	if event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT:
		return
	if game_finished or player_index != active_index or player_types[active_index] == "CPU":
		return
	if pending_round_owner >= 0:
		return
	if online_mode:
		if online_seat == player_index:
			_send_online({"action": "play"})
		return
	_play_top_card()

func _on_cpu_timer_timeout() -> void:
	if game_finished:
		return
	_play_top_card()

func _on_cpu_tap_timer_timeout() -> void:
	if game_finished or pending_round_owner >= 0:
		return
	if not tapet_active:
		tap_timer.stop()
		return
	if pending_cpu_tap_index < 0 or pending_cpu_tap_index >= player_count:
		return

	_handle_center_pile_tap(pending_cpu_tap_index)

	if not game_finished:
		_schedule_cpu_tap_check()

func _on_center_pile_gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton or event is InputEventScreenTouch):
		return
	if not event.pressed:
		return
	if event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT:
		return
	if game_finished or pending_round_owner >= 0:
		return
	if online_mode:
		_send_online({"action": "tap"})
		return

	var human_index: int = -1
	if active_index >= 0 and active_index < player_types.size() and player_types[active_index] == "Humà":
		human_index = active_index
	else:
		for i in range(player_count):
			if player_active[i] and i < player_types.size() and player_types[i] == "Humà":
				human_index = i
				break

	if human_index >= 0:
		_handle_center_pile_tap(human_index)

func _update_tapet_state() -> void:
	tapet_active = center_pile.size() >= 2
	tapet_active = tapet_active and center_pile[-1]["rank"] == center_pile[-2]["rank"]

func _schedule_cpu_tap_check() -> void:
	if game_finished or pending_round_owner >= 0:
		tap_timer.stop()
		return
	if not tapet_active:
		tap_timer.stop()
		return

	var cpu_players: Array[int] = []
	for i in range(player_count):
		if player_active[i] and i < player_types.size() and player_types[i] == "CPU":
			cpu_players.append(i)
	if cpu_players.is_empty():
		tap_timer.stop()
		return

	pending_cpu_tap_index = cpu_players[randi() % cpu_players.size()]
	tap_timer.stop()
	tap_timer.start(_cpu_tap_response_time(pending_cpu_tap_index))

func _cpu_tap_response_time(player_index: int) -> float:
	var difficulty: String = cpu_difficulties[player_index] if player_index < cpu_difficulties.size() else "Normal"
	match difficulty:
		"Fàcil":
			return randf_range(1.20, 2.00)
		"Difícil":
			return randf_range(0.25, 0.55)
		_:
			return randf_range(0.65, 1.20)

func _handle_center_pile_tap(player_index: int) -> void:
	if game_finished or not player_active[player_index] or pending_round_owner >= 0:
		return

	if tapet_active:
		pending_penalty_owner = -1
		round_result_timer.stop()
		var collected: Array = center_pile.duplicate()
		var collected_count: int = collected.size()
		player_piles[player_index] = collected + player_piles[player_index].duplicate()
		tapet_active = false
		in_penalty = false
		penalty_owner = -1
		penalty_remaining = 0
		active_index = player_index
		cpu_timer.stop()
		tap_timer.stop()
		status_label.text = "Tapet! El jugador %d s’emporta %d cartes." % [player_index + 1, collected_count]
		_remove_empty_players()
		_update_game_ui()
		if _check_winner():
			return
		pending_round_owner = player_index
		pending_collected_count = collected_count
		pending_false_tap = false
		pending_valid_tap = true
		round_result_title.text = "TAPET!"
		round_result_label.text = "Felicitats, jugador %d! Has guanyat %d cartes." % [
			player_index + 1,
			collected_count,
		]
		if player_types[player_index] == "Humà":
			_play_victory_sound()
		next_round_button.text = ""
		center_card.visible = false
		center_placeholder.visible = false
		round_result_panel.visible = true
		return

	_punish_false_tap(player_index)

func _punish_false_tap(player_index: int) -> void:
	_play_false_tap_sound()
	pending_penalty_owner = -1
	round_result_timer.stop()
	var distributed_count: int = 0
	for i in range(player_count):
		if i == player_index or not player_active[i]:
			continue
		if player_piles[player_index].is_empty():
			break
		var card: Dictionary = player_piles[player_index].pop_back()
		player_piles[i].append(card)
		distributed_count += 1

	_remove_empty_players()
	_update_game_ui()
	if _check_winner():
		return

	cpu_timer.stop()
	tap_timer.stop()
	pending_round_owner = player_index
	pending_false_tap = true
	pending_valid_tap = false
	round_result_title.text = "Tapet fals"
	round_result_label.text = "El jugador %d ha fet una picada falsa i ha repartit una carta a cadascun dels %d altres jugadors." % [
		player_index + 1,
		distributed_count,
	]
	next_round_button.text = ""
	status_label.text = "Tapet fals del jugador %d." % (player_index + 1)
	center_card.visible = false
	center_placeholder.visible = false
	round_result_panel.visible = true

func _play_top_card() -> void:
	if player_piles[active_index].is_empty():
		player_active[active_index] = false
		if _check_winner():
			return
		active_index = _next_active_index(active_index)
		_begin_turn()
		return

	var card: Dictionary = player_piles[active_index].pop_back()
	center_pile.append(card)
	_play_card_sound()
	_update_tapet_state()
	_schedule_cpu_tap_check()
	center_card.texture = _card_texture(card)
	center_placeholder.visible = false
	if tapet_active:
		status_label.text = "TAPET! Toqueu el piló central!"
	else:
		status_label.text = "El jugador %d ha tirat un %d." % [active_index + 1, card["rank"]]

	var rank: int = card["rank"]
	if in_penalty:
		if _is_special_rank(rank):
			_start_penalty(active_index, rank)
			return
		else:
			penalty_remaining -= 1
			if penalty_remaining <= 0:
				status_label.text = "El jugador %d no ha tirat cap carta especial. El jugador %d guanya la ronda." % [
					active_index + 1,
					penalty_owner + 1,
				]
				_resolve_penalty_failure(penalty_owner)
				return

			status_label.text = "El jugador %d ha tirat un %d. Li queda %d oportunitat(s), un 10, 11, 12 o 1." % [
				active_index + 1,
				rank,
				penalty_remaining,
			]
			_update_game_ui()
			_begin_turn()
			return
	else:
		if _is_special_rank(rank):
			_start_penalty(active_index, rank)
			return
		active_index = _next_active_index(active_index)

	_update_game_ui()
	_begin_turn()

func _is_special_rank(rank: int) -> bool:
	return rank == 1 or rank >= 10

func _penalty_card_count(rank: int) -> int:
	match rank:
		10:
			return 1
		11:
			return 2
		12:
			return 3
		1:
			return 4
		_:
			return 0

func _start_penalty(owner: int, rank: int) -> void:
	in_penalty = true
	penalty_owner = owner
	penalty_remaining = _penalty_card_count(rank)
	active_index = _next_active_index(owner)
	status_label.text = "El jugador %d ha posat un %d. El següent ha de tirar %d cartes especials (10, 11, 12 o 1)." % [
		owner + 1,
		rank,
		penalty_remaining,
	]
	_update_game_ui()
	_begin_turn()

func _schedule_penalty_resolution(owner: int) -> void:
	pending_penalty_owner = owner
	cpu_timer.stop()
	round_result_timer.stop()
	status_label.text = "L’últim jugador no té cartes. Hi ha una pausa abans de resoldre la ronda."
	_update_game_ui()
	_schedule_cpu_tap_check()
	round_result_timer.start(1.25)

func _resolve_penalty_failure(owner: int) -> void:
	pending_penalty_owner = -1
	status_label.text = "No s’ha superat la penalització. El jugador %d s’emporta la taula." % (owner + 1)
	var collected: Array = center_pile.duplicate()
	var collected_count: int = collected.size()
	var existing: Array = player_piles[owner].duplicate()
	player_piles[owner] = collected + existing
	in_penalty = false
	penalty_owner = -1
	penalty_remaining = 0
	tapet_active = false
	active_index = owner
	_remove_empty_players()
	_update_game_ui()
	if _check_winner():
		return
	cpu_timer.stop()
	tap_timer.stop()
	pending_round_owner = owner
	pending_collected_count = collected_count
	pending_false_tap = false
	pending_valid_tap = false
	round_result_timer.start(1.25)

func _on_round_result_timer_timeout() -> void:
	if pending_penalty_owner >= 0:
		var penalty_owner_index: int = pending_penalty_owner
		pending_penalty_owner = -1
		_resolve_penalty_failure(penalty_owner_index)
		return
	_show_round_result(pending_round_owner, pending_collected_count)

func _show_round_result(owner: int, collected_count: int) -> void:
	cpu_timer.stop()
	tap_timer.stop()
	round_result_title.text = ""
	next_round_button.text = ""
	round_result_label.text = "El jugador %d ha guanyat la ronda i s’emporta %d cartes." % [
		owner + 1,
		collected_count,
	]
	if owner < player_types.size() and player_types[owner] == "Humà":
		_play_victory_sound()
	center_card.visible = false
	center_placeholder.visible = false
	round_result_panel.visible = true

func _on_next_round_pressed() -> void:
	if online_mode:
		_send_online({"action": "next"})
		round_result_panel.visible = false
		return
	round_result_panel.visible = false
	next_round_button.text = ""
	if pending_false_tap:
		pending_false_tap = false
		pending_round_owner = -1
		center_card.visible = true
		if center_pile.is_empty():
			_set_empty_center_pile()
		else:
			center_card.texture = _card_texture(center_pile[-1])
			center_placeholder.visible = false
		status_label.text = "Continua la ronda."
		_update_game_ui()
		_begin_turn()
		return

	center_card.visible = true
	center_pile.clear()
	_set_empty_center_pile()
	status_label.text = "Comença la següent ronda."
	pending_round_owner = -1
	pending_collected_count = 0
	tapet_active = false
	pending_false_tap = false
	pending_valid_tap = false
	pending_penalty_owner = -1
	_begin_turn()

func _on_play_again_pressed() -> void:
	victory_panel.visible = false
	if online_mode:
		_send_online({"action": "start"})
		return
	_start_game()

func _on_exit_match_pressed() -> void:
	if online_mode:
		_send_online({"action": "leave"})
		online_in_room = false
		online_mode = false
	cpu_timer.stop()
	round_result_timer.stop()
	tap_timer.stop()
	game_finished = true
	exit_match_button.visible = false
	victory_panel.visible = false
	round_result_panel.visible = false
	game_panel.visible = false
	setup_panel.visible = false
	menu_panel.visible = true

func _style_main_menu() -> void:
	menu_title_label.add_theme_color_override("font_color", Color("#f4cf84"))
	menu_title_label.add_theme_font_size_override("font_size", 74)
	menu_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.62))
	menu_title_label.add_theme_constant_override("shadow_offset_x", 3)
	menu_title_label.add_theme_constant_override("shadow_offset_y", 4)

	_style_main_menu_button(play_button, Color("#0f5a3f"), Color("#1d7f5a"))
	_style_main_menu_button(help_button, Color("#6a1e2b"), Color("#8d2b3c"))
	_style_main_menu_button(exit_button, Color("#1b1b1f"), Color("#2a2a31"))

func _style_help_panel() -> void:
	var card_style: StyleBoxFlat = StyleBoxFlat.new()
	card_style.bg_color = Color("#f7f1df")
	card_style.border_width_left = 3
	card_style.border_width_top = 3
	card_style.border_width_right = 3
	card_style.border_width_bottom = 3
	card_style.border_color = Color("#b89b5e")
	card_style.corner_radius_top_left = 20
	card_style.corner_radius_top_right = 20
	card_style.corner_radius_bottom_left = 20
	card_style.corner_radius_bottom_right = 20
	card_style.content_margin_left = 24
	card_style.content_margin_top = 20
	card_style.content_margin_right = 24
	card_style.content_margin_bottom = 20
	card_style.shadow_size = 18
	card_style.shadow_color = Color(0.0, 0.0, 0.0, 0.38)
	help_card.add_theme_stylebox_override("panel", card_style)

	help_title.add_theme_color_override("font_color", Color("#6a1e2b"))
	help_title.add_theme_font_size_override("font_size", 48)
	help_text.add_theme_color_override("default_color", Color("#30302f"))
	help_text.add_theme_font_size_override("normal_font_size", 20)
	help_text.add_theme_font_size_override("bold_font_size", 22)

	_style_main_menu_button(help_close_button, Color("#0f5a3f"), Color("#1d7f5a"))
	help_close_button.add_theme_font_size_override("font_size", 24)

func _style_main_menu_button(button: Button, base_color: Color, hover_color: Color) -> void:
	var normal_style: StyleBoxFlat = StyleBoxFlat.new()
	normal_style.bg_color = base_color
	normal_style.border_color = Color("#f4cf84")
	normal_style.border_width_left = 4
	normal_style.border_width_top = 4
	normal_style.border_width_right = 4
	normal_style.border_width_bottom = 4
	normal_style.corner_radius_top_left = 26
	normal_style.corner_radius_top_right = 26
	normal_style.corner_radius_bottom_left = 26
	normal_style.corner_radius_bottom_right = 26
	normal_style.content_margin_left = 14
	normal_style.content_margin_right = 14
	normal_style.content_margin_top = 8
	normal_style.content_margin_bottom = 8
	normal_style.shadow_size = 10
	normal_style.shadow_color = Color(0.0, 0.0, 0.0, 0.34)
	button.add_theme_stylebox_override("normal", normal_style)

	var hover_style: StyleBoxFlat = normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = hover_color
	button.add_theme_stylebox_override("hover", hover_style)

	var pressed_style: StyleBoxFlat = normal_style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = base_color.darkened(0.24)
	pressed_style.shadow_size = 4
	button.add_theme_stylebox_override("pressed", pressed_style)

	var focus_style: StyleBoxFlat = hover_style.duplicate() as StyleBoxFlat
	focus_style.border_color = Color("#ffe8b1")
	focus_style.border_width_left = 5
	focus_style.border_width_top = 5
	focus_style.border_width_right = 5
	focus_style.border_width_bottom = 5
	button.add_theme_stylebox_override("focus", focus_style)

	button.add_theme_color_override("font_color", Color("#fff4d8"))
	button.add_theme_color_override("font_hover_color", Color("#ffffff"))
	button.add_theme_color_override("font_pressed_color", Color("#f8dfaf"))
	button.add_theme_font_size_override("font_size", 40)

func _style_setup_menu() -> void:
	setup_title_label.add_theme_color_override("font_color", Color("#f4cf84"))
	setup_title_label.add_theme_font_size_override("font_size", 54)
	setup_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.58))
	setup_title_label.add_theme_constant_override("shadow_offset_x", 2)
	setup_title_label.add_theme_constant_override("shadow_offset_y", 3)
	player_count_label.add_theme_color_override("font_color", Color("#f8e6bf"))
	player_count_label.add_theme_font_size_override("font_size", 28)
	player_count_value.add_theme_color_override("font_color", Color("#f4cf84"))
	player_count_value.add_theme_font_size_override("font_size", 30)

	_style_main_menu_button(start_button, Color("#0f5a3f"), Color("#1d7f5a"))
	_style_main_menu_button(back_button, Color("#6a1e2b"), Color("#8d2b3c"))
	_style_main_menu_button(decrease_players_button, Color("#1b1b1f"), Color("#2a2a31"))
	_style_main_menu_button(increase_players_button, Color("#1b1b1f"), Color("#2a2a31"))
	decrease_players_button.add_theme_font_size_override("font_size", 34)
	increase_players_button.add_theme_font_size_override("font_size", 34)

	for i in range(player_rows.size()):
		var player_label: Label = player_rows[i].get_node("Player%dLabel" % (i + 1))
		player_label.add_theme_color_override("font_color", Color("#f8e6bf"))
		player_label.add_theme_font_size_override("font_size", 24)

	for option in player_type_options:
		_style_main_menu_button(option, Color("#1c3e5f"), Color("#2f5f8c"))
		option.add_theme_font_size_override("font_size", 24)

	for difficulty in cpu_difficulty_options:
		_style_main_menu_button(difficulty, Color("#4b3b1c"), Color("#6a5528"))
		difficulty.add_theme_font_size_override("font_size", 22)

func _on_ui_resized() -> void:
	_apply_responsive_ui()

func _apply_responsive_ui() -> void:
	var ui_scale: float = mini(size.x / 480.0, size.y / 800.0)
	ui_scale = clampf(ui_scale, 0.70, 1.0)
	var horizontal_margin: int = 24 if size.x >= 420.0 else (12 if size.x >= 320.0 else 6)
	help_panel.add_theme_constant_override("margin_left", horizontal_margin)
	help_panel.add_theme_constant_override("margin_right", horizontal_margin)
	help_panel.add_theme_constant_override("margin_top", horizontal_margin)
	help_panel.add_theme_constant_override("margin_bottom", horizontal_margin)
	var help_width: float = maxf(280.0, size.x - float(horizontal_margin * 2))
	var help_scroll_height: float = clampf(size.y - 300.0, 220.0, 500.0)
	help_card.custom_minimum_size = Vector2(help_width, help_scroll_height + 140.0)
	help_card.get_node("HelpContent/HelpScroll").custom_minimum_size = Vector2(
		maxf(240.0, help_width - 48.0),
		help_scroll_height
	)
	help_title.add_theme_font_size_override(
		"font_size",
		int(round(clampf(48.0 * ui_scale, 34.0, 44.0)))
	)
	help_text.add_theme_font_size_override(
		"normal_font_size",
		int(round(clampf(20.0 * ui_scale, 15.0, 20.0)))
	)
	setup_panel.add_theme_constant_override("margin_left", horizontal_margin)
	setup_panel.add_theme_constant_override("margin_right", horizontal_margin)
	setup_panel.add_theme_constant_override("margin_top", horizontal_margin)
	setup_panel.add_theme_constant_override("margin_bottom", horizontal_margin)
	var rows_height: float = clampf(size.y - 300.0, 260.0, 440.0)
	player_rows_scroll.custom_minimum_size = Vector2(0.0, rows_height)
	player_rows_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	setup_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	setup_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	setup_content.custom_minimum_size.x = maxf(0.0, size.x - float(horizontal_margin * 2))

	menu_buttons_container.add_theme_constant_override("separation", int(round(20.0 * ui_scale)))
	menu_title_label.add_theme_font_size_override(
		"font_size",
		int(round(clampf(74.0 * ui_scale, 38.0, 62.0)))
	)
	menu_title_label.custom_minimum_size.x = maxf(0.0, size.x - 48.0)
	var menu_button_size: Vector2 = Vector2(220, 66) * ui_scale
	play_button.custom_minimum_size = menu_button_size
	help_button.custom_minimum_size = menu_button_size
	exit_button.custom_minimum_size = menu_button_size
	play_button.add_theme_font_size_override("font_size", int(round(40.0 * ui_scale)))
	help_button.add_theme_font_size_override("font_size", int(round(40.0 * ui_scale)))
	exit_button.add_theme_font_size_override("font_size", int(round(40.0 * ui_scale)))

	setup_content.add_theme_constant_override("separation", int(round(16.0 * ui_scale)))
	setup_title_label.add_theme_font_size_override(
		"font_size",
		int(round(clampf(54.0 * ui_scale, 32.0, 48.0)))
	)
	setup_title_label.custom_minimum_size.x = maxf(0.0, size.x - float(horizontal_margin * 2))
	player_count_label.add_theme_font_size_override("font_size", int(round(28.0 * ui_scale)))
	player_count_value.add_theme_font_size_override("font_size", int(round(30.0 * ui_scale)))
	player_count_row.columns = 4 if size.x >= 360.0 else 2
	player_count_row.add_theme_constant_override(
		"h_separation",
		int(round(12.0 * ui_scale))
	)
	setup_actions.columns = 2
	setup_actions.add_theme_constant_override(
		"h_separation",
		int(round(12.0 * ui_scale))
	)

	var small_square: Vector2 = Vector2(48, 48) * ui_scale
	decrease_players_button.custom_minimum_size = small_square
	increase_players_button.custom_minimum_size = small_square
	decrease_players_button.add_theme_font_size_override("font_size", int(round(34.0 * ui_scale)))
	increase_players_button.add_theme_font_size_override("font_size", int(round(34.0 * ui_scale)))

	var action_width: float = clampf((size.x - float(horizontal_margin * 2) - 12.0) * 0.5, 96.0, 140.0)
	back_button.custom_minimum_size = Vector2(action_width, 56.0 * ui_scale)
	start_button.custom_minimum_size = Vector2(action_width, 56.0 * ui_scale)
	back_button.add_theme_font_size_override("font_size", int(round(40.0 * ui_scale)))
	start_button.add_theme_font_size_override("font_size", int(round(40.0 * ui_scale)))

	var available_width: float = maxf(220.0, size.x - float(horizontal_margin * 2))
	var label_width: float = 72.0 if size.x >= 420.0 else 64.0
	var separations_width: float = 24.0
	var option_width: float = clampf(
		(available_width - label_width - separations_width) * 0.5,
		80.0,
		140.0
	)
	for row in player_rows:
		row.columns = 3
		row.add_theme_constant_override("h_separation", int(round(12.0 * ui_scale)))
		row.add_theme_constant_override("v_separation", int(round(8.0 * ui_scale)))

	for i in range(player_rows.size()):
		var player_label: Label = player_rows[i].get_node("Player%dLabel" % (i + 1))
		player_label.add_theme_font_size_override("font_size", int(round(24.0 * ui_scale)))
		player_label.custom_minimum_size.x = label_width
		player_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	for option in player_type_options:
		option.custom_minimum_size = Vector2(option_width, 48.0)
		option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		option.add_theme_font_size_override("font_size", int(round(24.0 * ui_scale)))

	for difficulty in cpu_difficulty_options:
		difficulty.custom_minimum_size = Vector2(option_width, 48.0)
		difficulty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		difficulty.add_theme_font_size_override("font_size", int(round(22.0 * ui_scale)))

func _next_active_index(from_index: int) -> int:
	var index: int = (from_index + 1) % player_count
	var attempts: int = 0
	while not player_active[index] and attempts < player_count:
		index = (index + 1) % player_count
		attempts += 1
	return index

func _remove_empty_players() -> void:
	for i in range(player_count):
		if player_piles[i].is_empty():
			player_active[i] = false

func _check_winner() -> bool:
	if tapet_active:
		return false
	var winner_count: int = 0
	var winner_index: int = -1
	for i in range(player_count):
		if player_active[i]:
			winner_count += 1
			winner_index = i
	if winner_count <= 1:
		game_finished = true
		cpu_timer.stop()
		tap_timer.stop()
		round_result_timer.stop()
		exit_match_button.visible = false
		round_result_panel.visible = false
		center_card.visible = false
		center_placeholder.visible = false
		if winner_index >= 0:
			turn_label.text = "Ha guanyat el jugador %d" % (winner_index + 1)
			status_label.text = "El Jugador %d es queda amb totes les cartes." % (winner_index + 1)
			victory_label.text = "El jugador %d s’emporta totes les cartes!\n%s" % [
				winner_index + 1,
				"Felicitats!" if player_types[winner_index] == "Humà" else "",
			]
		else:
			victory_label.text = "No queda cap jugador actiu."
		_play_victory_sound()
		victory_panel.visible = true
		_update_game_ui()
		return true
	return false

func _card_texture(card: Dictionary) -> Texture2D:
	var path: String = "res://assets/cards/spanish/card_%s_%d.png" % [card["suit"], card["rank"]]
	return load(path)

func _set_empty_center_pile() -> void:
	center_card.texture = null
	center_placeholder.visible = true

func _play_card_sound() -> void:
	card_sound_player.play()
	var playback: AudioStreamGeneratorPlayback = card_sound_player.get_stream_playback()
	if playback == null:
		return

	var sample_count: int = 900
	for i in range(sample_count):
		var progress: float = float(i) / float(sample_count)
		var envelope: float = (1.0 - progress) * (1.0 - progress)
		var tone: float = sin(TAU * 180.0 * i / 22050.0)
		var click: float = sin(TAU * 520.0 * i / 22050.0) * 0.25
		var sample: float = (tone + click) * envelope * 0.35
		playback.push_frame(Vector2(sample, sample))

func _play_victory_sound() -> void:
	victory_sound_player.play()
	var playback: AudioStreamGeneratorPlayback = victory_sound_player.get_stream_playback()
	if playback == null:
		return

	var mix_rate: float = 22050.0
	var sample_count: int = int(mix_rate * 1.20)
	var note_frequencies: Array[float] = [523.25, 659.25, 783.99, 1046.50]
	var note_duration: float = 0.22
	for i in range(sample_count):
		var time: float = float(i) / mix_rate
		var note_index: int = min(int(time / note_duration), note_frequencies.size() - 1)
		var note_time: float = time - float(note_index) * note_duration
		var frequency: float = note_frequencies[note_index]
		var envelope: float = min(note_time * 20.0, 1.0)
		envelope *= max(1.0 - note_time / note_duration, 0.0)
		var tone: float = sin(TAU * frequency * note_time)
		var overtone: float = sin(TAU * frequency * 2.0 * note_time) * 0.25
		var sample: float = (tone + overtone) * envelope * 0.32
		playback.push_frame(Vector2(sample, sample))

func _play_false_tap_sound() -> void:
	false_tap_sound_player.play()
	var playback: AudioStreamGeneratorPlayback = false_tap_sound_player.get_stream_playback()
	if playback == null:
		return

	var mix_rate: float = 22050.0
	var sample_count: int = int(mix_rate * 0.45)
	for i in range(sample_count):
		var time: float = float(i) / mix_rate
		var progress: float = time / 0.45
		var frequency: float = lerp(260.0, 145.0, progress)
		var envelope: float = min(time * 30.0, 1.0)
		envelope *= max(1.0 - progress, 0.0)
		var tone: float = sin(TAU * frequency * time)
		var harshness: float = sin(TAU * 65.0 * time) * 0.20
		var sample: float = (tone + harshness) * envelope * 0.38
		playback.push_frame(Vector2(sample, sample))

func _update_player_pile_panels() -> void:
	if pile_overlay.size.x < 480 or pile_overlay.size.y < 480:
		return
	var panel_padding: float = 24.0
	var panel_size: Vector2 = Vector2(220, 220)
	var side_positions: Array[Vector2] = _player_side_positions(panel_padding, panel_size)

	for i in range(player_pile_panels.size()):
		var panel: PanelContainer = player_pile_panels[i]
		panel.visible = i < player_count
		var can_play: bool = i == active_index and i < player_types.size() and player_types[i] == "Humà" and not game_finished and pending_round_owner < 0
		panel.mouse_filter = Control.MOUSE_FILTER_STOP if can_play else Control.MOUSE_FILTER_IGNORE

		var highlight_style: StyleBoxFlat = StyleBoxFlat.new()
		highlight_style.bg_color = Color(0.12, 0.15, 0.22, 0.94)
		highlight_style.border_width_left = 3 if i == active_index else 2
		highlight_style.border_width_top = 3 if i == active_index else 2
		highlight_style.border_width_right = 3 if i == active_index else 2
		highlight_style.border_width_bottom = 3 if i == active_index else 2
		highlight_style.border_color = Color(0.98, 0.78, 0.28) if i == active_index else Color(0.72, 0.61, 0.37)
		highlight_style.corner_radius_top_left = 10
		highlight_style.corner_radius_top_right = 10
		highlight_style.corner_radius_bottom_left = 10
		highlight_style.corner_radius_bottom_right = 10
		highlight_style.content_margin_left = 6
		highlight_style.content_margin_top = 6
		highlight_style.content_margin_right = 6
		highlight_style.content_margin_bottom = 6
		panel.add_theme_stylebox_override("panel", highlight_style)

		var name_text: String = "Jugador %d\n%s" % [i + 1, player_types[i] if i < player_types.size() else ""]
		if i < player_types.size() and player_types[i] == "CPU" and i < cpu_difficulties.size():
			name_text += "\n%s" % cpu_difficulties[i]
		player_pile_labels[i].text = name_text

		if i < player_piles.size():
			var has_cards: bool = not player_piles[i].is_empty()
			player_pile_card_rects[i].texture = card_back_texture if has_cards else null
			player_pile_count_labels[i].text = "%d cartes" % player_piles[i].size()
			player_pile_labels[i].modulate = Color.WHITE if player_active[i] else Color(0.55, 0.55, 0.55)

		if i < player_pile_status_labels.size():
			if i == active_index and not game_finished:
				if tapet_active:
					player_pile_status_labels[i].text = "TAPET!"
				elif in_penalty:
					player_pile_status_labels[i].text = "Falten %d cartes\nespecials" % penalty_remaining
				else:
					player_pile_status_labels[i].text = "Torn del jugador"
			else:
				player_pile_status_labels[i].text = ""

		if i < side_positions.size():
			panel.position = side_positions[i]

func _player_side_positions(padding: float, panel_size: Vector2) -> Array[Vector2]:
	var width: float = pile_overlay.size.x
	var height: float = pile_overlay.size.y
	var center_x: float = (width - panel_size.x) * 0.5
	var center_y: float = (height - panel_size.y) * 0.5

	var bottom: Vector2 = Vector2(center_x, height - panel_size.y - padding)
	var left: Vector2 = Vector2(padding, center_y)
	var top: Vector2 = Vector2(center_x, padding)
	var right: Vector2 = Vector2(width - panel_size.x - padding, center_y)

	if player_count <= 1:
		return [bottom]
	if player_count == 2:
		return [bottom, top]
	if player_count == 3:
		return [bottom, left, top]
	return [bottom, left, top, right]

func _update_game_ui() -> void:
	if active_index >= 0:
		turn_label.text = "Torn del Jugador %d" % (active_index + 1)

	if player_types.is_empty():
		return

	_update_player_pile_panels()

	var active_pile_count: int = player_piles[active_index].size()
	player_pile_card.texture = card_back_texture if active_pile_count > 0 else null
	player_pile_count.text = "%d cartes" % active_pile_count

	var count_text: Array[String] = []
	for i in range(player_count):
		var state: String = "" if player_active[i] else " (fora)"
		count_text.append("J%d: %d%s" % [i + 1, player_piles[i].size(), state])
	player_counts.text = " | ".join(count_text)
	player_counts.visible = false

func _on_help_pressed() -> void:
	help_panel.visible = true

func _on_help_close_pressed() -> void:
	help_panel.visible = false

func _on_exit_pressed() -> void:
	get_tree().quit()
