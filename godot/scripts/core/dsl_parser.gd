class_name DSLParser
extends RefCounted

## Parser for the educational Italian DSL used by ElephantCoding.
## It produces a typed AST. eval/exec and arbitrary code are never used.

const KEYWORDS = {
	"AVANTI": true, "DESTRA": true, "SINISTRA": true, "GIRA": true,
	"TOCCA": true, "RACCOGLI": true, "PRENDI": true, "ATTIVA": true,
	"APRI": true, "ACCENDI": true, "FOTO": true, "SCANSIONA": true,
	"SALUTA": true, "SUONA": true, "PAUSA": true, "VERSA": true,
	"ASPETTA": true, "SU": true, "ATTRAVERSA": true, "RICARICA": true,
	"SEGNALA": true, "DEPOSITA": true, "LASCIA": true, "TRACCIA": true,
	"CHIUDI": true, "VAI": true, "MUOVI": true, "X": true, "Y": true,
	"RIPETI": true, "VOLTE": true, "SE": true, "ALLORA": true,
	"ALTRIMENTI": true, "FINCHÉ": true, "FINCHE": true, "IMPOSTA": true,
	"PER": true, "OGNI": true, "IN": true, "DA": true, "A": true,
	"PROCEDURA": true, "FUNZIONE": true, "RITORNA": true, "E": true,
	"O": true, "NON": true, "VERO": true, "FALSO": true, "NULLO": true,
	"LUNGHEZZA": true, "ASS": true, "ABS": true, "MIN": true, "MAX": true,
	"AGGIUNGI": true, "ESTRAI": true, "CONTIENE": true, "VUOTA": true,
	"ARROTONDA": true, "SCAMBIA": true,
}

const ACTIONS = {
	"TOCCA": true, "RACCOGLI": true, "PRENDI": true, "ATTIVA": true,
	"APRI": true, "ACCENDI": true, "FOTO": true, "SCANSIONA": true,
	"SALUTA": true, "SUONA": true, "PAUSA": true, "ATTRAVERSA": true,
	"RICARICA": true, "SEGNALA": true, "DEPOSITA": true, "LASCIA": true,
	"CHIUDI": true,
}

## Fixed, per-program limits (characters are Unicode code points; EOF is not a token).
const MAX_SOURCE_CHARS := 32768
const MAX_TOKENS := 4096
const MAX_TOKEN_CHARS := 1024
const MAX_NODES := 2048
const MAX_NESTING := 24
const MAX_EXPRESSION_DEPTH := 32
const MAX_ITEMS := 256
const MAX_NUMBER := 1_000_000_000_000

var _tokens: Array = []
var _i := 0
var _definitions: Array = []
var _definition_names: Dictionary = {}
var _statement_depth := 0
var _expression_nesting := 0
var _nodes := 0


func parse(source: String) -> Dictionary:
	_definitions = []
	_definition_names = {}
	_parse_error = {}
	_statement_depth = 0
	_expression_nesting = 0
	_nodes = 0
	_definition_depth = 0
	_tokens = []
	if source.length() > MAX_SOURCE_CHARS:
		_set_error("Il programma può contenere al massimo %d caratteri." % MAX_SOURCE_CHARS, {"line": 1, "col": 1}, "limit_source")
		return _error_result()
	var lex = _tokenize(source)
	if not lex.ok:
		return _error_result()
	_tokens = lex.tokens
	_i = 0
	var body: Array = []
	while not _at_end():
		_skip_separators()
		if _at_end():
			break
		var stmt = _statement()
		if stmt == null or not _parse_error.is_empty():
			return _error_result()
		if stmt is Dictionary and stmt.get("_definition", false):
			continue
		body.append(stmt)
	return {
		"ok": true,
		"program": body,
		"definitions": _definitions,
		"error": {},
		"diagnostic": {},
		"tokens": _tokens.size(),
	}


