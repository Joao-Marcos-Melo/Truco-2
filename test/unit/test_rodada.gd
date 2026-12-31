extends GutTest
# Testes de quem vence a rodada (Config/GameManager.gd -> decide_round_winner).
# Precisa da função decide_round_winner do passo 5.

const GameManagerScript = preload("res://Config/GameManager.gd")


func test_duas_quedas_vencidas_ganham_a_rodada():
	assert_eq(GameManagerScript.decide_round_winner([0, 0]), 0)
	assert_eq(GameManagerScript.decide_round_winner([1, 0, 1]), 1)


func test_empate_na_primeira_quem_vence_a_segunda_leva():
	assert_eq(GameManagerScript.decide_round_winner([-1, 1]), 1)


func test_empate_na_segunda_quem_venceu_a_primeira_leva():
	assert_eq(GameManagerScript.decide_round_winner([0, -1]), 0)


func test_empate_na_terceira_quem_venceu_a_primeira_leva():
	assert_eq(GameManagerScript.decide_round_winner([0, 1, -1]), 0)


func test_dois_empates_seguidos_terceira_queda_decide():
	assert_eq(GameManagerScript.decide_round_winner([-1, -1, 1]), 1)


func test_rodada_ainda_indefinida():
	assert_eq(GameManagerScript.decide_round_winner([0]), -1)
	assert_eq(GameManagerScript.decide_round_winner([-1]), -1)
	assert_eq(GameManagerScript.decide_round_winner([0, 1]), -1)
