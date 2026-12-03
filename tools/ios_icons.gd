extends SceneTree
## iOS app icons from icon.svg: godot --headless --path . -s res://tools/ios_icons.gd
## App Store rejects alpha: square corners (no rx), wave extended left past the edge, rgb output. Every size rendered from the svg.
## Also the blank launch image: transparent, so the launch screen is the bare background colour.

# 114, 128, 136, 192: options of the 4.7.2 preset that have no exact size otherwise
const SIZES: Array[int] = [1024, 192, 180, 167, 152, 136, 128, 120, 114, 87, 80, 76, 60, 58, 40, 29, 20]
const DIR := "res://export/ios/icons"
const BLANK := "res://export/ios/blank.png"
const BLANK_SIZE := 64


## svg w/o rounded corners; wave starts off-canvas so the bottom-left edge is water too
static func square(svg: String) -> String:
	return svg.replace(' rx="24"', "").replace("M8 92 Q", "M-8 92 L8 92 Q").replace("H8 Z", "H-8 Z")


static func render(n: int) -> Image:
	var img := Image.new()
	img.load_svg_from_string(square(FileAccess.get_file_as_string("res://icon.svg")), n / 128.0)
	img.convert(Image.FORMAT_RGBA8)
	return img


## true when every pixel has alpha 255
static func opaque(img: Image) -> bool:
	var data := img.get_data()
	for i in range(3, data.size(), 4):
		if data[i] != 255:
			return false
	return true


static func blank() -> Image:
	var img := Image.create(BLANK_SIZE, BLANK_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	for n in SIZES:
		var path := "%s/icon_%d.png" % [DIR, n]
		var img := render(n)
		if not opaque(img):
			print("%s has alpha" % path)
			quit(1)
			return
		img.convert(Image.FORMAT_RGB8)
		var err := img.save_png(path)
		print("%s %s" % [path, "ok" if err == OK else "error %d" % err])
		if err != OK:
			quit(1)
			return
	var err := blank().save_png(BLANK)
	print("%s %s" % [BLANK, "ok" if err == OK else "error %d" % err])
	quit(0 if err == OK else 1)
