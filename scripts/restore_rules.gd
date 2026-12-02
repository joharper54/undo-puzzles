extends RefCounted
class_name RestoreRules

## A wrecked piece may be restored only when every id in pinned_by is already
## restored and every id in requires is already restored. Pieces that do not
## wait on each other may be restored in either order.

static func unmet_pinned(piece: Dictionary, restored: Dictionary) -> String:
	for dep in piece.get("pinned_by", []):
		var key := str(dep)
		if not restored.has(key):
			return key
	return ""


static func unmet_requires(piece: Dictionary, restored: Dictionary) -> String:
	for dep in piece.get("requires", []):
		var key := str(dep)
		if not restored.has(key):
			return key
	return ""


static func is_legal(piece: Dictionary, restored: Dictionary) -> bool:
	return unmet_pinned(piece, restored) == "" and unmet_requires(piece, restored) == ""


static func fail_reason(piece: Dictionary, by_id: Dictionary, restored: Dictionary) -> String:
	var pin := unmet_pinned(piece, restored)
	if pin != "":
		return "The %s is still on it." % _name_of(pin, by_id)
	var req := unmet_requires(piece, restored)
	if req != "":
		return "It needs the %s back first." % _name_of(req, by_id)
	return ""


static func recommended_id(preferred: Array, by_id: Dictionary, restored: Dictionary) -> String:
	for id in preferred:
		var key := str(id)
		if restored.has(key) or not by_id.has(key):
			continue
		if is_legal(by_id[key], restored):
			return key
	return ""


## Among wrecked pieces whose tap rect contains the point, pick the highest
## wrecked.z. Ties break to the smaller tap area, then the earlier file order.
static func hit_test(pieces: Array, point: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var best_z := -999999
	var best_area := 0
	var found := false
	for piece in pieces:
		if str(piece.get("status", "wrecked")) != "wrecked":
			continue
		var tap: Dictionary = piece.get("tap", {})
		if tap.is_empty():
			continue
		var rect := Rect2(
			float(tap.get("x", 0)),
			float(tap.get("y", 0)),
			float(tap.get("w", 0)),
			float(tap.get("h", 0))
		)
		if not rect.has_point(point):
			continue
		var wrecked: Dictionary = piece.get("wrecked", {})
		var z := int(wrecked.get("z", 0))
		var area := int(round(float(tap.get("w", 0)) * float(tap.get("h", 0))))
		if not found or z > best_z or (z == best_z and area < best_area):
			found = true
			best = piece
			best_z = z
			best_area = area
	return best


static func order_is_valid(pieces: Array, order: Array) -> bool:
	var by := by_id(pieces)
	if order.size() != pieces.size():
		return false
	var restored := {}
	var seen := {}
	for id in order:
		var key := str(id)
		if seen.has(key) or not by.has(key):
			return false
		if not is_legal(by[key], restored):
			return false
		seen[key] = true
		restored[key] = true
	return true


static func is_solvable(pieces: Array) -> bool:
	var by := by_id(pieces)
	if by.size() != pieces.size() or by.is_empty():
		return false
	var indeg := {}
	var dependents := {}
	for id in by.keys():
		indeg[id] = 0
		dependents[id] = []
	for id in by.keys():
		var piece: Dictionary = by[id]
		var deps := {}
		for dep in piece.get("pinned_by", []):
			deps[str(dep)] = true
		for dep in piece.get("requires", []):
			deps[str(dep)] = true
		for dep in deps.keys():
			if dep == id or not by.has(dep):
				return false
			indeg[id] = int(indeg[id]) + 1
			dependents[dep].append(id)
	var queue: Array = []
	for id in indeg.keys():
		if int(indeg[id]) == 0:
			queue.append(id)
	var seen := 0
	var head := 0
	while head < queue.size():
		var current = queue[head]
		head += 1
		seen += 1
		for child in dependents[current]:
			indeg[child] = int(indeg[child]) - 1
			if int(indeg[child]) == 0:
				queue.append(child)
	return seen == by.size()


static func count_valid_orders(pieces: Array) -> int:
	var n := pieces.size()
	if n == 0 or n > 16 or not is_solvable(pieces):
		return 0
	var dp: Array[int] = []
	dp.resize(1 << n)
	dp[0] = 1
	for mask in range(1 << n):
		if dp[mask] == 0:
			continue
		var restored := {}
		for i in n:
			if mask & (1 << i):
				restored[str(pieces[i]["id"])] = true
		for i in n:
			if mask & (1 << i):
				continue
			if is_legal(pieces[i], restored):
				var next: int = mask | (1 << i)
				dp[next] = dp[next] + dp[mask]
	return dp[(1 << n) - 1]


static func star_count(wrong_taps: int, hints_used: bool, two_max_misses: int) -> int:
	if wrong_taps == 0 and not hints_used:
		return 3
	var misses := wrong_taps + (1 if hints_used else 0)
	if misses <= two_max_misses:
		return 2
	return 1


static func by_id(pieces: Array) -> Dictionary:
	var by := {}
	for piece in pieces:
		by[str(piece["id"])] = piece
	return by


static func _name_of(id: String, by_id_map: Dictionary) -> String:
	if by_id_map.has(id):
		return str(by_id_map[id].get("name", id))
	return id
