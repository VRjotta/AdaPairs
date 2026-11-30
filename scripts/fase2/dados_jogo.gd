extends Node
## AUTOLOAD "DadosJogo": continua existindo quando a cena muda.
## A fase 1 grava aqui; a fase 2 lê.

var num_jogadores: int = 1
var pontos_fase1: Array[int] = []
## Uma entrada por mulher: { "id": String, "textura": Texture2D }
var cartas: Array[Dictionary] = []


## Chame ao COMEÇAR uma partida na fase 1.
func iniciar_partida(quantidade: int) -> void:
	limpar()
	num_jogadores = clampi(quantidade, 1, 4)


## Registra uma carta. Repetidas são ignoradas, então pode mandar o par inteiro.
## Se "id" ficar vazio, usa o nome do arquivo (marie_curie.png -> "marie_curie").
func registrar_carta(textura: Texture2D, id: String = "") -> void:
	if textura == null:
		push_warning("DadosJogo: carta sem textura.")
		return
	if id.is_empty():
		id = textura.resource_path.get_file().get_basename()
	if id.is_empty():
		push_error("DadosJogo: textura sem arquivo próprio. Informe o id manualmente.")
		return
	for carta in cartas:
		if carta["id"] == id:
			return
	cartas.append({"id": id, "textura": textura})


func registrar_cartas(texturas: Array) -> void:
	for textura in texturas:
		registrar_carta(textura)


## Chame no FIM da fase 1. A posição 0 é o Jogador 1.
func salvar_pontos_fase1(pontos: Array) -> void:
	pontos_fase1.assign(pontos)
	num_jogadores = clampi(pontos_fase1.size(), 1, 4)


func limpar() -> void:
	num_jogadores = 1
	pontos_fase1.clear()
	cartas.clear()
