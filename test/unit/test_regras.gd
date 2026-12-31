extends GutTest
# Testes das regras do jogo (Config/GameManager.gd).
# Cria uma instância nova do GameManager em cada teste, separada do autoload.

const V = CardData.Value
const S = CardData.Suit
const GameManagerScript = preload("res://Config/GameManager.gd")

var gm


func before_each():
	gm = GameManagerScript.new()
	add_child_autofree(gm)
	gm.vira_card = CardData.new(V.QUATRO, S.OUROS)
	gm.current_turn_player = 0


func test_recusa_carta_que_nao_esta_na_mao():
	var minha = CardData.new(V.TRES, S.PAUS)
	gm.all_hands = [[minha], [CardData.new(V.DOIS, S.PAUS)]]
	var falsa = CardData.new(V.TRES, S.PAUS)  # mesmo valor e naipe, mas não é a carta da mão
	assert_false(gm.play_card(0, falsa))


func test_recusa_jogada_fora_da_vez():
	var carta_p1 = CardData.new(V.DOIS, S.PAUS)
	gm.all_hands = [[CardData.new(V.TRES, S.PAUS)], [carta_p1]]
	assert_false(gm.play_card(1, carta_p1))


func test_recusa_jogada_enquanto_espera_resposta_do_truco():
	var minha = CardData.new(V.TRES, S.PAUS)
	gm.all_hands = [[minha], [CardData.new(V.DOIS, S.PAUS)]]
	gm.request_truco(1)
	assert_false(gm.play_card(0, minha))


func test_jogada_valida_passa_a_vez():
	var minha = CardData.new(V.TRES, S.PAUS)
	gm.all_hands = [[minha], [CardData.new(V.DOIS, S.PAUS)]]
	assert_true(gm.play_card(0, minha))
	assert_eq(gm.current_turn_player, 1)
	assert_eq(gm.all_hands[0].size(), 0)


func test_sequencia_do_truco_1_3_6_9_12():
	var esperado = [3, 6, 9, 12]
	var quem_pede = 0
	for valor in esperado:
		gm.request_truco(quem_pede)
		gm.respond_truco(1 - quem_pede, true)
		assert_eq(gm.current_bet, valor)
		quem_pede = 1 - quem_pede


func test_mesmo_jogador_nao_pode_aumentar_duas_vezes_seguidas():
	gm.request_truco(0)
	gm.respond_truco(1, true)
	gm.request_truco(0)
	assert_false(gm.waiting_for_truco_response)


func test_correr_do_truco_da_os_pontos_atuais_para_quem_pediu():
	gm.request_truco(0)
	gm.respond_truco(1, false)
	assert_eq(gm.score_team_a, 1)
	assert_eq(gm.score_team_b, 0)


func test_pedir_truco_valendo_12_nao_trava_o_jogo():
	gm.current_bet = 12
	gm.request_truco(0)
	assert_false(gm.waiting_for_truco_response, "com a rodada valendo 12 não existe aumento; o jogo não pode ficar esperando resposta")
