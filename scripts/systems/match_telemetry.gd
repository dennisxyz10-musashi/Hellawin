class_name MatchTelemetry
extends RefCounted

const HISTORY_PATH := "user://match_history.json"
const BOT_MODE := "3v3 • Bots"

static func duration_summary(records: Array) -> String:
	var count := 0
	var in_range := 0
	var total := 0.0
	for row in records:
		if row.get("mode") != BOT_MODE or row.get("finished") != true:
			continue
		var seconds: Variant = row.get("elapsed_s")
		if not (seconds is int or seconds is float) or not is_finite(seconds) or seconds <= 0:
			continue
		count += 1
		total += seconds
		if seconds >= 900 and seconds <= 1500:
			in_range += 1
	if count == 0:
		return "Conclua um 3v3 com bots para ver a duração média."
	var average := roundi(total / count)
	return "3v3 com bots    •    Média %02d:%02d    •    Entre 15 e 25 min   %d/%d" % [
		floori(average / 60.0), average % 60, in_range, count]

static func lineups(world) -> Array:
	var teams := [[],[]]
	if not world.has_method("trade"):
		return []
	for fighter in world.fighters:
		var side: int = world.progress.teams[fighter]
		teams[side].append(fighter.get_node("Combat").definition.kit)
	return teams

static func valid_lineups(value: Variant) -> bool:
	if not value is Array or value.size()!=2:
		return false
	for team in value:
		if not team is Array or team.is_empty() or team.size()>3:
			return false
		for kit in team:
			if not (kit is int or kit is float) or not is_finite(kit) or kit<0 or kit>=HeroDefinition.Kit.size() or kit!=int(kit):
				return false
	return value[0].size()==value[1].size()

# Só partidas locais completas com os seis heróis distintos podem ser refeitas.
static func bot_records(history: Array) -> Array:
	var records := []
	for row in history:
		if not row is Dictionary or row.get("mode")!=BOT_MODE or row.get("finished")!=true:
			continue
		var teams: Variant = row.get("lineups")
		if not valid_lineups(teams) or teams[0].size()!=3 or row.get("team")!=0:
			continue
		if row.get("kit")!=teams[0][0] or (row.get("winner")!=0 and row.get("winner")!=1):
			continue
		var unique := {}
		for kit in teams[0]+teams[1]:
			unique[int(kit)] = true
		if unique.size()==6:
			records.append(row)
	return records

static func trio_summary(records: Array, picks: Array) -> String:
	var wins := 0
	var count := 0
	var seconds := 0.0
	for row in records:
		var duration: Variant = row.get("elapsed_s")
		if not (duration is int or duration is float) or not is_finite(duration) or duration<=0:
			continue
		var team: Array = row.lineups[0].map(func(id): return int(id))
		if not picks.all(func(id): return team.has(id)):
			continue
		count += 1
		wins += int(row.winner==0)
		seconds += duration
	if count==0:
		return "Seu trio ainda não tem partidas registradas."
	var avg := roundi(seconds/count)
	return "Seu trio   •   %dV  %dD   •   Média %02d:%02d" % [wins,count-wins,floori(avg/60.0),avg%60]

static func capture(world) -> Dictionary:
	var hero_name := ""
	if is_instance_valid(world.hero) and world.hero.has_node("Combat"):
		hero_name = world.hero.get_node("Combat").definition.hero_name
	return {
		"elapsed_s": snappedf(world.elapsed, 0.1),
		"version": ProjectSettings.get_setting("application/config/version"),
		"siege_s": snappedf(world.elapsed-world.opened_at,0.1) if world.opened_at>=0 and world.opened_at<=world.elapsed else -1.0,
		"winner": world.winner,
		"team": world.progress.local_team,
		"mode": "Sala privada" if world.online_match else (BOT_MODE if world.has_method("trade") else ("Solo • Egito" if world.egyptian else "Solo")),
		"lineups": lineups(world),
		"kit": world.hero.get_node("Combat").definition.kit,
		"date": Time.get_date_string_from_system(),
		"finished": world.finished,
		"hero": hero_name,
		"wave": world.wave,
		"level_blue": world.progress.level(0),
		"level_red": world.progress.level(1),
		"towers_blue": world.towers(0),
		"towers_red": world.towers(1),
		"deaths": world.deaths,
		"last_hits": world.last_hits,
		"jungle_kills": world.jungle_kills,
		"opened_at_s": snappedf(world.opened_at, 0.1),
		"gold": world.progress.wallets.get(world.hero, 0),
	}

static func format_summary(record: Dictionary) -> String:
	var mins := int(float(record.get("elapsed_s", 0.0)) / 60.0)
	var secs := int(record.get("elapsed_s", 0.0)) % 60
	return "%s | %02d:%02d | Nv.%d vs Nv.%d | Torres %d-%d | Mortes %d | Farm %d+%d | %dG" % [
		record.get("hero", "?"), mins, secs,
		int(record.get("level_blue", 1)), int(record.get("level_red", 1)),
		int(record.get("towers_blue", 0)), int(record.get("towers_red", 0)),
		int(record.get("deaths", 0)), int(record.get("last_hits", 0)),
		int(record.get("jungle_kills", 0)), int(record.get("gold", 0)),
	]

static func history_from(path := HISTORY_PATH) -> Array:
	if not FileAccess.file_exists(path):
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed.filter(func(row): return row is Dictionary) if parsed is Array else []

static func save_record(record: Dictionary, path := HISTORY_PATH) -> bool:
	var history := history_from(path)
	if history.is_empty() and FileAccess.file_exists(path) and FileAccess.get_file_as_string(path).strip_edges()!="[]":
		return false
	history.append(record)
	history = history.slice(-50)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(history, "\t"))
	return true
