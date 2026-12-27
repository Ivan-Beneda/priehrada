extends RefCounted
## One tile for the whole reservoir. No runtime network, readback or image files.
## Kept in memory for the session so every yard sees the same weathering.

const Dock := preload("res://dock.gd")
static var field: ImageTexture

static func grain() -> ImageTexture:
	if not field:
		var noise := FastNoiseLite.new()
		noise.seed = 6257
		noise.frequency = 0.0173
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		noise.fractal_octaves = 6
		noise.fractal_gain = 0.568
		var tile := noise.get_seamless_image(512,512)
		tile.generate_mipmaps()
		field = ImageTexture.create_from_image(tile)
	return field

static func floor_mask(dock: Dock) -> ImageTexture:
	# A cheap footprint approximation from the real collision survey, with a
	# 1 m falloff. It survives the low-detail mode without screen-space effects.
	var mask := Image.create(256,512,false,Image.FORMAT_L8)
	mask.fill(Color.WHITE)
	for margin in range(10,-1,-1):
		var brightness := 1.0 - 0.57 * pow(1.0 - float(margin)/10.0,2.4)
		for obstacle in dock.solid:
			if obstacle.bounds.position.y > 0.01:
				continue
			var x := 8.0 * (16 + obstacle.bounds.position.x)
			var z := 8.0 * (58 + obstacle.bounds.position.z)
			var footprint := Rect2i(floori(x),floori(z),ceili(8 * obstacle.span.x),ceili(8 * obstacle.span.z))
			mask.fill_rect(footprint.grow(margin),Color(brightness,brightness,brightness))
	mask.generate_mipmaps()
	return ImageTexture.create_from_image(mask)
