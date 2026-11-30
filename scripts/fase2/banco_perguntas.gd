class_name BancoPerguntas
extends RefCounted
## DICIONÁRIO DE PERGUNTAS
##
## A chave de cada entrada é o ID da carta = nome do arquivo da imagem, sem extensão.
##   res://cartas/marie_curie.png  ->  "marie_curie"
##
## nome         -> nome próprio (não é traduzido)
## pergunta     -> chave de tradução do CSV
## alternativas -> exatamente 4 chaves de tradução
## correta      -> posição da certa na lista: 0=1ª, 1=2ª, 2=3ª, 3=4ª
##                 (o jogo embaralha na tela sem perder qual é a certa)

const PERGUNTAS: Dictionary = {
	"AdaLovelace": {
		"nome": "Ada Lovelace",
		"pergunta": "QUIZ_ADA_LOVELACE_PERGUNTA",
		"alternativas": [
			"QUIZ_ADA_LOVELACE_ALT_1",
			"QUIZ_ADA_LOVELACE_ALT_2",
			"QUIZ_ADA_LOVELACE_ALT_3",
			"QUIZ_ADA_LOVELACE_ALT_4",
		],
		"correta": 1,
	},
	"GraceHopper": {
		"nome": "Grace Hopper",
		"pergunta": "QUIZ_GRACE_HOPPER_PERGUNTA",
		"alternativas": [
			"QUIZ_GRACE_HOPPER_ALT_1",
			"QUIZ_GRACE_HOPPER_ALT_2",
			"QUIZ_GRACE_HOPPER_ALT_3",
			"QUIZ_GRACE_HOPPER_ALT_4",
		],
		"correta": 0,
	},
	"MargeretHamilton": {
		"nome": "Margaret Hamilton",
		"pergunta": "QUIZ_MARGARET_HAMILTON_PERGUNTA",
		"alternativas": [
			"QUIZ_MARGARET_HAMILTON_ALT_1",
			"QUIZ_MARGARET_HAMILTON_ALT_2",
			"QUIZ_MARGARET_HAMILTON_ALT_3",
			"QUIZ_MARGARET_HAMILTON_ALT_4",
		],
		"correta": 2,
	},
	"RadiaPerlman": {
		"nome": "Radia Perlman",
		"pergunta": "QUIZ_RADIA_PERLMAN_PERGUNTA",
		"alternativas": [
			"QUIZ_RADIA_PERLMAN_ALT_1",
			"QUIZ_RADIA_PERLMAN_ALT_2",
			"QUIZ_RADIA_PERLMAN_ALT_3",
			"QUIZ_RADIA_PERLMAN_ALT_4",
		],
		"correta": 3,
	},
	"KarenSparckJones": {
		"nome": "Karen Spärck Jones",
		"pergunta": "QUIZ_KAREN_SPARCK_JONES_PERGUNTA",
		"alternativas": [
			"QUIZ_KAREN_SPARCK_JONES_ALT_1",
			"QUIZ_KAREN_SPARCK_JONES_ALT_2",
			"QUIZ_KAREN_SPARCK_JONES_ALT_3",
			"QUIZ_KAREN_SPARCK_JONES_ALT_4",
		],
		"correta": 0,
	},
	"SusanKare": {
		"nome": "Susan Kare",
		"pergunta": "QUIZ_SUSAN_KARE_PERGUNTA",
		"alternativas": [
			"QUIZ_SUSAN_KARE_ALT_1",
			"QUIZ_SUSAN_KARE_ALT_2",
			"QUIZ_SUSAN_KARE_ALT_3",
			"QUIZ_SUSAN_KARE_ALT_4",
		],
		"correta": 1,
	},
	"CarolShaw": {
		"nome": "Carol Shaw",
		"pergunta": "QUIZ_CAROL_SHAW_PERGUNTA",
		"alternativas": [
			"QUIZ_CAROL_SHAW_ALT_1",
			"QUIZ_CAROL_SHAW_ALT_2",
			"QUIZ_CAROL_SHAW_ALT_3",
			"QUIZ_CAROL_SHAW_ALT_4",
		],
		"correta": 2,
	},
	"EdithRanzini": {
		"nome": "Edith Ranzini",
		"pergunta": "QUIZ_EDITH_RANZINI_PERGUNTA",
		"alternativas": [
			"QUIZ_EDITH_RANZINI_ALT_1",
			"QUIZ_EDITH_RANZINI_ALT_2",
			"QUIZ_EDITH_RANZINI_ALT_3",
			"QUIZ_EDITH_RANZINI_ALT_4",
		],
		"correta": 3,
	},
	"FrancisAllen": {
		"nome": "Frances Allen",
		"pergunta": "QUIZ_FRANCES_ALLEN_PERGUNTA",
		"alternativas": [
			"QUIZ_FRANCES_ALLEN_ALT_1",
			"QUIZ_FRANCES_ALLEN_ALT_2",
			"QUIZ_FRANCES_ALLEN_ALT_3",
			"QUIZ_FRANCES_ALLEN_ALT_4",
		],
		"correta": 0,
	},
	"BarbaraLiskov": {
		"nome": "Barbara Liskov",
		"pergunta": "QUIZ_BARBARA_LISKOV_PERGUNTA",
		"alternativas": [
			"QUIZ_BARBARA_LISKOV_ALT_1",
			"QUIZ_BARBARA_LISKOV_ALT_2",
			"QUIZ_BARBARA_LISKOV_ALT_3",
			"QUIZ_BARBARA_LISKOV_ALT_4",
		],
		"correta": 1,
	},
	"AdeleGoldberg": {
		"nome": "Adele Goldberg",
		"pergunta": "QUIZ_ADELE_GOLDBERG_PERGUNTA",
		"alternativas": [
			"QUIZ_ADELE_GOLDBERG_ALT_1",
			"QUIZ_ADELE_GOLDBERG_ALT_2",
			"QUIZ_ADELE_GOLDBERG_ALT_3",
			"QUIZ_ADELE_GOLDBERG_ALT_4",
		],
		"correta": 2,
	},
	"MarryKeller": {
		"nome": "Mary Kenneth Keller",
		"pergunta": "QUIZ_MARY_KENNETH_KELLER_PERGUNTA",
		"alternativas": [
			"QUIZ_MARY_KENNETH_KELLER_ALT_1",
			"QUIZ_MARY_KENNETH_KELLER_ALT_2",
			"QUIZ_MARY_KENNETH_KELLER_ALT_3",
			"QUIZ_MARY_KENNETH_KELLER_ALT_4",
		],
		"correta": 3,
	},
	"JeanSammet": {
		"nome": "Jean E. Sammet",
		"pergunta": "QUIZ_JEAN_SAMMET_PERGUNTA",
		"alternativas": [
			"QUIZ_JEAN_SAMMET_ALT_1",
			"QUIZ_JEAN_SAMMET_ALT_2",
			"QUIZ_JEAN_SAMMET_ALT_3",
			"QUIZ_JEAN_SAMMET_ALT_4",
		],
		"correta": 0,
	},
	"SophieWilson": {
		"nome": "Sophie Wilson",
		"pergunta": "QUIZ_SOPHIE_WILSON_PERGUNTA",
		"alternativas": [
			"QUIZ_SOPHIE_WILSON_ALT_1",
			"QUIZ_SOPHIE_WILSON_ALT_2",
			"QUIZ_SOPHIE_WILSON_ALT_3",
			"QUIZ_SOPHIE_WILSON_ALT_4",
		],
		"correta": 1,
	},
	"FeiFeiLi": {
		"nome": "Fei-Fei Li",
		"pergunta": "QUIZ_FEI_FEI_LI_PERGUNTA",
		"alternativas": [
			"QUIZ_FEI_FEI_LI_ALT_1",
			"QUIZ_FEI_FEI_LI_ALT_2",
			"QUIZ_FEI_FEI_LI_ALT_3",
			"QUIZ_FEI_FEI_LI_ALT_4",
		],
		"correta": 2,
	},
	"TinmitGebru": {
		"nome": "Timnit Gebru",
		"pergunta": "QUIZ_TIMNIT_GEBRU_PERGUNTA",
		"alternativas": [
			"QUIZ_TIMNIT_GEBRU_ALT_1",
			"QUIZ_TIMNIT_GEBRU_ALT_2",
			"QUIZ_TIMNIT_GEBRU_ALT_3",
			"QUIZ_TIMNIT_GEBRU_ALT_4",
		],
		"correta": 3,
	},
	"LynnConway": {
		"nome": "Lynn Conway",
		"pergunta": "QUIZ_LYNN_CONWAY_PERGUNTA",
		"alternativas": [
			"QUIZ_LYNN_CONWAY_ALT_1",
			"QUIZ_LYNN_CONWAY_ALT_2",
			"QUIZ_LYNN_CONWAY_ALT_3",
			"QUIZ_LYNN_CONWAY_ALT_4",
		],
		"correta": 0,
	},
	"Shati": {
		"nome": "Shafi Goldwasser",
		"pergunta": "QUIZ_SHAFI_GOLDWASSER_PERGUNTA",
		"alternativas": [
			"QUIZ_SHAFI_GOLDWASSER_ALT_1",
			"QUIZ_SHAFI_GOLDWASSER_ALT_2",
			"QUIZ_SHAFI_GOLDWASSER_ALT_3",
			"QUIZ_SHAFI_GOLDWASSER_ALT_4",
		],
		"correta": 1,
	},
	"AnitaBorg": {
		"nome": "Anita Borg",
		"pergunta": "QUIZ_ANITA_BORG_PERGUNTA",
		"alternativas": [
			"QUIZ_ANITA_BORG_ALT_1",
			"QUIZ_ANITA_BORG_ALT_2",
			"QUIZ_ANITA_BORG_ALT_3",
			"QUIZ_ANITA_BORG_ALT_4",
		],
		"correta": 2,
	},
	"JoyBuolamwini": {
		"nome": "Joy Buolamwini",
		"pergunta": "QUIZ_JOY_BUOLAMWINI_PERGUNTA",
		"alternativas": [
			"QUIZ_JOY_BUOLAMWINI_ALT_1",
			"QUIZ_JOY_BUOLAMWINI_ALT_2",
			"QUIZ_JOY_BUOLAMWINI_ALT_3",
			"QUIZ_JOY_BUOLAMWINI_ALT_4",
		],
		"correta": 3,
	},
	"ElizabethFeinler": {
		"nome": "Elizabeth \"Jake\" Feinler",
		"pergunta": "QUIZ_ELIZABETH_FEINLER_PERGUNTA",
		"alternativas": [
			"QUIZ_ELIZABETH_FEINLER_ALT_1",
			"QUIZ_ELIZABETH_FEINLER_ALT_2",
			"QUIZ_ELIZABETH_FEINLER_ALT_3",
			"QUIZ_ELIZABETH_FEINLER_ALT_4",
		],
		"correta": 0,
	},
	"MarcelaALvesPereira": {
		"nome": "Marcela Alves Pereira",
		"pergunta": "QUIZ_MARCELA_ALVES_PEREIRA_PERGUNTA",
		"alternativas": [
			"QUIZ_MARCELA_ALVES_PEREIRA_ALT_1",
			"QUIZ_MARCELA_ALVES_PEREIRA_ALT_2",
			"QUIZ_MARCELA_ALVES_PEREIRA_ALT_3",
			"QUIZ_MARCELA_ALVES_PEREIRA_ALT_4",
		],
		"correta": 1,
	},
}


## Devolve os dados da mulher. Se ela ainda não foi cadastrada, cria um modelo
## provisório (as chaves aparecem na tela) para você poder testar o layout.
static func obter(id: String) -> Dictionary:
	if PERGUNTAS.has(id):
		return PERGUNTAS[id]
	push_warning("BancoPerguntas: falta cadastrar a mulher com id '%s'." % id)
	var base := "QUIZ_" + id.to_upper()
	return {
		"nome": id,
		"pergunta": base + "_PERGUNTA",
		"alternativas": [base + "_ALT_1", base + "_ALT_2", base + "_ALT_3", base + "_ALT_4"],
		"correta": 0,
	}
