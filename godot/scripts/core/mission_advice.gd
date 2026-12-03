extends RefCounted


static func for_result(result: Dictionary) -> String:
	var diagnostic: Dictionary = result.get("diagnostic", {})
	var code := str(diagnostic.get("code", ""))
	match code:
		"point_out_of_bounds", "blocked_path":
			return "Esegui a passi e fermati all'ultima cella valida. Controlla la direzione di Nilo e la cella successiva."
		"invalid_integer", "invalid_count", "invalid_type":
			return "Controlla il valore passato al comando indicato. È del tipo richiesto?"
		"index_out_of_bounds":
			return "Conta gli elementi della lista. Il primo elemento ha indice 0."
		"division_by_zero":
			return "Segui i valori del denominatore e cerca quando diventa zero."
		"invalid_arity":
			return "Confronta quanti valori richiede la definizione con quanti ne passi nella chiamata."
		"unknown_variable":
			return "Controlla il nome della variabile e cerca dove le assegni un valore prima di leggerla."
		"empty_inventory":
			return "Rileggi gli eventi prima del deposito. Quando entra un oggetto nello zaino?"
	if code.begins_with("limit_"):
		return "Prova un caso più piccolo. Per un ciclo, controlla cosa cambia dopo ogni giro."
	if diagnostic.get("phase", "") == "parse":
		return "Rileggi il comando indicato e quello precedente. Controlla le parentesi e dove termina ogni istruzione."
	var check := str(result.get("failed_check", ""))
	if check.begins_with("var_"):
		return "Osserva quando cambia la variabile richiesta. Il valore cambia nel momento previsto?"
	if check == "reach" or check == "visit_order":
		return "Confronta le celle visitate con l'obiettivo. Qual è la prima cella in cui il percorso cambia?"
	return "Usa Passo e confronta l'ultimo evento con l'obiettivo. Poi prova a cambiare un solo comando."
