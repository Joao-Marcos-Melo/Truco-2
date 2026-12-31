extends GutTest
# Testes da validação dos dados que chegam pela rede
# (Common/CardSerializer.gd e Common/MatchStateSerializer.gd).

const V = CardData.Value
const S = CardData.Suit


func test_carta_ida_e_volta():
	var original = CardData.new(V.AS, S.ESPADAS)
	var payload = CardSerializer.serialize(original)
	var copia = CardSerializer.deserialize(payload)
	assert_eq(copia.value, original.value)
	assert_eq(copia.suit, original.suit)


func test_rejeita_carta_sem_naipe():
	assert_false(CardSerializer.is_valid_payload({"value": 3}))


func test_rejeita_valor_fora_do_baralho():
	assert_false(CardSerializer.is_valid_payload({"value": 10, "suit": 0}))
	assert_false(CardSerializer.is_valid_payload({"value": -1, "suit": 0}))


func test_rejeita_naipe_inexistente():
	assert_false(CardSerializer.is_valid_payload({"value": 0, "suit": 4}))


func test_rejeita_tipo_errado():
	assert_false(CardSerializer.is_valid_payload({"value": 1.5, "suit": 0}))
	assert_false(CardSerializer.is_valid_payload({"value": "3", "suit": 0}))


func test_deserialize_devolve_null_para_payload_invalido():
	assert_null(CardSerializer.deserialize({"value": 99, "suit": 99}))


func estado_publico_valido() -> Dictionary:
	var historico: Array[int] = [0]
	return MatchStateSerializer.build_public_state(
		CardData.new(V.QUATRO, S.COPAS), 0, 3, 1, 1, 1, false, [], historico, {"0": 3, "1": 3}
	)


func test_estado_publico_montado_pelo_host_e_valido():
	assert_true(MatchStateSerializer.is_valid_public_state(estado_publico_valido()))


func test_rejeita_versao_antiga_do_protocolo():
	var estado = estado_publico_valido()
	estado["version"] = MatchStateSerializer.PROTOCOL_VERSION - 1
	assert_false(MatchStateSerializer.is_valid_public_state(estado))


func test_rejeita_estado_com_vira_invalida():
	var estado = estado_publico_valido()
	estado["vira"] = {"value": 42, "suit": 0}
	assert_false(MatchStateSerializer.is_valid_public_state(estado))


func test_rejeita_mao_privada_com_carta_invalida():
	var mao = MatchStateSerializer.build_private_hand(0, [CardData.new(V.REI, S.PAUS)])
	assert_true(MatchStateSerializer.is_valid_private_hand(mao))
	mao["hand"].append({"value": 0, "suit": 9})
	assert_false(MatchStateSerializer.is_valid_private_hand(mao))


func test_rejeita_resultado_de_queda_inconsistente():
	var historico: Array[int] = [1]
	var resultado = MatchStateSerializer.build_fall_result(
		0, CardData.new(V.TRES, S.OUROS), CardData.new(V.DOIS, S.OUROS), historico, 0
	)
	# o último item do histórico (1) não bate com o vencedor informado (0)
	assert_false(MatchStateSerializer.is_valid_fall_result(resultado))
