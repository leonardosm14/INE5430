// Métodos auxiliares
#let fill_blue(value) = table.cell(fill: blue.lighten(40%))[#value]

= Konane <minmax>

Para o problema do Konane, temos um tabuleiro $6 times 6$ em que cada lance captura peças do adversário, e perde o jogador que não tiver mais nenhum lance na sua vez.

== Implementação

A implementação foi feita a partir do HTML original disponibilizado pelo professor. Separamos a lógica a implementar em um arquivo JavaScript (`script.js`), que é utilizado pelo HTML. Como declarado na proposta, o importante é a elaboração da utilidade e da heurística $H_1$ para o jogo. Então, como não temos domínio da linguagem JavaScript, passamos as fórmulas de utilidade e heurística definidas por nós, com a explicação, para o modelo Claude Opus implementar no código e realizar o teste (como declarado na seção de uso de IA). É possível realizar o teste pelo próprio HTML, clicando no botão "Rodar análise", que compara a nossa heurística em 200 partidas por confronto, com a semente 42.

== Utilidade

A regra principal que define se um jogo é ganho é se o jogador da vez não possui mais nenhum lance a ser feito, independente da quantidade de peças restantes no tabuleiro. Então, tendo essa regra em vista, definimos três critérios para montar a utilidade, em ordem de prioridade:

+ Resultado: define quem venceu, $+1$ se o P1 (pretas) ganha e $-1$ se o P2 (brancas) ganha. O P1 tenta deixar o valor o maior possível e o P2 o menor, então a mesma conta serve para o computador jogando de qualquer lado.
+ Rapidez: se existem vários estados de vitória disponíveis, o atingido em menos lances futuros é o priorizado, dando menos chances para o adversário reverter o jogo. Em caso de vários estados de derrota, priorizamos o com mais lances, possibilitando ao computador mais chances de reverter a partida e ao adversário mais chances de errar.
+ Margem: serve como critério de desempate entre finais com o mesmo resultado e a mesma rapidez, priorizando a jogada em que restam mais peças do computador no tabuleiro.

Tendo definido estes critérios, chegamos na fórmula de utilidade da @eq_utilidade.

#math.equation(
  block: true,
  $ U(s) = sigma (10000 + 100 d) + (n_1 - n_2) $
) <eq_utilidade>

- $sigma$ (resultado): $+1$ se o P1 vence e $-1$ se o P2 vence;
- $d$ (rapidez): profundidade que ainda restava na busca quando o estado terminal foi encontrado. Como a busca vai só até a profundidade 3, $d in {0, 1, 2}$ e a quantidade de lances até o jogo acabar é $3 - d$. Quanto mais perto da raiz, maior o $d$, ou seja, mais cedo o jogo acaba. Com essa profundidade, as derrotas aparecem sempre com $d = 1$ (após a resposta do adversário), então na prática a rapidez diferencia as vitórias;
- $n_i$ (margem): peças do jogador $i$ no tabuleiro final.

Os pesos foram escolhidos para que nenhum critério de prioridade menor consiga inverter um de prioridade maior, mesmo no pior caso:

- A margem vai de $-17$ a $+17$, então duas margens diferem em no máximo $34$, que é menos que o peso de rapidez ($100$);
- A pior vitória vale $10000 + 0 - 17 = 9983$ e a melhor derrota vale $-10000 + 17 = -9983$, então nenhuma combinação de rapidez e margem faz uma derrota valer mais que uma vitória;
- O resultado também fica acima de qualquer valor da heurística ($|H_1| <= 595$, como mostrado na próxima seção), então uma vitória certa sempre vale mais que uma posição boa.

== Heurística $H_1$

Como perde quem fica sem lance, a heurística precisa estimar quem vai ficar sem lance primeiro. A referência do professor conta peças, mas isso diz pouco no Konane: todo lance captura pelo menos uma peça, então a diferença de peças quase não muda de um lance para outro, e ter mais peças não garante ter lances. Então definimos três critérios, em ordem de prioridade:

+ Mobilidade: quantidade de lances legais de cada jogador. É o critério mais ligado à regra de derrota, já que quem chega a 0 lances perde.
+ Peças móveis: quantidade de peças que têm pelo menos um lance. Corrige um problema da mobilidade, pois um salto duplo conta como dois lances da mesma peça, e se todos os lances estão em uma peça só, uma única captura zera tudo.
+ Material: quantidade de peças de cada jogador. É o critério da referência, aqui usado só como desempate.