# ---------------------------------------------------------------------------
# Lexer
# ---------------------------------------------------------------------------
func _tokenize(src: String) -> Dictionary:
	var tokens: Array = []
	var i = 0
	var line = 1
	var col = 1
	var n = src.length()
	while i < n:
		var c = src[i]
		if c == "\r" or c == " " or c == "\t":
			i += 1
			col += 1
			continue
		if c == "#" or (c == "/" and i + 1 < n and src[i + 1] == "/"):
			while i < n and src[i] != "\n":
				i += 1
				col += 1
			continue
		if tokens.size() >= MAX_TOKENS:
			return _lex_error("Il programma può contenere al massimo %d token." % MAX_TOKENS, line, col, "limit_tokens")
		if c == "\n":
			tokens.append({"type": "newline", "value": "\n", "line": line, "col": col})
			i += 1
			line += 1
			col = 1
			continue
		if c.is_valid_int() or (c == "." and i + 1 < n and src[i + 1].is_valid_int()):
			var start_col = col
			var start = i
			var seen_dot = false
			while i < n:
				var d = src[i]
				if d.is_valid_int():
					i += 1
					col += 1
				elif d == "." and not seen_dot:
					seen_dot = true
					i += 1
					col += 1
				else:
					break
			if i - start > MAX_TOKEN_CHARS:
				return _lex_error("Un token può contenere al massimo %d caratteri." % MAX_TOKEN_CHARS, line, start_col, "limit_token_length")
			var text := src.substr(start, i - start)
			var number := float(text)
			if not is_finite(number) or number > MAX_NUMBER:
				return _lex_error("Il numero supera il limite di %d." % MAX_NUMBER, line, start_col, "limit_number")
			var value: Variant = number if seen_dot else int(number)
			tokens.append({"type": "number", "value": value, "line": line, "col": start_col})
			continue
		if c == '"' or c == "'":
			var quote = c
			var start_col = col
			i += 1
			col += 1
			var out = ""
			var closed = false
			while i < n:
				var d = src[i]
				if d == "\\" and i + 1 < n and src[i + 1] != "\n":
					out += src[i + 1]
					i += 2
					col += 2
					continue
				if d == quote:
					i += 1
					col += 1
					closed = true
					break
				if d == "\n":
					return _lex_error("Stringa non chiusa.", line, start_col, "unclosed_string")
				if col - start_col > MAX_TOKEN_CHARS:
					return _lex_error("Una stringa può contenere al massimo %d caratteri di sorgente." % MAX_TOKEN_CHARS, line, start_col, "limit_token_length")
				out += d
				i += 1
				col += 1
			if not closed:
				return _lex_error("Stringa non chiusa.", line, start_col, "unclosed_string")
			if col - start_col - 2 > MAX_TOKEN_CHARS:
				return _lex_error("Una stringa può contenere al massimo %d caratteri di sorgente." % MAX_TOKEN_CHARS, line, start_col, "limit_token_length")
			tokens.append({"type": "string", "value": out, "line": line, "col": start_col})
			continue
		if _is_ident_start(c):
			var start_col = col
			var start = i
			while i < n and _is_ident_part(src[i]):
				i += 1
				col += 1
			if i - start > MAX_TOKEN_CHARS:
				return _lex_error("Un nome può contenere al massimo %d caratteri." % MAX_TOKEN_CHARS, line, start_col, "limit_token_length")
			var word := src.substr(start, i - start)
			var upper = word.to_upper()
			if upper == "FINCHÈ":
				upper = "FINCHÉ"
			tokens.append({"type": "ident", "value": word, "upper": upper, "line": line, "col": start_col})
			continue
		# operators
		var two = src.substr(i, 2)
		if two in ["<=", ">=", "==", "!="]:
			tokens.append({"type": "symbol", "value": two, "line": line, "col": col})
			i += 2
			col += 2
			continue
		if c in ["(", ")", "{", "}", "[", "]", ",", ";", "=", "<", ">", "+", "-", "*", "/", "%", ".", "!"]:
			tokens.append({"type": "symbol", "value": c, "line": line, "col": col})
			i += 1
			col += 1
			continue
		return _lex_error("Carattere non riconosciuto: «%s»." % c, line, col, "invalid_character")
	tokens.append({"type": "eof", "value": "", "line": line, "col": col})
	return {"ok": true, "tokens": tokens}


