extends Node
## Marketing renders: anything the game can draw, drawn by the real render chain (Main's View, bloom and the Crt
## pass, CRT off) at any scale, keyed out to a transparent PNG cropped to what was drawn. For logos, cards and other
## pieces to drop into artifacts, store pages and posts. Run it with:  tests/run.sh render          (every list)
##                                                                     tests/run.sh render logo     (only those lists)
## PNGs go to docs/business/media/render/<list>/<name>@<scale>x.png, loops to <name>@<scale>x.mp4.
##
## Main runs offscreen inside Stage, a SubViewport sized 1280 x 720 times the scale, so Main's own _fit sets View's
## size and glow levels as it would for a window that big: no window or virtual screen limits the size. Key then
## turns Stage's picture into alpha: the backdrop is black and glow only adds light, so a pixel's brightest channel
## is how much of it is there (alpha), and its colour divided by that is what shows. Over black it is exact; over the
## game's dark base it is close; over a light page the glow reads as a tint.
##
## ADDING RENDERS. One file per list, tests/renders/<list>.gd, with one function:
##
##     extends RefCounted
##     func renders() -> Array[Dictionary]:
##         return [{"name": "logo", "make": func() -> Control: return Logo.new(), "scales": [1, 2, 4]}]
##
##   name     the file name, before @<scale>x.png
##   make     a Callable returning a fresh node. It goes in Main's Screen (themed, 1280 x 720 coordinates, filling
##            it) on a black backdrop. Anything that moves should hold still: the picture is taken after `settle`
##   scales   the scales to render at, 1 being 1280 x 720. Default [1, 2, 4]
##   settle   frames to wait before the picture. Default 4
##   opaque   true: the whole 1280 x 720 frame on the game's base colour, not keyed or cropped. Default false
##   seconds  a loop this long instead of a still: FPS frames a second, each after frame.call(node, t) with t from 0
##            up to `seconds` (not including it, so the last frame runs into the first). run.sh encodes them to mp4
##   frame    with seconds: a Callable(node, t) that sets the node to t s into its loop and redraws it

const LISTS := "res://tests/renders"
const OUT := "res://docs/business/media/render"
const FRAMES := "res://tests/out/render/frames"  ## a loop's PNGs, <list>/<name>@<scale>x/0000.png, and its fps
const FPS := 30
const KEYS := ["name", "make", "scales", "settle", "opaque", "seconds", "frame"]
## Key's shader: alpha is the brightest channel, colour is unmultiplied by it, written as it is (no blend).
const KEY := "shader_type canvas_item;\nrender_mode blend_disabled;\nvoid fragment() {\n\tvec3 c = texture(TEXTURE, UV).rgb;\n\tfloat a = max(c.r, max(c.g, c.b));\n\tCOLOR = vec4(a > 0.0 ? c / a : c, a);\n}\n"

var _made := 0


func _ready() -> void:
	var only := OS.get_cmdline_user_args()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)  # a hidden window gets no vblank to wait on
	get_window().size = Vector2i(64, 64)  # it shows nothing; the pictures are Key's
	Progress.use("res://tests/out/render/save.json")
	Settings.use("res://tests/out/render/settings.cfg")
	Settings.crt = false
	var stage := SubViewport.new()
	stage.size_2d_override = Vector2i(Main.FRAME)
	stage.size_2d_override_stretch = true
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(stage)
	var key := SubViewport.new()
	key.transparent_bg = true
	key.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var picture := TextureRect.new()
	picture.texture = stage.get_texture()
	var shader := Shader.new()
	shader.code = KEY
	var keyed := ShaderMaterial.new()
	keyed.shader = shader
	key.add_child(picture)
	add_child(key)
	var main: Main = (load("res://src/main.tscn") as PackedScene).instantiate()
	stage.add_child(main)
	var backdrop := main.get_node(^"View/Backdrop") as CanvasItem
	_clear(ProjectSettings.globalize_path(FRAMES))

	var files := Array(DirAccess.get_files_at(LISTS)).filter(func(f: String) -> bool: return f.ends_with(".gd"))
	files.sort()
	for file: String in files:
		var list := file.get_basename()
		if not only.is_empty() and not list in only:
			continue
		var dir := ProjectSettings.globalize_path(OUT.path_join(list))
		DirAccess.make_dir_recursive_absolute(dir)
		var lane: RefCounted = (load(LISTS.path_join(file)) as GDScript).new()  # kept so its callables stay alive
		for piece: Dictionary in lane.renders():
			for k: String in piece:
				assert(k in KEYS, "%s: a render has no key \"%s\"" % [list, k])
			var opaque: bool = piece.get("opaque", false)
			backdrop.visible = opaque  # keyed, View is clear, so the backdrop is black: the key needs it
			main.view.transparent_bg = not opaque
			picture.material = null if opaque else keyed
			for scale: float in piece.get("scales", [1, 2, 4]):
				var size := Vector2i((Main.FRAME * scale).round())
				stage.size = size
				key.size = size
				picture.size = size
				main._fit()
				for child in main.screen.get_children():
					child.free()
				var node: Node = (piece.make as Callable).call()
				main.screen.add_child(node)
				for i: int in piece.get("settle", 4):
					await get_tree().process_frame
				var file_name := "%s@%sx" % [piece.name, str(scale).trim_suffix(".0")]
				if not piece.has("seconds"):
					await RenderingServer.frame_post_draw
					_save(key, dir.path_join(file_name + ".png"), not opaque)
					continue
				var frames := ProjectSettings.globalize_path(FRAMES).path_join(list).path_join(file_name)
				DirAccess.make_dir_recursive_absolute(frames)
				FileAccess.open(frames.path_join("fps"), FileAccess.WRITE).store_string(str(FPS))
				var count := roundi(piece.seconds * FPS)
				for i in count:
					(piece.frame as Callable).call(node, piece.seconds * i / count)
					await get_tree().process_frame  # two: Key may draw before Stage in a frame
					await get_tree().process_frame
					await RenderingServer.frame_post_draw
					_save(key, frames.path_join("%04d.png" % i), false, i == 0)
	print("%d render(s) in %s" % [_made, ProjectSettings.globalize_path(OUT)])
	get_tree().quit()


func _save(key: SubViewport, path: String, crop: bool, report := true) -> void:
	var image := key.get_texture().get_image()
	if crop:
		image = image.get_region(image.get_used_rect())
	image.save_png(path)
	if report:
		print("%s  %dx%d" % [path, image.get_width(), image.get_height()])
		_made += 1


## Deletes the files under `dir` and the folders that held them, so no old loop is encoded again.
func _clear(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for sub in DirAccess.get_directories_at(dir):
		_clear(dir.path_join(sub))
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file))
	DirAccess.remove_absolute(dir)
