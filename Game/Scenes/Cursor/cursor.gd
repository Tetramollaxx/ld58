extends Area2D
class_name Cursor 


var CollidingWith : Area2D

var tooltip_with : Card


func _ready():
	G.cursor = self

func _process(_delta : float):
	global_position = get_global_mouse_position()
	
	if get_overlapping_areas():
		CollidingWith = get_overlapping_areas()[0]
	else:
		CollidingWith = null
		%Tooltip.HideTooltip()
	if CollidingWith != tooltip_with:
		%Tooltip.HideTooltip()
	if CollidingWith is Card and G.main.DraggingCard == null:
		if G.PlayerCanInput and %Tooltip.visible == false:
			var tooltip_data : TagTooltipData = CollidingWith.data.GetTagByType(TagTooltipData)
			var age = CollidingWith.data.GetTagByType(TagCardAge).Age
			var worth = CollidingWith.data.GetTagByType(TagCardWorth).card_worth
			var job_tag = CollidingWith.data.GetTagByType(TagCardProfession)
			var job = job_tag.ProfessionNames[job_tag.profession]
			tooltip_with = CollidingWith
			%Tooltip.ShowTooltip(tooltip_data.Name, tooltip_data.Description, age, worth, job)
	else:
		%Tooltip.HideTooltip()
		