func _lex_error(message: String, line: int, column: int, code: String) -> Dictionary:
	_set_error(message, {"line": line, "col": column}, code)
	return {"ok": false}


func _is_ident_start(c: String) -> bool:
	return c == "_" or (c.to_upper() != c.to_lower() and c.length() == 1) or c == "à" or c == "è" or c == "é" or c == "ì" or c == "ò" or c == "ù"


func _is_ident_part(c: String) -> bool:
	return _is_ident_start(c) or c.is_valid_int()


# ---------------------------------------------------------------------------
# Parser helpers
# ---------------------------------------------------------------------------
func _at_end() -> bool:
	return _peek().type == "eof"


func _peek(offset = 0) -> Dictionary:
	var idx = _i + offset
	if idx >= _tokens.size():
		return _tokens[_tokens.size() - 1]
	return _tokens[idx]


func _advance() -> Dictionary:
	var t = _tokens[_i]
	if _i < _tokens.size() - 1:
		_i += 1
	return t


func _check(value: String) -> bool:
	var t = _peek()
	if t.type == "symbol" and t.value == value:
		return true
	if t.type == "ident" and t.upper == value:
		return true
	return false


func _match(value: String) -> bool:
	if _check(value):
		_advance()
		return true
	return false


func _expect(value: String, message = "") -> bool:
	if _match(value):
		return true
	_set_error(message if message != "" else "Atteso «%s»." % value, _peek())
	return false


func _skip_separators() -> void:
	while _peek().type == "newline" or (_peek().type == "symbol" and _peek().value == ";"):
		_advance()


func _error_result() -> Dictionary:
	return {"ok": false, "program": [], "definitions": [], "error": _parse_error, "diagnostic": _parse_error}


var _parse_error: Dictionary = {}


func _set_error(message: String, token: Dictionary, code := "syntax_error") -> void:
	if _parse_error.is_empty():
		_parse_error = make_diagnostic("parse", code, message, token)


static func make_diagnostic(phase: String, code: String, message: String, token: Dictionary) -> Dictionary:
	return {"phase": phase, "code": code, "message": message, "line": token.get("line", 1), "column": token.get("col", 1)}


func _take_node(token: Dictionary) -> bool:
	if _nodes >= MAX_NODES:
		_set_error("Il programma può contenere al massimo %d elementi sintattici." % MAX_NODES, token, "limit_nodes")
		return false
	_nodes += 1
	return true


func _block():
	if not _expect("{", "Apri una graffa «{» per iniziare il blocco."):
		return null
	var out: Array = []
	while not _at_end():
		_skip_separators()
		if _match("}"):
			return out
		if _at_end():
			break
		var stmt = _statement()
		if stmt == null:
			return null
		if stmt.get("_definition", false):
			continue
		out.append(stmt)
	_set_error("Blocco non chiuso: manca la graffa «}».", _peek())
	return null


func _statement():
	_skip_separators()
	if _statement_depth >= MAX_NESTING:
		_set_error("Riduci l'annidamento dei comandi: il limite è %d." % MAX_NESTING, _peek(), "limit_nesting")
		return null
	if not _take_node(_peek()):
		return null
	_statement_depth += 1
	var stmt = _statement_impl()
	_statement_depth -= 1
	return stmt


