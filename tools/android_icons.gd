extends SceneTree
## Android launcher icons from icon.svg: godot --headless --path . -s res://tools/android_icons.gd
## Legacy 192 icon keeps the rounded svg corners; adaptive icon is 108 dp (432 px) foreground plus solid background,
## art drawn at the 72 dp visible viewport (288 px) so a rounded-square mask shows it like the iOS icon

const BG := Color("#7FD8F0")
const DIR := "res://export/android"
const MAIN := "res://export/android/icon_192.png"
const FOREGROUND := "res://export/android/icon_foreground_432.png"
const BACKGROUND := "res://export/android/icon_background_432.png"
const ADAPTIVE := 432
const VIEWPORT := 288


static func svg(n: int) -> Image:
	var img := Image.new()
	img.load_svg_from_string(FileAccess.get_file_as_string("res://icon.svg"), n / 128.0)
	img.convert(Image.FORMAT_RGBA8)
	return img


static func main_icon() -> Image:
	return svg(192)


static func foreground() -> Image:
	var img := Image.create(ADAPTIVE, ADAPTIVE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var art := svg(VIEWPORT)
	var off := (ADAPTIVE - VIEWPORT) / 2
	img.blit_rect(art, Rect2i(Vector2i.ZERO, art.get_size()), Vector2i(off, off))
	return img


static func background() -> Image:
	var img := Image.create(ADAPTIVE, ADAPTIVE, false, Image.FORMAT_RGB8)
	img.fill(BG)
	return img


static func all() -> Dictionary:
	return {MAIN: main_icon(), FOREGROUND: foreground(), BACKGROUND: background()}


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var icons := all()
	for path in icons:
		var err: int = icons[path].save_png(path)
		print("%s %s" % [path, "ok" if err == OK else "error %d" % err])
		if err != OK:
			quit(1)
			return
	quit(0)
