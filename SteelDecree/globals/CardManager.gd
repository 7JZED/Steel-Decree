extends Node2D

const  NumCard = preload("uid://jhdwwwy2q1v4")
const  BaseCard = preload("uid://bhvrbhdi88vgb")



#attack
var AttackingNum
var AttackingTeam
signal AttackReceiverSignal(IDOverride: int)
signal AttackInit(IDOverride: int)
signal TargetSelect(ID)

#turns and team
signal ActionPerformed
var CurrentPlayingTeam = "Red"
var TurnCount: int =  7

#ai
signal AITurnPassoff

#misc
var IDNum = 2
var BackLineR: int = -150
var BackLineB: int = 1400
# lambda cuz it kinda made more sense
var BackLineRange = func():
	return randi_range(300, 1500)

#selecttion
var SelectedPos: Vector2 = Vector2(300, 300)
var CurrentSelectedCard: Node


func _ready() -> void:
	SignalManager.NewCard.connect(_NewCard)
	SignalManager.ActionPerformed.connect(_TurnPass)
	SignalManager.AttackInit.connect(_AttackInit)
	CreateCard(50, "Base", "Red", true, Vector2(-200,-150))
	CreateCard(50, "Base", "Blue", true, Vector2(300, 1400))

func _AttackInit():
	pass

#cheats are here
func _input(event: InputEvent) -> void:
	# gets mouse position
	if Input.is_action_just_pressed("SelectionMouse"):
		SelectedPos = get_global_mouse_position()

	# DEBUG ACTIONS
	if Input.is_action_just_pressed("DebugTurnAdd"):
		TurnCount += 1 # pgup + ctrl + alt
	if Input.is_action_just_pressed("DebugTurnSub"):
		TurnCount -= 1 #pgdwn + ctrl + alt
	if Input.is_action_just_pressed("DebugSwapTeam"):    #alt + shift + t
		if CurrentPlayingTeam == "Blue":
			CurrentPlayingTeam = "Red"
		elif CurrentPlayingTeam == "Red":
			CurrentPlayingTeam = "Blue"
	if Input.is_action_just_pressed("DebugCard"): #middle mouse + shift
		print(SelectedPos)
		print(CurrentSelectedCard)
	if Input.is_action_just_pressed("DebugSpawn"): #middle mouse + alt
		CreateCard(10, "Num", CurrentPlayingTeam, true, SelectedPos)

func _NewCard(CNum):
	if TurnCount > 1:
		SignalManager.ActionPerformed.emit("NewCard")
		CreateCard(CNum, "Num", CurrentPlayingTeam)

func _TurnPass(ActionPerformed: String = "Normal"):
	if ActionPerformed == "NewCard":
		TurnCount = TurnCount - 2
	if ActionPerformed == "Normal":
		TurnCount = TurnCount - 1
	
	if TurnCount <= 0:
		if CurrentPlayingTeam == "Blue":
			CurrentPlayingTeam = "Red"
			TurnCount = 7
			
		elif CurrentPlayingTeam == "Red":
			CurrentPlayingTeam = "Blue"
			TurnCount = 7
			SignalManager.AITurnPassoff.emit()
			
	print("---------------------------------------------------------------------")
	print("TURN DATA")
	print(CurrentPlayingTeam)
	print("turn number ", TurnCount)

#reuse funcs
func CreateCard(CardNumber: int, Type: String, Team: String = "Blue", LocationOverrideEnable: bool = false, LocationOverride: Vector2 = Vector2(0, 0)):
	if Type == "Num":
		
		var CardInstance = NumCard.instantiate()
		
		# puts card at current selection
		if LocationOverrideEnable == false:
			if Team == "Blue":
				CardInstance.global_position = Vector2(BackLineRange.call(),BackLineB)
			elif Team == "Red":
				CardInstance.global_position = Vector2(BackLineRange.call(),BackLineR)
		if LocationOverrideEnable == true:
			CardInstance.global_position = LocationOverride

		#id
		CardInstance.CardID = IDNum
		IDNum = IDNum + 1

		#team assignment
		CardInstance.Team = Team
	
		CardInstance.CardType = CardNumber

		add_child(CardInstance)

	#UNUSED BUT KEEPING JUST INCASE
	if Type == "QuickBase":
		for i in range(2):
			var CardInstance = BaseCard.instantiate()
			#the for loop handles the id too
			if i == 0:
				CardInstance.CardID = i
				CardInstance.Team = "Blue"
				CardInstance.position = Vector2(200,50)
				add_child(CardInstance)
			if i == 1:
				CardInstance.CardID = i
				CardInstance.Team = "Red"
				CardInstance.position = Vector2(270, 1000)
				add_child(CardInstance)
	
	if Type == "Base":
		var CardInstance = BaseCard.instantiate()
		CardInstance.Team = Team
		CardInstance.position = LocationOverride
		add_child(CardInstance)
		if Team == "Blue":
			CardInstance.CardID = 0
		if Team == "Red":
			CardInstance.CardID = 1
	
	else:
		print("Wrong card type given, card type:" + str(Type))

func AttackCall(IDOveride: int = -1):
	SignalManager.AttackInit.emit(IDOveride)
	SignalManager.AttackReceiverSignal.emit(IDOveride)