func _statement_impl():
	var t = _peek()
	if t.type != "ident":
		_set_error("Atteso un comando, trovato «%s»." % str(t.value), t)
		return null
	var kw: String = t.upper
	# definitions
	if kw == "PROCEDURA" or kw == "FUNZIONE":
		return _definition(kw)
	# assignment with IMPOSTA
	if kw == "IMPOSTA":
		return _assignment(true)
	# plain assignment: name = expr
	if _peek(1).type == "symbol" and _peek(1).value == "=":
		return _assignment(false)
	if kw == "SE":
		return _if_statement()
	if kw == "RIPETI":
		return _repeat_statement()
	if kw == "FINCHÉ" or kw == "FINCHE":
		return _while_statement()
	if kw == "PER":
		return _for_statement()
	if kw == "RITORNA":
		if _definition_depth == 0:
			_set_error("RITORNA si può usare solo dentro una procedura o funzione.", t, "return_outside_definition")
			return null
		_advance()
		var expr = _expression()
		if expr == null:
			return null
		return {"type": "return", "value": expr, "token": t}
	if kw == "VAI":
		return _go_statement()
	if kw == "MUOVI":
		return _move_statement()
	if kw == "TRACCIA":
		_advance()
		var args = _pair_or_expr()
		if args == null:
			return null
		return _repeatable({"type": "trace", "args": args, "token": t})
	if kw == "GIRA":
		_advance()
		if _match("DESTRA"):
			return _repeatable({"type": "turn", "dir": 1, "token": t})
		if _match("SINISTRA"):
			return _repeatable({"type": "turn", "dir": -1, "token": t})
		_set_error("Dopo GIRA scrivi DESTRA oppure SINISTRA.", _peek())
		return null
	if kw == "DESTRA":
		_advance()
		return _repeatable({"type": "turn", "dir": 1, "token": t})
	if kw == "SINISTRA":
		_advance()
		return _repeatable({"type": "turn", "dir": -1, "token": t})
	if kw == "AVANTI":
		_advance()
		var steps = null
		if not _at_statement_end() and not _is_repeat_suffix():
			steps = _expression()
			if steps == null:
				return null
		return _repeatable({"type": "forward", "steps": steps, "token": t})
	if kw == "VERSA" or kw == "ASPETTA" or kw == "SU":
		_advance()
		var amount = null
		if not _at_statement_end() and not _is_repeat_suffix():
			amount = _expression()
			if amount == null:
				return null
		return _repeatable({"type": "amount_action", "action": kw, "amount": amount, "token": t})
	if ACTIONS.has(kw):
		_advance()
		var target = null
		var arguments = null
		if _check("("):
			arguments = _arguments()
			if arguments == null:
				return null
			if arguments.size() == 1:
				target = {"kind": "single", "a": arguments[0]}
			elif arguments.size() == 2:
				target = {"kind": "pair", "a": arguments[0], "b": arguments[1]}
			elif arguments.size() > 2:
				target = {"kind": "invalid_arity"}
		return _repeatable({"type": "action", "action": kw, "target": target, "args": arguments, "token": t})
	if _peek(1).type == "symbol" and _peek(1).value == "(":
		# procedure call
		_advance()
		var args = _arguments()
		if args == null:
			return null
		return _repeatable({"type": "call", "name": t.value.to_lower(), "args": args, "token": t})
	_set_error("Comando non riconosciuto: «%s»." % t.value, t)
	return null


func _repeatable(node: Dictionary):
	# suffix x2 / x3 (also X2)
	if _is_repeat_suffix():
		var tok = _advance()
		var count = _suffix_count(tok)
		if count == null:
			return null
		node["repeat"] = count
	return node


func _is_repeat_suffix() -> bool:
	var t = _peek()
	if t.type != "ident":
		return false
	var s: String = str(t.value).to_lower()
	if not s.begins_with("x"):
		return false
	return s.substr(1).is_valid_int()


func _suffix_count(token: Dictionary):
	var count := float(str(token.value).substr(1))
	if not is_finite(count) or count > MAX_NUMBER:
		_set_error("Il numero supera il limite di %d." % MAX_NUMBER, token, "limit_number")
		return null
	return int(count)


func _at_statement_end() -> bool:
	var t = _peek()
	return _check("ALTRIMENTI") or t.type == "newline" or t.type == "eof" or (t.type == "symbol" and t.value in [";", "}"])


var _definition_depth := 0


