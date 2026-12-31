class_name NetWorldSync
extends RefCounted

static func build_team_snapshot(world, viewer_team: int, viewer_positions: Array) -> Dictionary:
	var units_out := []
	for u in world.units:
		if not is_instance_valid(u) or u.hp <= 0:
			continue
		if not NetSession.can_team_see(viewer_team, viewer_positions, u.team, u.position, world.FOG):
			continue
		units_out.append({
			"id": u.get_instance_id(),
			"kind": u.kind,
			"team": u.team,
			"pos": u.position,
			"hp": u.hp,
			"max_hp": u.max_hp,
		})
	return {
		"elapsed": world.elapsed,
		"wave": world.wave,
		"blood_moon": world.blood_moon_active,
		"blood_moon_timer": world.blood_moon_timer,
		"xp": world.progress.xp.duplicate(),
		"units": units_out,
	}
