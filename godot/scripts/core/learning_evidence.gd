extends RefCounted

const REVIEW_AFTER_SECONDS := 3 * 24 * 60 * 60


static func suggest(ids: Array, progress: Dictionary, review_enabled: bool, now: int) -> Dictionary:
	if review_enabled:
		for id in ids:
			var record: Dictionary = progress.get(id, {})
			var last = record.get("last_success_epoch", 0)
			if (last is int or last is float) and last > 0 and now - last >= REVIEW_AFTER_SECONDS:
				return {"id": id, "reason": "Ripasso facoltativo: l’ultima riuscita risale ad almeno tre giorni fa."}
	for id in ids:
		var record: Dictionary = progress.get(id, {})
		if bool(record.get("completed", false)):
			continue
		if int(record.get("attempts", 0)) > 0 and int(record.get("hints", 0)) > 0:
			return {"id": id, "reason": "Da riprendere: qui hai già consultato un aiuto."}
		return {"id": id, "reason": "Prima missione da completare nell’ordine del mondo."}
	return {}


static func describe(record: Dictionary) -> String:
	if not record.has("last_success_at"):
		return "Storico parziale" if record.get("attempts", 0) > 0 else "Nessun tentativo"
	if int(record.get("last_success_hints", 0)) == 0:
		return "Ultima riuscita senza aiuti aperti"
	return "Ultima riuscita con aiuti aperti"
