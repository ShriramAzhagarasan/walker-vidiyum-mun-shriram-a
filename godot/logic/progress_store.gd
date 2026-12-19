extends RefCounted
## Save file: loop progress only (loop, knowledge, notes, completed), CHANGE-BRIEF A10 Part C.
## Injectable `path`; empty by default so tests and scenes loaded without the title do no I/O.
## Writes are atomic: open `<path>.tmp`, close, DirAccess.rename_absolute over `<path>`; if any
## step fails the old file stays as it was. Loads validate the whole file before returning data;
## live state is only changed by the caller, from the validated copy. A "newer" file locks saves
## for the session, so the newer file is never overwritten. A "corrupt" file is renamed to
## `progress.corrupt.json` before the next save or clear.

const VERSION := 1
const CLUE_IDS := ["KNOW_SELVAM", "KNOW_KEYS"]
## CHANGE-BRIEF Revision 2: notes may hold the two knowledge-clue ids plus KEYS_WITH_MANI, the
## phone note that `ask_about_selvam()` writes when Manikandan agrees to hold the keys.
const NOTE_IDS := ["KNOW_SELVAM", "KNOW_KEYS", "KEYS_WITH_MANI"]
const LOOP_MIN := 1
const LOOP_MAX := 99

var path: String = ""
## Last status in {"missing", "ok", "corrupt", "newer", "unwritable"}. Load writes the first
## four; save writes "unwritable" on failure or "ok" on success. The title reads this for the warning.
var last_status := "missing"
## Set true when load() returned "newer"; blocks every save for the whole session.
var save_locked := false
## Sticky: set true the first time save() returns "unwritable" this session, cleared by a good save.
## The UI shows the unwritable warning while this is true, even once last_status moves on.
var unwritable_warned := false
var _corrupt_handled := false

## Loads the file and returns {"status": String, "data": Dictionary}. `data` is valid only when
## status == "ok". Status values: "missing", "ok", "corrupt", "newer".
func load_progress() -> Dictionary:
	if path.is_empty():
		last_status = "missing"
		return {"status": "missing", "data": {}}
	if not FileAccess.file_exists(path):
		last_status = "missing"
		return {"status": "missing", "data": {}}
	var raw := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("progress: not a JSON object at %s" % path)
		last_status = "corrupt"
		return {"status": "corrupt", "data": {}}
	var obj: Dictionary = parsed
	# Rule 2 of Part C: read version BEFORE any other field.
	if not obj.has("version"):
		push_warning("progress: missing version")
		last_status = "corrupt"
		return {"status": "corrupt", "data": {}}
	var ver_v: Variant = obj["version"]
	if typeof(ver_v) != TYPE_FLOAT and typeof(ver_v) != TYPE_INT:
		push_warning("progress: version is not a number")
		last_status = "corrupt"
		return {"status": "corrupt", "data": {}}
	# JSON ints come through as floats; reject anything with a fractional part.
	if typeof(ver_v) == TYPE_FLOAT and ver_v != floor(ver_v):
		push_warning("progress: version is not an integer")
		last_status = "corrupt"
		return {"status": "corrupt", "data": {}}
	var version := int(ver_v)
	if version > VERSION:
		push_warning("progress: saved by a newer version (%d)" % version)
		save_locked = true
		last_status = "newer"
		return {"status": "newer", "data": {}}
	if version < VERSION:
		push_warning("progress: unknown version %d" % version)
		last_status = "corrupt"
		return {"status": "corrupt", "data": {}}
	var validated := _validate_v1(obj)
	if validated.is_empty():
		last_status = "corrupt"
		return {"status": "corrupt", "data": {}}
	last_status = "ok"
	return {"status": "ok", "data": validated}

