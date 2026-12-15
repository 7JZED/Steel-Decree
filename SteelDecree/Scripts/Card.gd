extends Node2D

@onready var TypeLabel = $Sprite2D/Label

#given when card is made
var CardID: int 
var CardType
var CardHealth
var Team

#AI
signal AITurnPassoff
signal AICollsionCarrier(send) # prolly useless
var ActiveCards:Dictionary = {}

# inter card cordination
signal ActionPerformed

#selection
signal NewSelection
var Selected

#movement
signal MoveInit
signal MoveLock(Moveable)
signal WaterMoveLockSend
var MovementStatus = true
var PointDistance = 0
var SelectedCords = Vector2(0,0)

#attack
signal AttackInit(IDOverride: int)
signal TargetSelect(ID)
signal AttackReceiverSignal(IDOverride: int)
var AttackMode: bool = false

func _ready() -> void:
	
	#sets the card health etc to the card type
	$MouseDetector/TypeLabel.text = str(CardType)
	CardHealth = CardType
	$"MouseDetector/ID label".text = str(CardID)
	
	#add to groups for ai
	add_to_group(str(CardHealth))
	add_to_group(Team)
	
	# connecting all signals
	SignalManager.NewSelection.connect(NewSelect)
	SignalManager.MoveInit.connect(_Move)
	SignalManager.AttackInit.connect(Attack)
	SignalManager.ActionPerformed.connect(Action)
	SignalManager.AITurnPassoff.connect(AIAttack)
	SignalManager.AttackReceiverSignal.connect(AttackReceiver)
	SignalManager.MoveLock.connect(_MoveLock)
	SignalManager.WaterMoveLockSend.connect(WaterMoveLock)

	#telemtry
	print("---------------------------------------------------------------------")
	print("NEW CARD DATA")
	print("new card id ", CardID,)
	print("team ", Team)
	
	#starts as red so this only needs to run on blue
	if Team == "Blue":
		$TeamMarker.texture = load("res://assets/MarkerB.svg")
	$CardSelectionMarker.visible = false

func _process(_delta: float) -> void:
	
	#marker pos
	$CardSelectionMarker.global_position = position + Vector2(0, -50)
	$TeamMarker.global_position = position + Vector2(0, 37)
	PointDistance =  SelectedCords.distance_to(global_position)
	
	#card despawner
	if CardHealth <= 0:
		queue_free()
	if CardManager.CurrentSelectedCard == self and PointDistance < 150:
		$MovementPotentialIndicator.set_point_position(1, $MovementPotentialIndicator.to_local(SelectedCords))


func _unhandled_input(_event: InputEvent) -> void:
	# selects cords
	if Input.is_action_just_pressed("SelectionMouse"):
		SelectedCords = get_global_mouse_position()
	
	if PointDistance < 150:
		$MovementPotentialIndicator.visible = true
	if CardManager.CurrentSelectedCard != self or PointDistance > 150:
		$MovementPotentialIndicator.visible = false
	if CardManager.CurrentSelectedCard == self:
		$MovementPotentialIndicator.set_point_position(1, $MovementPotentialIndicator.to_local(SelectedCords))
# ATTCK MECAHNICS --------------------------------------------------------------

#attacker
func Attack(IDOverride: int = -1):
	AttackMode = true
	if CardManager.CurrentSelectedCard == self:
		CardManager.AttackingNum = CardHealth
		CardManager.AttackingTeam = Team
		if IDOverride == -1:
			SignalManager.AttackReceiverSignal.emit()
			await SignalManager.TargetSelect
		AttackMode = false
		SignalManager.ActionPerformed.emit("Normal")

#receiver
func AttackReceiver(IDOverride: int = -1):
	var ReceivingID
	if IDOverride != -1:
		ReceivingID = IDOverride
	elif IDOverride == -1:
		ReceivingID = await SignalManager.TargetSelect
	if ReceivingID == CardID and CardManager.AttackingTeam != Team and PointDistance <= 200 or (ReceivingID == CardID):
		CardHealth = CardHealth - CardManager.AttackingNum
		$Sprite2D/Label.text = str(CardHealth)
	AttackMode = false
	add_to_group(str(CardHealth))



#Movement ----------------------------------------------------------------------
var LastPosition
func _Move():
	if CardManager.CurrentSelectedCard == self and PointDistance < 150 and Team == CardManager.CurrentPlayingTeam and MovementStatus == true:
		LastPosition = global_position
		global_position = SelectedCords
		TweenMove(3, LastPosition)
		SignalManager.ActionPerformed.emit("Normal")

func _MoveLock(Moveable: bool = true):
	if Moveable == true:
		MovementStatus = Moveable
	if Moveable == false:
		MovementStatus = Moveable

func WaterMoveLock():
	TweenMove(1, LastPosition)

func TweenMove(TimeElapse, EndPoint):
	var Tweenvar = create_tween()
	Tweenvar.tween_property(self, "global_position", EndPoint, TimeElapse)

#selection detection(rhyme not intended) ---------------------------------------
func _on_area_2d_selection() -> void:
	#normal selection
	if AttackMode == false and Team == CardManager.CurrentPlayingTeam:
		SignalManager.NewSelection.emit()
		CardManager.CurrentSelectedCard = self
		$CardSelectionMarker.visible = true
	#attack selection
	if AttackMode == true:
		SignalManager.TargetSelect.emit(CardID)

func NewSelect():
	if AttackMode == false:
		$CardSelectionMarker.visible = false

func Action():
	if CardManager.CurrentPlayingTeam != Team:
		NewSelection.emit()


## AI ONLY ---------------------------------------------------------------------
func AIAttack(SelectedCards):
	if SelectedCards == self:
		if FindCloseCards() == []:
			print("---------------------------------------------------------------------")
			print("AI MOVE")
			
			var MovementTarget: Vector2 = AiManager.EnemyBase.position
			position = position.move_toward(MovementTarget, 200)
		else:
			var Attackable = FindCloseCards()
			print("---------------------------------------------------------------------")
			print("AI ATTACK")
			CardManager.CurrentSelectedCard = self
			Attackable.shuffle()
			CardManager.AttackCall(Attackable[0].CardID)

#finds nearby cards within threshold
func FindCloseCards(Threshold: int = 200):
	var AllCards = get_tree().get_nodes_in_group("Red")
	var NearCards: Array = []
	for Cards in AllCards:
		var Distance = global_position.distance_to(Cards.global_position)
		if Distance < Threshold:
			NearCards.append(Cards)
	return NearCards