func _definition(kw: String):
	var tok = _advance()
	if _peek().type != "ident":
		_set_error("Manca il nome della %s." % ("procedura" if kw == "PROCEDURA" else "funzione"), _peek())
		return null
	var name: String = _peek().value.to_lower()
	if _definition_names.has(name):
		_set_error("Il nome «%s» è già stato definito." % name, _peek(), "duplicate_definition")
		return null
	_advance()
	_definition_names[name] = true
	var params: Array = []
	if _match("("):
		if not _match(")"):
			while true:
				if _peek().type != "ident":
					_set_error("Atteso un nome di parametro.", _peek())
					return null
				var param: String = _peek().value.to_lower()
				if params.has(param):
					_set_error("Il parametro «%s» è già stato dichiarato." % param, _peek(), "duplicate_parameter")
					return null
				if not _check_items(params.size(), _peek()):
					return null
				params.append(param)
				_advance()
				if _match(")"):
					break
				if not _expect(","):
					return null
	_definition_depth += 1
	var body = _block()
	_definition_depth -= 1
	if body == null:
		return null
	_definitions.append({"kind": kw.to_lower(), "name": name, "params": params, "body": body, "token": tok})
	return {"_definition": true}


func _assignment(imposta: bool):
	if imposta:
		_advance()
	var tok = _peek()
	if _peek().type != "ident":
		_set_error("Atteso il nome di una variabile.", _peek())
		return null
	var name: String = _peek().value.to_lower()
	_advance()
	if not _expect("=", "Dopo il nome della variabile scrivi «=»."):
		return null
	var expr = _expression()
	if expr == null:
		return null
	return {"type": "assign", "name": name, "value": expr, "imposta": imposta, "token": tok}


func _if_statement():
	var tok = _advance()
	var cond = _expression()
	if cond == null:
		return null
	if not _expect("ALLORA", "Dopo la condizione scrivi ALLORA."):
		return null
	var then_block = _branch_body()
	if then_block == null:
		return null
	var else_block: Array = []
	var before_else := _i
	_skip_separators()
	if _match("ALTRIMENTI"):
		var eb = _branch_body()
		if eb == null:
			return null
		else_block = eb
	else:
		_i = before_else
	return {"type": "if", "cond": cond, "then": then_block, "else": else_block, "token": tok}


func _branch_body():
	if _match("{"):
		_i -= 1
		return _block()
	# allow newline + brace
	if _peek().type == "newline":
		var save = _i
		_skip_separators()
		if _check("{"):
			return _block()
		_i = save
	# single statement on the same line
	var st = _statement()
	if st == null:
		return null
	return [] if st.get("_definition", false) else [st]


func _repeat_statement():
	var tok = _advance()
	var count = null
	if _check("X") or _is_repeat_suffix():
		var count_tok = _advance()
		var raw = str(count_tok.value).to_lower()
		if raw != "x":
			var value = _suffix_count(count_tok)
			if value == null:
				return null
			count = _expr_node({"type": "literal", "value": value}, count_tok)
		elif _peek().type == "number":
			var number_token := _advance()
			count = _expr_node({"type": "literal", "value": number_token.value}, number_token)
		else:
			_set_error("Dopo x scrivi quante volte ripetere (x2, x3...).", _peek())
			return null
		if count == null:
			return null
	else:
		count = _expression()
		if count == null:
			return null
		_match("VOLTE")
	if not _check("{"):
		_set_error("RIPETI richiede un blocco tra graffe: RIPETI x3 { ... }.", _peek())
		return null
	var body = _block()
	if body == null:
		return null
	return {"type": "repeat", "count": count, "body": body, "token": tok}


func _while_statement():
	var tok = _advance()
	var cond = _expression()
	if cond == null:
		return null
	if not _check("{"):
		_set_error("FINCHÉ richiede un blocco tra graffe: FINCHÉ condizione { ... }.", _peek())
		return null
	var body = _block()
	if body == null:
		return null
	return {"type": "while", "cond": cond, "body": body, "token": tok}


