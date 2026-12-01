extends RefCounted
## Screen size and the 15-bit-friendly palette (every channel a multiple of 8), shared by all drawing code.

const W := 240
const H := 160

const BG := Color(8 / 255.0, 8 / 255.0, 24 / 255.0)
const BG_FLASH := Color(40 / 255.0, 56 / 255.0, 112 / 255.0)
const DIM := Color(40 / 255.0, 56 / 255.0, 112 / 255.0)
const MID := Color(88 / 255.0, 120 / 255.0, 200 / 255.0)
const WHITE := Color(248 / 255.0, 248 / 255.0, 248 / 255.0)
const PLAYER := Color(248 / 255.0, 176 / 255.0, 48 / 255.0)
const CPU := Color(248 / 255.0, 72 / 255.0, 112 / 255.0)
const SPARK := Color(248 / 255.0, 248 / 255.0, 160 / 255.0)
const GEM := Color(96 / 255.0, 232 / 255.0, 232 / 255.0)
const BOSS := Color(248 / 255.0, 56 / 255.0, 56 / 255.0)
