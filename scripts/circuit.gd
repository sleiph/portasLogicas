class_name Circuit
## Calcula valores e fórmulas. Não sabe nada de mouse nem de desenho.
##
## Um pino de entrada recebe sinal quando um conector o liga a um pino de saída.


static func evaluate(sources: Array, gates: Array, wires: Array) -> void:
	var links := _find_links(sources, gates, wires)

	# Repete até estabilizar. Partir dos valores anteriores preserva a memória
	# de circuitos realimentados (um latch, por exemplo); o limite segura os
	# que oscilam para sempre.
	for _pass in gates.size() * 2 + 2:
		var changed := false
		for gate: Gate in gates:
			var inputs: Array[bool] = []
			var connected := false
			for offset in gate.input_offsets():
				var driver = links.get(Grid.cell(gate.position + offset))
				connected = connected or driver != null
				inputs.append(driver != null and driver.value)
			# Uma porta sem nada ligado fica apagada, mesmo sendo negada.
			var value := connected and gate.compute(inputs)
			if value != gate.value:
				gate.value = value
				changed = true
		if not changed:
			break

	var memo := {}
	for gate: Gate in gates:
		gate.formula = _formula(gate, links, memo, {})
		gate.queue_redraw()


## Devolve { célula do pino de entrada: fonte ou porta que o alimenta }.
static func _find_links(sources: Array, gates: Array, wires: Array) -> Dictionary:
	var outputs := {}
	for source: Source in sources:
		for offset in source.output_offsets():
			outputs[Grid.cell(source.position + offset)] = source
	var inputs := {}
	for gate: Gate in gates:
		outputs[Grid.cell(gate.position + gate.output_offset())] = gate
		for offset in gate.input_offsets():
			inputs[Grid.cell(gate.position + offset)] = true

	var links := {}
	for wire: Wire in wires:
		var a := Grid.cell(wire.start)
		var b := Grid.cell(wire.end)
		if outputs.has(a) and inputs.has(b):
			links[b] = outputs[a]
		elif outputs.has(b) and inputs.has(a):
			links[a] = outputs[b]
	return links


## Fórmula booleana da saída, ou "" se faltar alguma entrada ou houver um laço.
static func _formula(node: Node2D, links: Dictionary, memo: Dictionary, visiting: Dictionary) -> String:
	if node is Source:
		return node.letter
	if memo.has(node):
		return memo[node]
	if visiting.has(node):
		return ""

	visiting[node] = true
	var parts: Array[String] = []
	for offset in node.input_offsets():
		var driver = links.get(Grid.cell(node.position + offset))
		var part := "" if driver == null else _formula(driver, links, memo, visiting)
		if part.is_empty():
			break
		parts.append(part)
	visiting.erase(node)

	var result := ""
	if parts.size() == node.input_offsets().size():
		result = node.compose_formula(parts)
		memo[node] = result
	return result