func _for_statement():
	var tok = _advance()
	if _match("OGNI"):
		if _peek().type != "ident":
			_set_error("Atteso il nome della variabile dopo PER OGNI.", _peek())
			return null
		var var_name: String = _peek().value.to_lower()
		_advance()
		if not _expect("IN", "Dopo la variabile scrivi IN e la lista."):
			return null
		var iterable = _expression()
		if iterable == null:
			return null
		if not _check("{"):
			_set_error("PER OGNI richiede un blocco tra graffe.", _peek())
			return null
		var body = _block()
		if body == null:
			return null
		return {"type": "for_each", "var": var_name, "iterable": iterable, "body": body, "token": tok}
	if _peek().type != "ident":
		_set_error("Dopo PER scrivi una variabile (oppure OGNI).", _peek())
		return null
	var name: String = _peek().value.to_lower()
	_advance()
	if not _expect("DA", "Dopo la variabile scrivi DA."):
		return null
	var start = _expression()
	if start == null:
		return null
	if not _expect("A", "Dopo il valore iniziale scrivi A."):
		return null
	var stop = _expression()
	if stop == null:
		return null
	if not _check("{"):
		_set_error("PER richiede un blocco tra graffe.", _peek())
		return null
	var body2 = _block()
	if body2 == null:
		return null
	return {"type": "for_range", "var": name, "start": start, "stop": stop, "body": body2, "token": tok}


func _go_statement():
	var tok = _advance()
	if not _expect("A", "Il comando è VAI A (x,y)."):
		return null
	var args = _pair_or_expr()
	if args == null:
		return null
	return _repeatable({"type": "go_to", "args": args, "token": tok})


func _move_statement():
	var tok = _advance()
	if _match("X"):
		var e = _expression()
		if e == null:
			return null
		return _repeatable({"type": "move_axis", "axis": "x", "value": e, "token": tok})
	if _match("Y"):
		var e2 = _expression()
		if e2 == null:
			return null
		return _repeatable({"type": "move_axis", "axis": "y", "value": e2, "token": tok})
	_set_error("Dopo MUOVI scrivi X oppure Y.", _peek())
	return null


func _pair_or_expr():
	# ( expr , expr ) or a single expression (e.g. a point in a list)
	if _match("("):
		var a = _expression()
		if a == null:
			return null
		if _match(","):
			var b = _expression()
			if b == null:
				return null
			if not _expect(")"):
				return null
			return {"kind": "pair", "a": a, "b": b}
		if not _expect(")"):
			return null
		return {"kind": "single", "a": a}
	var e = _expression()
	if e == null:
		return null
	return {"kind": "single", "a": e}


# ---------------------------------------------------------------------------
# Expressions
# ---------------------------------------------------------------------------
func _expression():
	if _expression_nesting >= MAX_NESTING:
		_set_error("Riduci l'annidamento dell'espressione: il limite è %d." % MAX_NESTING, _peek(), "limit_nesting")
		return null
	_expression_nesting += 1
	var node = _or_expr()
	_expression_nesting -= 1
	return node


func _expr_node(node: Dictionary, token: Dictionary, children: Array = []):
	var depth := 1
	for child in children:
		depth = maxi(depth, child.depth + 1)
	if depth > MAX_EXPRESSION_DEPTH:
		_set_error("Semplifica l'espressione: il limite di profondità è %d." % MAX_EXPRESSION_DEPTH, token, "limit_expression_depth")
		return null
	if not _take_node(token):
		return null
	node["token"] = token
	node["depth"] = depth
	return node


func _check_items(count: int, token: Dictionary) -> bool:
	if count >= MAX_ITEMS:
		_set_error("Una lista o chiamata può contenere al massimo %d elementi." % MAX_ITEMS, token, "limit_items")
		return false
	return true


func _or_expr():
	return _binary_level(_and_expr, ["O"])


func _and_expr():
	return _binary_level(_comparison, ["E"])


func _comparison():
	return _binary_level(_additive, ["==", "!=", "<", "<=", ">", ">="])


func _additive():
	return _binary_level(_multiplicative, ["+", "-"])


