extends Node2D

@onready var TeamLabel = $Sprite2D/Area2D/Label

var AttackMode
var CardID 
var Team
var CardHealth = 50
var PointDistance: int
var SelectedCords: Vector2

signal AttackInit(IDOverride: int)
signal Selection
var ReceivingID: int

func _ready() -> void:
	
	Selection.connect(_on_area_2d_selection)
	SignalManager.AttackReceiverSignal.connect(_AttackReceiver)
	SignalManager.AITurnPassoff.connect(AIInfo)
	if Team == "Blue":
		TeamLabel.text = "B"
		add_to_group("Blue")
	if Team == "Red":
		TeamLabel.text = "R"
		add_to_group("Red")
	add_to_group("Base")

func _process(delta: float) -> void:
	PointDistance =  SelectedCords.distance_to(global_position)
	
	#card despawner
	if CardHealth <= 0:
		queue_free()

func _AttackReceiver(IDOverride: int = -1):
	var ReceivingID
	if IDOverride != -1:
		ReceivingID = IDOverride
	elif IDOverride == -1:
		ReceivingID = await SignalManager.TargetSelect
	if ReceivingID == CardID and CardManager.AttackingTeam != Team and PointDistance <= 200 or (ReceivingID == CardID):
		CardHealth = CardHealth - CardManager.AttackingNum
		print("-----------------------------")
		print("base received damage, now has: " + str(CardHealth) + " health")
	AttackMode = false
	add_to_group(str(CardHealth))

func _on_area_2d_selection() -> void:
	if AttackMode == true:
		SignalManager.TargetSelect.emit(CardID)

func _unhandled_input(event: InputEvent) -> void:
	# selects cords
	if Input.is_action_just_pressed("SelectionMouse"):
		SelectedCords = get_global_mouse_position()

func AIInfo():
	for i in AiManager.GetHighestRedCards():
		if global_position.distance_squared_to(i.global_position) <= 200:
			AiManager.BaseDangerList.append(i)
			
