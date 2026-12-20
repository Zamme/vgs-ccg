class_name GameManager extends Control

@onready var play_button: Button = $SafeMargin/CenterContainer/MenuButtons/PlayButton
@onready var help_button: Button = $SafeMargin/CenterContainer/MenuButtons/HelpButton
@onready var exit_button: Button = $SafeMargin/CenterContainer/MenuButtons/ExitButton
@onready var help_dialog: AcceptDialog = $HelpDialog
@onready var menu_panel: CenterContainer = $SafeMargin/CenterContainer
@onready var setup_panel: MarginContainer = $SetupPanel
@onready var decrease_players_button: Button = $SetupPanel/CenterContainer/SetupContent/PlayerCountRow/DecreasePlayersButton
@onready var increase_players_button: Button = $SetupPanel/CenterContainer/SetupContent/PlayerCountRow/IncreasePlayersButton
@onready var player_count_value: Label = $SetupPanel/CenterContainer/SetupContent/PlayerCountRow/PlayerCountValue
@onready var back_button: Button = $SetupPanel/CenterContainer/SetupContent/SetupActions/BackButton
@onready var start_button: Button = $SetupPanel/CenterContainer/SetupContent/SetupActions/StartButton
@onready var game_panel: MarginContainer = $GamePanel
@onready var pile_overlay: Control = $GamePanel/PileOverlay
@onready var turn_label: Label = $GamePanel/GameContent/TurnLabel
@onready var status_label: Label = $GamePanel/GameContent/StatusLabel
@onready var player_pile_card: TextureRect = $GamePanel/GameContent/CardsRow/PileColumn/PlayerPileCard
@onready var player_pile_count: Label = $GamePanel/GameContent/CardsRow/PileColumn/PlayerPileCount
@onready var center_card: TextureRect = $GamePanel/GameContent/CardsRow/CenterColumn/CenterCard
@onready var center_count: Label = $GamePanel/GameContent/CardsRow/CenterColumn/CenterCount
@onready var player_counts: Label = $GamePanel/GameContent/PlayerCounts
@onready var draw_button: Button = $GamePanel/GameContent/DrawButton
@onready var round_result_panel: MarginContainer = $RoundResultPanel
@onready var round_result_card: PanelContainer = $RoundResultPanel/RoundResultCenter/RoundResultCard
@onready var round_result_label: Label = $RoundResultPanel/RoundResultCenter/RoundResultCard/RoundResultContent/RoundResultLabel
@onready var round_result_title: Label = $RoundResultPanel/RoundResultCenter/RoundResultCard/RoundResultContent/RoundResultTitle
@onready var next_round_button: Button = $RoundResultPanel/RoundResultCenter/RoundResultCard/RoundResultContent/NextRoundButton
@onready var cpu_timer: Timer = $CpuTimer
@onready var round_result_timer: Timer = $RoundResultTimer

var player_count: int = 2
var player_rows: Array[HBoxContainer] = []
var player_type_options: Array[OptionButton] = []
var player_types: Array[String] = []
var player_piles: Array = []
var player_active: Array[bool] = []
var player_pile_panels: Array[PanelContainer] = []
var player_pile_labels: Array[Label] = []
var player_pile_card_rects: Array[TextureRect] = []
var player_pile_count_labels: Array[Label] = []
var center_pile: Array = []
var active_index: int = 0
var in_penalty: bool = false
var penalty_owner: int = -1
var penalty_remaining: int = 0
var game_finished: bool = false
var pending_round_owner: int = -1
var pending_collected_count: int = 0