func _multiplicative():
	return _binary_level(_unary, ["*", "/", "%"])


func _binary_level(operand: Callable, operators: Array):
	var left = operand.call()
	if left == null:
		return null
	while true:
		var tok := _peek()
		if tok.type not in ["symbol", "ident"]:
			break
		var op: String = tok.get("upper", tok.value)
		if op not in operators:
			break
		_advance()
		var right = operand.call()
		if right == null:
			return null
		if op == "O":
			op = "or"
		elif op == "E":
			op = "and"
		left = _expr_node({"type": "binary", "op": op, "left": left, "right": right}, tok, [left, right])
		if left == null:
			return null
	return left


func _unary():
	var prefixes: Array = []
	while _check("-") or _check("+") or _check("NON") or _check("!"):
		if prefixes.size() >= MAX_EXPRESSION_DEPTH - 1:
			_set_error("Troppi operatori unari: il limite di profondità è %d." % MAX_EXPRESSION_DEPTH, _peek(), "limit_expression_depth")
			return null
		prefixes.append(_advance())
	var node = _postfix()
	while node != null and not prefixes.is_empty():
		var tok: Dictionary = prefixes.pop_back()
		var op: String = tok.value if tok.value in ["-", "+"] else "not"
		node = _expr_node({"type": "unary", "op": op, "value": node}, tok, [node])
	return node


func _postfix():
	var node = _primary()
	if node == null:
		return null
	while true:
		var tok := _peek()
		if _match("["):
			var idx = _expression()
			if idx == null:
				return null
			if not _expect("]"):
				return null
			node = _expr_node({"type": "index", "target": node, "index": idx}, tok, [node, idx])
			if node == null:
				return null
			continue
		if _match("."):
			if _peek().type != "ident":
				_set_error("Dopo il punto scrivi x oppure y.", _peek())
				return null
			var prop: String = _peek().value.to_lower()
			_advance()
			node = _expr_node({"type": "property", "target": node, "name": prop}, tok, [node])
			if node == null:
				return null
			continue
		break
	return node


func _primary():
	var t = _peek()
	if t.type == "number":
		_advance()
		return _expr_node({"type": "literal", "value": t.value}, t)
	if t.type == "string":
		_advance()
		return _expr_node({"type": "literal", "value": t.value}, t)
	if t.type == "ident":
		var up: String = t.upper
		if up == "VERO":
			_advance()
			return _expr_node({"type": "literal", "value": true}, t)
		if up == "FALSO":
			_advance()
			return _expr_node({"type": "literal", "value": false}, t)
		if up == "NULLO":
			_advance()
			return _expr_node({"type": "literal", "value": null}, t)
		if _peek(1).type == "symbol" and _peek(1).value == "(":
			_advance()
			var args = _arguments()
			if args == null:
				return null
			return _expr_node({"type": "call_expr", "name": t.value.to_lower(), "args": args}, t, args)
		_advance()
		return _expr_node({"type": "variable", "name": t.value.to_lower()}, t)
	if _match("("):
		var e = _expression()
		if e == null:
			return null
		if not _expect(")"):
			return null
		return e
	if _match("["):
		var items: Array = []
		if _match("]"):
			return _expr_node({"type": "list", "items": items}, t)
		while true:
			if not _check_items(items.size(), _peek()):
				return null
			var e2 = _expression()
			if e2 == null:
				return null
			items.append(e2)
			if _match("]"):
				break
			if not _expect(",", "Separa gli elementi della lista con una virgola."):
				return null
		return _expr_node({"type": "list", "items": items}, t, items)
	_set_error("Attesa un'espressione, trovato «%s»." % str(t.value), t)
	return null


func _arguments():
	var args: Array = []
	if not _expect("("):
		return null
	if _match(")"):
		return args
	while true:
		if not _check_items(args.size(), _peek()):
			return null
		var e = _expression()
		if e == null:
			return null
		args.append(e)
		if _match(")"):
			break
		if not _expect(","):
			return null
	return args
