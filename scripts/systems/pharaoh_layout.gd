class_name PharaohLayout
extends RefCounted

const ART_PATH := "res://assets/art/pharaoh_exe.png"
const WIDTH := 3344.0
const HEIGHT := 1426.0
const FLOORS := [610.0, 1170.0] # Top lane (Anubis towers) and bottom lane (Catacombs)
const MIDDLE := 940.0
const CORES := [Vector2(290.0, 560.0), Vector2(3054.0, 560.0)]
const TOWER_XS := [780.0, 1235.0] # Inner & outer Anubis cannon towers per side
const ELEVATORS := [1240.0, 1672.0, 2104.0]
const JUNGLE_SPHINX := [Vector2(1110.0, 960.0), Vector2(1672.0, 960.0), Vector2(2234.0, 960.0)]

static func mirror(side: int, x: float) -> float:
	return x if side == 0 else WIDTH - x

static func tower_positions() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for side in 2:
		for lane in 2:
			for i in TOWER_XS.size():
				list.append({
					"team": side,
					"lane": lane,
					"outer": i == 1,
					"pos": Vector2(mirror(side, TOWER_XS[i]), FLOORS[lane]),
				})
	return list
