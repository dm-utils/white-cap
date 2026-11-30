extends SceneTree
## CI test app: appends preset "Android Debug", a copy of "Android" as plain APK under <package>.debug,
## so the test app installs next to the Play app. Rewrites export_presets.cfg; CI checkout only
##   godot --headless --path . -s res://tools/android_debug_preset.gd -- build/android/<game>-debug.apk

const PRESETS := "res://export_presets.cfg"
const SOURCE := "Android"
const NAME := "Android Debug"
const SUFFIX := ".debug"


static func find(cfg: ConfigFile, preset_name: String) -> int:
	var i := 0
	while cfg.has_section("preset.%d" % i):
		if cfg.get_value("preset.%d" % i, "name", "") == preset_name:
			return i
		i += 1
	return -1


## Adds the debug preset to cfg; returns "" or an error
static func add_debug_preset(cfg: ConfigFile, export_path: String) -> String:
	var src := find(cfg, SOURCE)
	if src < 0:
		return "no preset named " + SOURCE
	if find(cfg, NAME) >= 0:
		return "preset %s already exists" % NAME
	var dst := 0
	while cfg.has_section("preset.%d" % dst):
		dst += 1
	for suffix in ["", ".options"]:
		var from := "preset.%d%s" % [src, suffix]
		for key in cfg.get_section_keys(from):
			cfg.set_value("preset.%d%s" % [dst, suffix], key, cfg.get_value(from, key))
	var base := "preset.%d" % dst
	var opt := base + ".options"
	var package: String = cfg.get_value(opt, "package/unique_name", "")
	if package == "" or package.ends_with(SUFFIX):
		return "unexpected package " + package
	cfg.set_value(base, "name", NAME)
	cfg.set_value(base, "export_path", export_path)
	cfg.set_value(opt, "package/unique_name", package + SUFFIX)
	cfg.set_value(opt, "package/signed", true)
	# prebuilt apk template: no gradle, so no aab and no sdk overrides (godot refuses them w/o gradle)
	cfg.set_value(opt, "gradle_build/use_gradle_build", false)
	cfg.set_value(opt, "gradle_build/export_format", 0)
	cfg.set_value(opt, "gradle_build/min_sdk", "")
	cfg.set_value(opt, "gradle_build/target_sdk", "")
	return ""


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1 or not args[0].ends_with(".apk"):
		printerr("usage: -s res://tools/android_debug_preset.gd -- <path>.apk")
		quit(2)
		return
	var cfg := ConfigFile.new()
	var err := cfg.load(PRESETS)
	if err != OK:
		printerr("cannot read %s: %d" % [PRESETS, err])
		quit(1)
		return
	var msg := add_debug_preset(cfg, args[0])
	if msg != "":
		printerr(msg)
		quit(1)
		return
	err = cfg.save(PRESETS)
	print("%s: preset %s %s" % [PRESETS, NAME, "ok" if err == OK else "error %d" % err])
	quit(0 if err == OK else 1)
