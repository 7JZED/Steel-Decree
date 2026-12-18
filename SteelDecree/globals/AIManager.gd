extends Node2D

var CardList: Array
var CardListID
var EnemyBase: Node2D
var FriendlyBase: Node2D
var BaseDangerList: Array

var ActiveCards: Dictionary = {}


signal AICollsionCarrier(send)
signal AITurnPassoff(Cards)
signal AICardInfoRequest(DataRequested)
signal AICardInfoPassoff(Data)

func _ready() -> void:
	SignalManager.AITurnPassoff.connect(_MainLoop)
	SignalManager.AICollsionCarrier.connect(_NewData)
	SignalManager.AICardInfoRequest.connect(_InfoRequest)
	
	for i in get_tree().get_nodes_in_group("Base"):
		if i.is_in_group("Red"):
			EnemyBase = i
		if i.is_in_group("Blue"):
			FriendlyBase = i

func _MainLoop():
	print("---------------------------------------------------------------------")
	print("ai cycle begin")
	if GetHighestBlueCards() == []:
		print("No cards to work with, spawning cards")
		CardManager.CreateCard(10, "Num", "Blue", false)
		SignalManager.ActionPerformed.emit("NewCard")
		CardManager.CreateCard(10, "Num", "Blue", false)
		SignalManager.ActionPerformed.emit("NewCard")
	var SelectedCards: Array = GetHighestBlueCards()
	if GetHighestBlueCards() != []:
		print("Cards found, starting turn")
		#grabs top 5 cards
		SelectedCards = SelectedCards.slice(0, 5)
		#intial attacking
		for i in SelectedCards.size():
			print("AI loop")
			#checks if they exist to prevent errors
			if SelectedCards.size() > i:
				SignalManager.AITurnPassoff.emit(SelectedCards[i])
				await AITurn(SelectedCards[i].position)
			else:
				break


## ai turn runoff
	if CardManager.TurnCount >= 0:
		for turn in CardManager.TurnCount:
			print("---------------------------------------------------------------------")
			print("Ai Turn Runoff")
			print("turns left " + str(CardManager.TurnCount))
			SelectedCards.shuffle()
			for i in GetHighestRedCards():
				if BaseDangerList.size() == 0: ## checks to see if the base is in danger
					SignalManager.AITurnPassoff.emit(SelectedCards.front())
					print("chose " + str(i)+ " to perform next move")
				else:
					if randi_range(1,3) == 1: #random cahcne to spawn card
						CardManager.CreateCard(randi_range(1, 10), "Num", "Blue")
						await AITurn(Vector2(1115, 1400))
					else:
						SignalManager.AITurnPassoff.emit(SelectedCards.front()) #regular passoff
						await AITurn(SelectedCards.front())

#region dont open dis cuh its legacy broooo

## not usebale at the moment (maybe)
func _NewData(send):
	var IDTemp = send.CardID
	if send.size() >= 1:
		ActiveCards[str(IDTemp) + " NEARBY"] = send
		#print("---------------------------------------------------------------------")
		#print("NEW AI COLLISION DATA")
		#print(JSON.stringify(ActiveCards, "\t"))
	else:
		ActiveCards[str(IDTemp) + " NEARBY"] = {}
		IDTemp = send.CardID
		#print("---------------------------------------------------------------------")
		#print("NEW AI COLLISION DATA")
		#print(JSON.stringify(ActiveCards, "\t"))

#endregion

func _InfoRequest(DataRequested):
	if DataRequested == "RedHighest":
		AICardInfoPassoff.emit(GetHighestRedCards)

# RE USABLE FUNCS --------------------------------------------------------------
func GetHighestRedCards():
	var Nodes = get_tree().get_nodes_in_group("Red")
	var PrevHighH = -1
	var PrevHighNodes = []
	for node in Nodes:
		if not node.is_in_group("Base"):
			if node.get("CardHealth") > PrevHighH:
				PrevHighNodes = [node]
				PrevHighH = node.get("CardHealth")
			elif node.get("CardHealth") == PrevHighH:
				PrevHighNodes.append(node)
	return PrevHighNodes

func GetHighestBlueCards():
	var Nodes = get_tree().get_nodes_in_group("Blue")
	var PrevHighH = -1
	var PrevHighNodes = []
	for node in Nodes:
		if not node.is_in_group("Base"):
			if node.get("CardHealth") > PrevHighH:
				PrevHighNodes = [node]
				PrevHighH = node.get("CardHealth")
			elif node.get("CardHealth") == PrevHighH:
				PrevHighNodes.append(node)
	return PrevHighNodes

func AITurn(CamJump):
	SignalManager.CameraJump.emit(CamJump)
	await get_tree().create_timer(2).timeout
