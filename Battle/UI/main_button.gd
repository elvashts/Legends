extends Button

var fn

func setup(s, f):
	$'.'.text = s
	fn = f

func _on_pressed():
	fn.call()