## Writes `data` atomically. Returns the status: "ok", "unwritable", "newer" (locked) or
## "missing" (empty path: no I/O).
func save(data: Dictionary) -> String:
	if path.is_empty():
		return "missing"
	if save_locked:
		return "newer"
	_handle_corrupt_if_needed()
	var obj := {
		"version": VERSION,
		"loop": int(data.get("loop", 1)),
		"knowledge": _knowledge_dict(data.get("knowledge", {})),
		"notes": _notes_array(data.get("notes", [])),
		"completed": bool(data.get("completed", false)),
	}
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_warning("progress: cannot open %s (err=%d)" % [tmp, FileAccess.get_open_error()])
		last_status = "unwritable"
		unwritable_warned = true
		return "unwritable"
	f.store_string(JSON.stringify(obj))
	f.close()
	var err := DirAccess.rename_absolute(tmp, path)
	if err != OK:
		push_warning("progress: rename %s -> %s failed (err=%d)" % [tmp, path, err])
		if FileAccess.file_exists(tmp):
			DirAccess.remove_absolute(tmp)
		last_status = "unwritable"
		unwritable_warned = true
		return "unwritable"
	last_status = "ok"
	return "ok"

## Removes the file (if present) so the next save writes a fresh one. Respects save_locked.
func clear() -> String:
	if path.is_empty():
		return "missing"
	if save_locked:
		return "newer"
	_handle_corrupt_if_needed()
	if FileAccess.file_exists(path):
		var err := DirAccess.remove_absolute(path)
		if err != OK:
			push_warning("progress: remove %s failed (err=%d)" % [path, err])
			last_status = "unwritable"
			unwritable_warned = true
			return "unwritable"
	last_status = "missing"
	return "ok"

func _handle_corrupt_if_needed() -> void:
	if _corrupt_handled or last_status != "corrupt":
		return
	if path.is_empty() or not FileAccess.file_exists(path):
		_corrupt_handled = true
		return
	var corrupt_path := path.get_base_dir().path_join("progress.corrupt.json")
	var err := DirAccess.rename_absolute(path, corrupt_path)
	if err != OK:
		push_warning("progress: rename corrupt %s -> %s failed (err=%d)" % [path, corrupt_path, err])
	_corrupt_handled = true

func _validate_v1(obj: Dictionary) -> Dictionary:
	if not obj.has("loop"):
		push_warning("progress: missing loop"); return {}
	var loop_v: Variant = obj["loop"]
	if typeof(loop_v) != TYPE_FLOAT and typeof(loop_v) != TYPE_INT:
		push_warning("progress: loop is not a number"); return {}
	if typeof(loop_v) == TYPE_FLOAT and loop_v != floor(loop_v):
		push_warning("progress: loop is not an integer"); return {}
	var loop := int(loop_v)
	if loop < LOOP_MIN or loop > LOOP_MAX:
		push_warning("progress: loop %d out of range" % loop); return {}
	if not obj.has("knowledge") or typeof(obj["knowledge"]) != TYPE_DICTIONARY:
		push_warning("progress: missing or wrong-type knowledge"); return {}
	var known: Dictionary = obj["knowledge"]
	for id in known.keys():
		if typeof(id) != TYPE_STRING or not (id in CLUE_IDS):
			push_warning("progress: unknown clue in knowledge: %s" % id); return {}
	var val_known := {}
	for id in CLUE_IDS:
		if not known.has(id) or typeof(known[id]) != TYPE_BOOL:
			push_warning("progress: knowledge.%s missing or wrong type" % id); return {}
		val_known[id] = bool(known[id])
	if not obj.has("notes") or typeof(obj["notes"]) != TYPE_ARRAY:
		push_warning("progress: missing or wrong-type notes"); return {}
	var val_notes: Array = []
	for n in obj["notes"]:
		if typeof(n) != TYPE_STRING or not (n in NOTE_IDS):
			push_warning("progress: unknown clue in notes: %s" % str(n)); return {}
		if n in val_notes:
			push_warning("progress: duplicate clue id in notes: %s" % n); return {}
		val_notes.append(n)
	if not obj.has("completed") or typeof(obj["completed"]) != TYPE_BOOL:
		push_warning("progress: missing or wrong-type completed"); return {}
	return {"loop": loop, "knowledge": val_known, "notes": val_notes, "completed": bool(obj["completed"])}

func _knowledge_dict(src: Variant) -> Dictionary:
	var out := {}
	for id in CLUE_IDS:
		out[id] = typeof(src) == TYPE_DICTIONARY and bool(src.get(id, false))
	return out

func _notes_array(src: Variant) -> Array:
	var out: Array = []
	if typeof(src) != TYPE_ARRAY:
		return out
	for n in src:
		if typeof(n) == TYPE_STRING and n in NOTE_IDS and not (n in out):
			out.append(n)
	return out
