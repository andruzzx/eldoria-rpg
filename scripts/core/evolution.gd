class_name Evolution
extends RefCounted
## Evoluções de classe da Etapa 4: ao atingir o nível 10, cada classe
## inicial pode evoluir para uma classe avançada (Espadachim → Cavaleiro
## ou Templário, Mago → Mago Arcano, Arqueiro → Caçador, Gatuno →
## Assassino). Os dados vivem em data/classes.json ("evolucoes"); a
## aplicação dos bônus vive em PlayerStats.evolve_to(). Este script só
## lê dados e valida — não muda nenhum estado do personagem.


## Dados de uma evolução ({} quando o id não existe).
static func evolution_data(evolution_id: String, classes_data: Dictionary) -> Dictionary:
	var evolucoes: Dictionary = classes_data.get("evolucoes", {})
	if not evolucoes.has(evolution_id):
		return {}
	return evolucoes[evolution_id]


## Evoluções disponíveis para uma classe base (ex.: ["cavaleiro",
## "templario"] para o Espadachim).
static func available_evolutions(class_id: String, classes_data: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var evolucoes: Dictionary = classes_data.get("evolucoes", {})
	for evolution_id in evolucoes:
		var evo: Dictionary = evolucoes[evolution_id]
		if str(evo.get("base", "")) == class_id:
			result.append(evolution_id)
	return result


## Pode evoluir? Exige: evolução existente, classe base certa, nível
## mínimo e nenhuma evolução anterior.
static func can_evolve(level: int, class_id: String, current_evolution: String, evolution_id: String, classes_data: Dictionary) -> bool:
	if current_evolution != "":
		return false
	var evo := evolution_data(evolution_id, classes_data)
	if evo.is_empty():
		return false
	if str(evo.get("base", "")) != class_id:
		return false
	return level >= int(evo.get("nivel_min", 10))


## Habilidade assinatura da evolução ("" quando não há).
static func signature_skill(evolution_id: String, classes_data: Dictionary) -> String:
	var evo := evolution_data(evolution_id, classes_data)
	return str(evo.get("habilidade_assinatura", ""))
