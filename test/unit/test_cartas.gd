extends GutTest
# Testes da força das cartas e das manilhas (Common/CardData.gd)
# e do baralho (Common/DeckManager.gd).

const V = CardData.Value
const S = CardData.Suit


func carta(valor: CardData.Value, naipe: CardData.Suit) -> CardData:
	return CardData.new(valor, naipe)


func test_manilha_e_a_carta_seguinte_a_vira():
	# vira 4 -> manilha 5
	var cinco = carta(V.CINCO, S.OUROS)
	assert_gt(cinco.get_effective_weight(V.QUATRO), 100, "o 5 deveria ser manilha com vira 4")


func test_vira_tres_faz_do_quatro_a_manilha():
	# a ordem dá a volta: depois do 3 vem o 4
	var quatro = carta(V.QUATRO, S.OUROS)
	assert_gt(quatro.get_effective_weight(V.TRES), 100, "o 4 deveria ser manilha com vira 3")


func test_manilha_mais_fraca_vence_o_tres():
	var vira = V.QUATRO
	var manilha_ouros = carta(V.CINCO, S.OUROS)
	var tres_paus = carta(V.TRES, S.PAUS)
	assert_gt(manilha_ouros.get_effective_weight(vira), tres_paus.get_effective_weight(vira))


func test_ordem_dos_naipes_da_manilha():
	# paus (zap) > copas > espadas > ouros
	var vira = V.QUATRO
	var paus = carta(V.CINCO, S.PAUS).get_effective_weight(vira)
	var copas = carta(V.CINCO, S.COPAS).get_effective_weight(vira)
	var espadas = carta(V.CINCO, S.ESPADAS).get_effective_weight(vira)
	var ouros = carta(V.CINCO, S.OUROS).get_effective_weight(vira)
	assert_gt(paus, copas)
	assert_gt(copas, espadas)
	assert_gt(espadas, ouros)


func test_fora_da_manilha_o_naipe_nao_desempata():
	var vira = V.QUATRO
	var tres_paus = carta(V.TRES, S.PAUS).get_effective_weight(vira)
	var tres_ouros = carta(V.TRES, S.OUROS).get_effective_weight(vira)
	assert_eq(tres_paus, tres_ouros, "dois 3 comuns devem empatar")


func test_ordem_das_cartas_comuns():
	# 4 < 5 < 6 < 7 < Q < J < K < A < 2 < 3 (vira 3, então o 4 vira manilha e fica fora)
	var vira = V.TRES
	var ordem = [V.CINCO, V.SEIS, V.SETE, V.DAMA, V.VALETE, V.REI, V.AS, V.DOIS, V.TRES]
	for i in range(ordem.size() - 1):
		var menor = carta(ordem[i], S.OUROS).get_effective_weight(vira)
		var maior = carta(ordem[i + 1], S.OUROS).get_effective_weight(vira)
		assert_lt(menor, maior)


func test_baralho_tem_40_cartas_sem_repeticao():
	var deck = DeckManager.new()
	autofree(deck)
	deck.create_deck()
	assert_eq(deck.cards.size(), 40)
	var vistas = {}
	for c in deck.cards:
		vistas["%d-%d" % [c.value, c.suit]] = true
	assert_eq(vistas.size(), 40, "não deveria haver cartas repetidas")


func test_distribuicao_tira_vira_e_tres_cartas_por_jogador():
	var deck = DeckManager.new()
	autofree(deck)
	deck.create_deck()
	deck.shuffle_deck()
	assert_not_null(deck.draw_vira())
	var maos = deck.deal_hands(2, 3)
	assert_eq(maos.size(), 2)
	assert_eq(maos[0].size(), 3)
	assert_eq(maos[1].size(), 3)
	assert_eq(deck.cards.size(), 40 - 1 - 6)