Com isso, chegamos na fórmula da @eq_h1.

#math.equation(
  block: true,
  $ H_1 (s) = 4 (M_1 - M_2) + 2 (Q_1 - Q_2) + (n_1 - n_2) $
) <eq_h1>

- $M_i$ (mobilidade): lances legais do jogador $i$;
- $Q_i$ (peças móveis): peças do jogador $i$ com pelo menos um lance;
- $n_i$ (material): peças do jogador $i$.

Os pesos dobram a cada nível de prioridade, porque cada critério é menos ligado à vitória que o anterior. O valor é sempre do ponto de vista do P1 (positivo é bom para o P1), igual à referência. Como um jogador tem no máximo 17 peças, 4 direções e 2 saltos por direção, ele tem no máximo 136 lances, então $|H_1| <= 4 dot 136 + 2 dot 17 + 17 = 595$.

Um exemplo de por que $H_1$ é melhor que a referência é o primeiro lance da partida. O P1 tem 3 lances possíveis e todos capturam uma peça, então a referência dá $+1$ para os três e escolhe no sorteio. Já $H_1$ dá $-29$, $-21$ e $-29$, porque o lance $(2,0) arrow (2,2)$ deixa o adversário com 6 lances em vez de 7.

== Torneio e Análise

Seguindo o protocolo do enunciado (profundidade 3, lados alternados, 3 pares de partidas e semente 42), rodamos o confronto pelo botão "Rodar confronto" do próprio HTML, com o resultado apresentado na @tab_torneio.

#align(center)[#block(breakable: false)[
  #figure(
    table(
      columns: 7,
      align: (left, center, center, center, center, center, center),
      table.header(
        [*Confronto*], [Vit. $H_1$], [Exp. $H_1$], [ms $H_1$], [Vit. Ref.], [Exp. Ref.], [ms Ref.],
      ),
      [$H_1$ × Ref.], fill_blue[6], [248], [1,09], [0], [104], [0,16],
    ),
    kind: table,
    caption: [Torneio $H_1$ × Referência. Exp. = estados expandidos por jogada; ms = tempo médio por jogada],
  ) <tab_torneio>
]]

Os tempos foram medidos no Chrome em um Apple M2 e mudam de máquina para máquina. As vitórias e os estados expandidos não mudam, por causa da semente. Como 6 partidas podem ser sorte, rodamos também 200 partidas pelo botão "Rodar análise": $H_1$ venceu 195 e a referência 5.

Para saber qual critério de $H_1$ teve maior impacto, tiramos um critério de cada vez (peso 0) e colocamos essa versão contra $H_1$ completa, em 200 partidas cada (@tab_ablacao).

#align(center)[#block(breakable: false)[
  #figure(
    table(
      columns: 3,
      align: (left, center, center),
      table.header(
        [*Versão × $H_1$ completa*], [Vitórias da versão], [Vitórias de $H_1$],
      ),
      [Sem mobilidade], fill_blue[54], [146],
      [Sem peças móveis], [86], [114],
      [Sem material], [82], [118],
      [Só mobilidade], [94], [106],
    ),
    kind: table,
    caption: [Versões de $H_1$ sem um critério contra $H_1$ completa (200 partidas cada)],
  ) <tab_ablacao>
]]

A mobilidade foi o critério com maior impacto: sem ela, $H_1$ perde 73% das partidas. Sem peças móveis ou sem material, perde por volta de 57% a 59%, então esses dois ajudam, mas pouco. E só a mobilidade sozinha já quase empata com $H_1$ completa.

Sobre o custo, $H_1$ expande cerca de 2,4 vezes mais estados e leva umas 7 vezes mais tempo por jogada que a referência. Primeiro porque, para avaliar cada posição, $H_1$ precisa gerar a lista de lances dos dois jogadores, enquanto a referência só conta peças. Segundo porque a referência dá o mesmo valor para muitos lances, e com valores empatados a poda alfa-beta corta mais. Mesmo assim, cada jogada leva por volta de 1 ms, então o custo extra não pesa perto do ganho nas partidas. Tirar um critério também não deixaria $H_1$ mais barata, porque mobilidade e peças móveis saem da mesma lista de lances.