var suit_names: Array[String] = ["bastos", "copes", "espases", "oros"]
var card_back_texture: Texture2D

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	help_button.pressed.connect(_on_help_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	decrease_players_button.pressed.connect(_on_decrease_players_pressed)
	increase_players_button.pressed.connect(_on_increase_players_pressed)
	back_button.pressed.connect(_on_setup_back_pressed)
	start_button.pressed.connect(_on_start_pressed)
	draw_button.pressed.connect(_on_draw_pressed)
	next_round_button.pressed.connect(_on_next_round_pressed)
	cpu_timer.timeout.connect(_on_cpu_timer_timeout)
	round_result_timer.timeout.connect(_on_round_result_timer_timeout)
	card_back_texture = load("res://assets/cards/spanish/card_back.svg")
	player_pile_card.texture = card_back_texture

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

	for i in range(4):
		var row: HBoxContainer = get_node(
			"SetupPanel/CenterContainer/SetupContent/PlayerRows/Player%dRow" % (i + 1)
		)
		var options: OptionButton = row.get_node("Player%dType" % (i + 1))
		options.clear()
		options.add_item("Humà")
		options.add_item("CPU")
		options.selected = 0 if i == 0 else 1
		player_rows.append(row)
		player_type_options.append(options)

	_update_player_count()
	_create_player_pile_panels()

	if OS.has_feature("web"):
		exit_button.visible = false
		help_dialog.dialog_text = "Benvingut/da al Tapet!\n\n- Es reparteixen totes les cartes.\n- Cada jugador tira per torn la carta superior del seu piló.\n- El 10 obliga a tirar 1 carta especial.\n- L'11 obliga a tirar-ne 2, el 12 a 3 i l'1 a 4.\n- Les cartes especials són el 10, 11, 12 i 1.\n- Si no se supera la penalització, el jugador que la va fer s'emporta la taula.\n- Guanya qui es queda amb totes les cartes."

func _on_play_pressed() -> void:
	menu_panel.visible = false
	setup_panel.visible = true

func _on_decrease_players_pressed() -> void:
	player_count = maxi(1, player_count - 1)
	_update_player_count()

func _on_increase_players_pressed() -> void:
	player_count = mini(4, player_count + 1)
	_update_player_count()

func _update_player_count() -> void:
	player_count_value.text = str(player_count)
	decrease_players_button.disabled = player_count <= 1
	increase_players_button.disabled = player_count >= 4

	for i in range(player_rows.size()):
		player_rows[i].visible = i < player_count

func _on_setup_back_pressed() -> void:
	setup_panel.visible = false
	menu_panel.visible = true

func _on_start_pressed() -> void:
	player_types.clear()
	for i in range(player_count):
		player_types.append("CPU" if player_type_options[i].selected == 1 else "Humà")
	_start_game()

func _create_player_pile_panels() -> void:
	for i in range(4):
		var panel: PanelContainer = PanelContainer.new()
		panel.name = "PlayerPilePanel%d" % (i + 1)
		panel.visible = false
		panel.custom_minimum_size = Vector2(92, 154)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.set_anchors_preset(Control.PRESET_TOP_LEFT)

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
		style.content_margin_left = 6
		style.content_margin_top = 6
		style.content_margin_right = 6
		style.content_margin_bottom = 6
		panel.add_theme_stylebox_override("panel", style)

		var content: VBoxContainer = VBoxContainer.new()
		content.alignment = BoxContainer.ALIGNMENT_CENTER
		content.add_theme_constant_override("separation", 4)
		panel.add_child(content)

		var name_label: Label = Label.new()
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.custom_minimum_size = Vector2(80, 36)
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(name_label)

		var pile_card: TextureRect = TextureRect.new()
		pile_card.custom_minimum_size = Vector2(66, 102)
		pile_card.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		pile_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pile_card.texture = card_back_texture
		pile_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(pile_card)

		var count_label: Label = Label.new()
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count_label.custom_minimum_size = Vector2(80, 24)
		count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(count_label)

		pile_overlay.add_child(panel)
		player_pile_panels.append(panel)
		player_pile_labels.append(name_label)
		player_pile_card_rects.append(pile_card)
		player_pile_count_labels.append(count_label)

func _start_game() -> void:
	setup_panel.visible = false
	game_panel.visible = true
	game_finished = false
	in_penalty = false
	penalty_owner = -1
	penalty_remaining = 0
	pending_round_owner = -1
	pending_collected_count = 0
	cpu_timer.stop()
	round_result_timer.stop()
	round_result_panel.visible = false
	center_pile.clear()
	center_card.texture = null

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
	_update_player_pile_panels()
	_begin_turn()

func _begin_turn() -> void:
	if game_finished:
		return
	_remove_empty_players()
	if _check_winner():
		return

	if in_penalty and player_piles[active_index].is_empty():
		_resolve_penalty_failure(penalty_owner)
		return

	if not player_active[active_index]:
		active_index = _next_active_index(active_index)

	draw_button.disabled = player_types[active_index] == "CPU"
	draw_button.visible = player_types[active_index] != "CPU"
	draw_button.text = "Tirar següent carta" if in_penalty else "Tirar carta"
	if not in_penalty:
		status_label.text = "Tira una carta."
	else:
		status_label.text = "Penalització: falten %d cartes especials (10, 11, 12 o 1)." % penalty_remaining
	_update_game_ui()

	if player_types[active_index] == "CPU":
		cpu_timer.start(0.65)

func _on_draw_pressed() -> void:
	if game_finished or player_types[active_index] == "CPU":
		return
	_play_top_card()

func _on_cpu_timer_timeout() -> void:
	if game_finished:
		return
	_play_top_card()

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
	center_card.texture = _card_texture(card)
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

func _resolve_penalty_failure(owner: int) -> void:
	status_label.text = "No s’ha superat la penalització. El jugador %d s’emporta la taula." % (owner + 1)
	var collected: Array = center_pile.duplicate()
	var collected_count: int = collected.size()
	var existing: Array = player_piles[owner].duplicate()
	player_piles[owner] = collected + existing
	center_pile.clear()
	in_penalty = false
	penalty_owner = -1
	penalty_remaining = 0
	active_index = owner
	_remove_empty_players()
	_update_game_ui()
	if _check_winner():
		return
	cpu_timer.stop()
	draw_button.visible = false
	draw_button.disabled = true
	pending_round_owner = owner
	pending_collected_count = collected_count
	round_result_timer.start(1.25)

func _on_round_result_timer_timeout() -> void:
	_show_round_result(pending_round_owner, pending_collected_count)

func _show_round_result(owner: int, collected_count: int) -> void:
	cpu_timer.stop()
	draw_button.visible = false
	round_result_label.text = "El jugador %d ha guanyat la ronda i s’emporta %d cartes." % [
		owner + 1,
		collected_count,
	]
	round_result_panel.visible = true

func _on_next_round_pressed() -> void:
	round_result_panel.visible = false
	center_card.texture = null
	center_count.text = "0 cartes"
	status_label.text = "Comença la següent ronda."
	_begin_turn()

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
	var winner_count: int = 0
	var winner_index: int = -1
	for i in range(player_count):
		if player_active[i]:
			winner_count += 1
			winner_index = i
	if winner_count <= 1:
		game_finished = true
		cpu_timer.stop()
		draw_button.visible = false
		if winner_index >= 0:
			turn_label.text = "Ha guanyat el jugador %d" % (winner_index + 1)
			status_label.text = "El Jugador %d es queda amb totes les cartes." % (winner_index + 1)
		_update_game_ui()
		return true
	return false

func _card_texture(card: Dictionary) -> Texture2D:
	var path: String = "res://assets/cards/spanish/card_%s_%d.svg" % [card["suit"], card["rank"]]
	return load(path)

func _update_player_pile_panels() -> void:
	for i in range(player_pile_panels.size()):
		var panel: PanelContainer = player_pile_panels[i]
		panel.visible = i < player_count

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
		player_pile_labels[i].text = name_text

		if i < player_piles.size():
			var has_cards: bool = not player_piles[i].is_empty()
			player_pile_card_rects[i].texture = card_back_texture if has_cards else null
			player_pile_count_labels[i].text = "%d cartes" % player_piles[i].size()
			player_pile_labels[i].modulate = Color.WHITE if player_active[i] else Color(0.55, 0.55, 0.55)

		match i:
			0:
				panel.position = Vector2(8, (pile_overlay.size.y - 154) * 0.5)
			1:
				panel.position = Vector2(pile_overlay.size.x - 100, (pile_overlay.size.y - 154) * 0.5)
			2:
				panel.position = Vector2((pile_overlay.size.x - 92) * 0.5, 8)
			3:
				panel.position = Vector2((pile_overlay.size.x - 92) * 0.5, pile_overlay.size.y - 162)

func _update_game_ui() -> void:
	if active_index >= 0:
		turn_label.text = "Torn del Jugador %d" % (active_index + 1)

	if player_types.is_empty():
		return

	_update_player_pile_panels()

	var active_pile_count: int = player_piles[active_index].size()
	player_pile_card.texture = card_back_texture if active_pile_count > 0 else null
	player_pile_count.text = "%d cartes" % active_pile_count
	center_count.text = "%d cartes" % center_pile.size()

	var count_text: Array[String] = []
	for i in range(player_count):
		var state: String = "" if player_active[i] else " (fora)"
		count_text.append("J%d: %d%s" % [i + 1, player_piles[i].size(), state])
	player_counts.text = " | ".join(count_text)
	player_counts.visible = false

func _on_help_pressed() -> void:
	help_dialog.popup_centered()

func _on_exit_pressed() -> void:
	get_tree().quit()
