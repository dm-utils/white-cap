extends SceneTree
## Android launcher icons from icon.svg (White Kit design 16.3): godot --headless --path . -s res://tools/android_icons.gd
## 192 legacy icon: opaque full square like the iOS icon. Adaptive 108 dp (432 px): flat background plus the logo
## w/o its background rect, clipped to the 66 dp safe circle (264 px) so no launcher mask cuts into it

const BG := Color("#7FD8F0")
const DIR := "res://export/android/icons"
const MAIN := "res://export/android/icons/icon_192.png"
const FOREGROUND := "res://export/android/icons/adaptive_foreground_432.png"
const BACKGROUND := "res://export/android/icons/adaptive_background_432.png"
const ADAPTIVE := 432
const SAFE := 264


static func svg(n: int, with_bg: bool) -> Image:
	var text := FileAccess.get_file_as_string("res://icon.svg")
	if not with_bg:
		# first rect is the full-size background
		var rx := RegEx.create_from_string("<rect width=\"128\" height=\"128\"[^>]*/>")
		text = rx.sub(text, "")
	var img := Image.new()
	img.load_svg_from_string(text, n / 128.0)
	img.convert(Image.FORMAT_RGBA8)
	return img


static func main_icon() -> Image:
	var img := Image.create(192, 192, false, Image.FORMAT_RGBA8)
	img.fill(BG)
	var art := svg(192, true)
	img.blend_rect(art, Rect2i(Vector2i.ZERO, art.get_size()), Vector2i.ZERO)
	img.convert(Image.FORMAT_RGB8)
	return img


static func foreground() -> Image:
	var img := Image.create(ADAPTIVE, ADAPTIVE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var art := svg(SAFE, false)
	var off := (ADAPTIVE - SAFE) / 2
	img.blit_rect(art, Rect2i(Vector2i.ZERO, art.get_size()), Vector2i(off, off))
	var c := ADAPTIVE / 2.0
	var r := SAFE / 2.0
	for y in ADAPTIVE:
		for x in ADAPTIVE:
			var d := Vector2(x + 0.5 - c, y + 0.5 - c).length()
			if d > r - 0.5:
				# 1 px soft edge
				var px := img.get_pixel(x, y)
				px.a *= clampf(r + 0.5 - d, 0.0, 1.0)
				img.set_pixel(x, y, px)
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
