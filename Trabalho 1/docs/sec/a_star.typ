// Métodos auxiliares
#let fill_blue(value) = table.cell(fill: blue.lighten(40%))[#value]
#let fill_gray(value) = table.cell(fill: gray.lighten(40%))[#value]
#let fill_orange(value) = table.cell(fill: orange.lighten(20%))[#value]

= _Rover_ em Terreno Acidentado <a_star>

Neste problema, temos um terreno representado por uma matriz de $L times C$ células, em que $L$ é o número de linhas e $C$ é o número de colunas. Cada célula $i$ possui um valor inteiro $x_i$, que indica a altitude dela, tal que $0 <= x_i <= 9$. Também podemos ter células com o valor \# (_hash tag_), que indica um obstáculo. A @celula_exemplo apresenta um exemplo de terreno.

#align(center)[
  #figure(
    table(
      columns: 5,
      align: center,
      fill_blue(0), [0], [2], fill_gray("#"), [9],
      [0], [1], [3], fill_gray("#"), [9],
      [0], [2], fill_gray("#"), [4], [8],
      [1], fill_gray("#"), [5], [5], [7],
      [1], [1], [6], [6], fill_orange(6),
    ),
    kind: image,
    caption: [Exemplo de Terreno $5 times 5$],
  ) <celula_exemplo>
]

Neste contexto, temos um robô (_rover_) posicionado em uma célula de
partida ($l_p, c_p$), cujo objetivo é chegar a uma célula de destino
($l_d, c_d$). No exemplo da @celula_exemplo, a célula de partida tem
posição $(0, 0)$, indicada em azul, e a célula de destino é a $(4, 4)$,
indicada em laranja.

O robô pode se movimentar nas quatro direções (cima, baixo, esquerda e direita), de modo que o custo do movimento é dado pela @eq_custo, tal que  $"alt"(.)$ representa a altitude (valor da célula), e movimento de $v arrow u$.

#math.equation(
  block: true,
  $ "custo" = 1 + max(0, "alt"(v) - "alt"(u)) $
)  <eq_custo>

Neste mesmo exemplo, o caminho ótimo -- isto é, com
custo mínimo -- seria:

#math.equation(
  block: true,
  numbering: none,
  $ (0,0) arrow (1,0) arrow (2,0) arrow (3,0) arrow (4,0)
    arrow (4,1) arrow (4,2) arrow (4,3) arrow (4,4). $
)

As altitudes das células percorridas são
$0 arrow 0 arrow 0 arrow 1 arrow 1 arrow 1 arrow 6 arrow 6 arrow 6$.
Assim, os custos dos movimentos são
$1 + 1 + 2 + 1 + 1 + 6 + 1 + 1$, resultando em um custo total de
$14$. 

Tendo em vista o problema, o objetivo desta seção é apresentar a heurística de referência fornecida pelo enunciado e elaborar uma nova heurística, com melhor estimativa de custo.

== Heurística de Referência

O enunciado apresenta a Distância de Manhattan como heurística de referência. Nesse sentido, realizamos a soma da diferança entre as coordenadas horizontais e verticais, a fim de estimar o custo/distância até a célula de destino, conforme representado na @eq_manhattan. Nesse caso, $l_n$ e $c_n$ representam a posição atual do robô.

#math.equation(
  block: true,
  $ H_m (x) = bar l_n - l_d bar  + bar c_n - c_d bar  $
)  <eq_manhattan>

Por exemplo, considerando o terreno da @celula_exemplo, inicialmente temos um custo estimado $H_m (0) = bar 0 - 4 bar  + bar 0 - 4 bar  = 8$. Em relação ao custo real, percebemos que $8 <= 14$. Logo, essa heurística sub-estima o valor real. A diferença produzida, neste caso, é $d_0 = 14-8 = 6$. O objetivo é propor uma nova heurística a fim de diminuir esse custo (em cada estado).

=== Implementação

Em nossa implementação, terreno é representado através da classe `Map`, instanciada a partir do construtor com a string de dados no formato esperado. 
A implementação da heurística de Manhattan está disponível no arquivo `solver_manhattan.py`, cuja lógica principal está encapsulada na classe `SolverManhattan`, por meio do método apresentado em @solver_m. A implementação do algoritmo A\* depende da utilização de estruturas de dados adequadas para organizar os nós da busca. Neste trabalho, são utilizadas duas estruturas principais: uma fila de prioridade, responsável por determinar a ordem de expansão dos nós, e um dicionário, utilizado para registrar as posições já exploradas.

A fila de prioridade é representada por `open_set: list[Node]` e gerenciada pelas operações `heappush()` e `heappop()` do módulo `heapq`. O uso de um heap binário permite realizar tanto a inserção quanto a remoção do elemento de menor prioridade em $O(log n)$ @python_heapq. A prioridade dos nós é determinada pelo custo estimado $f(n) = g(n) + h(n)$, em que $g(n)$ representa o custo real acumulado desde a origem e $h(n)$ corresponde à estimativa do custo restante até o destino.

A segunda estrutura é o dicionário `visited: dict[tuple[int, int], int]`, utilizado para registrar as posições que já foram exploradas. Para cada posição, o dicionário armazena o custo $g$ associado ao caminho utilizado quando ela foi explorada. Como a implementação de dicionários do Python oferece busca em tempo médio $O(1)$, é possível verificar de forma eficiente se uma determinada posição já foi explorada, evitando sua expansão novamente.

A utilização dessas estruturas está diretamente relacionada à eficiência do algoritmo. O A\*, utiliza uma função de avaliação que combina o custo acumulado com uma estimativa heurística do custo restante @4082128. A quantidade de nós explorados depende, portanto, da qualidade da heurística empregada. No pior caso, quando a heurística não fornece informação suficiente para direcionar a busca, o algoritmo pode explorar até $O(b^d)$ nós, em que $b$ representa o fator de ramificação e $d$ a profundidade da solução. Como esta implementação utiliza um heap binário, considerando $O(b^d)$ nós processados, a complexidade temporal pode ser expressa, de forma simplificada, como $O(b^d log(b^d))$.

#v(1em)

#include "codes/solver_m.typ"

== Heurística Proposta

Tendo em vista o objetivo de reduzir a diferença entre custo estimado e custo real, note que a função de custo (@eq_custo) penaliza apenas os movimentos em que a altitude aumenta, isto é, o termo $max(0, theta)$ nunca contribui quando o robô desce ou se mantém na mesma altitude. Isso sugere que, além da distância percorrida, a heurística deveria contabilizar o quanto de altitude o robô necessariamente precisa ganhar até chegar ao destino.

Seja $n = (l_n, c_n)$ o estado atual e $d = (l_d, c_d)$ o destino. Definimos o ganho de altitude necessário como

#math.equation(
  block: true,
  $ delta_"alt" (n) = max(0, "alt"(d) - "alt"(n)) $
)  <eq_delta_alt>

A heurística proposta é, então, a soma da distância de Manhattan com esse ganho de altitude:

#math.equation(
  block: true,
  $ H_p (n) = H_m (n) + delta_"alt" (n) $
)  <eq_heuristica_proposta>

=== Admissibilidade

Para qualquer caminho $n = v_0 arrow v_1 arrow dots.c arrow v_k = d$, o custo total é

#math.equation(
  block: true,
  $ "custo total" = sum_(i=1)^(k) (1 + max(0, "alt"(v_i) - "alt"(v_(i-1)))) $
)

Como $max(0, x) >= x$ e $max(0, x) >= 0$ para qualquer $x$, temos que a soma das parcelas de altitude satisfaz

#math.equation(
  block: true,
  $ sum_(i=1)^(k) max(0, "alt"(v_i) - "alt"(v_(i-1))) >= max(0, sum_(i=1)^(k) ("alt"(v_i) - "alt"(v_(i-1)))) $
)

O lado direito é uma soma telescópica, isto é, $sum ("alt"(v_i) - "alt"(v_(i-1))) = "alt"(d) - "alt"(n)$, independentemente do caminho escolhido. Logo, a parcela de altitude do custo total é sempre, no mínimo, $delta_"alt" (n)$. Além disso, como cada movimento altera $l$ ou $c$ em uma unidade, o número de movimentos $k$ é sempre, no mínimo, $H_m (n)$. Assim,

#math.equation(
  block: true,
  $ "custo total" >= H_m (n) + delta_"alt" (n) = H_p (n) $
)

o que garante que $H_p$ nunca superestima o custo real, isto é, é admissível.

=== Consistência

Além de admissível, $H_p$ é consistente: para todo par de estados vizinhos $u arrow v$, vale $H_p (u) <= "custo"(u, v) + H_p (v)$. Isso decorre de $max(0, x)$ ser uma função Lipschitz constante @walker_lipschitz_continuity --- ou seja, $bar max(0,a) - max(0,b) bar  <= bar a - b bar$ ---, aplicada tanto ao termo de Manhattan (que varia exatamente $plus.minus 1$ a cada movimento) quanto ao termo $delta_"alt"$. A consistência é relevante na nossa implementação (@solver_m), já que, ao marcar um nó como visitado na primeira vez em que ele é expandido, estamos implicitamente assumindo que essa primeira expansão já ocorre com o menor custo $g$ possível -- garantia que só é válida quando a heurística é consistente.

=== Exemplo

Considerando o terreno da @celula_exemplo, com $n = (0,0)$, $"alt"(n) = 0$ e $"alt"(d) = 6$:

#math.equation(
  block: true,
  numbering: none,
  $ H_p (0) = H_m (0) + max(0, 6 - 0) = 8 + 6 = 14 $
)

Note que, neste caso, $H_p (0) = 14$ coincide exatamente com o custo real do caminho ótimo, tornando a estimativa muito mais informativa que os $8$ obtidos com $H_m$ isoladamente (diferença $d_0 = 14 - 8 = 6$ reduzida para $0$).

=== Implementação

Para realizar a implementação, nossa classe `Solver` simplesmente irá herdar de `SolverManhattan` e sobrescrever o método da heurística. O método `solve()` continua funcionando sob a mesma lógica e busca A\*. O @solver_proposed apresenta a lógica descrita nas seções anteriores.

#v(1em)
#include "codes/proposed.typ"


#let render_map(data, start, finish, text_size: 11pt, cell_inset: 5pt) = {
  let (sl, sc) = start
  let (dl, dc) = finish
  let n_lines = data.len()
  let n_cols = data.at(0).len()

  let cells = ()
  for i in range(n_lines) {
    for j in range(n_cols) {
      let v = data.at(i).at(j)
      let content = [#v]
      if v == "#" {
        cells.push(fill_gray(content))
      } else if (i, j) == (sl, sc) {
        cells.push(fill_blue(content))
      } else if (i, j) == (dl, dc) {
        cells.push(fill_orange(content))
      } else {
        cells.push(content)
      }
    }
  }

  set text(size: text_size)
  table(
    columns: n_cols,
    align: center,
    inset: cell_inset,
    ..cells
  )
}

== Mapas de Entrada

Os quatro casos de teste foram projetados para variar a *estrutura do relevo e dos
obstáculos*, não o tamanho do mapa — o requisito de escala (mínimo $20 times 20$ em
ao menos um caso difícil) serve apenas para tornar as medidas do item 4 significativas.

#import "maps.typ": *

=== Caso Fácil — Relevo Monotônico

#align(center)[
  #figure(
    render_map(data_facil, (1, 0), (4, 5)),
    kind: image,
    caption: [Caso fácil: $6 times 6$, $P=(1,0)$, $D=(4,5)$, relevo em gradiente monotônico],
  ) <mapa_facil>
]

Este caso não possui obstáculos e a altitude cresce de forma monotônica e suave no
sentido de $P$ para $D$ — não há desvios obrigatórios nem variações bruscas de relevo.
A dificuldade é, portanto, mínima do ponto de vista estrutural: como a altitude nunca
oscila ao longo de nenhum caminho razoável, a soma telescópica usada na prova de
admissibilidade de $H_p$ (@eq_delta_alt) se torna *justa* (não apenas uma cota
inferior) — $H_p$ prevê exatamente o custo ótimo já no estado inicial
($H_p (P) = 12 = h^*(P)$), enquanto $H_m (P) = 8$ ainda erra por $4$ unidades. Esse
caso serve de controle: mostra o cenário em que a informação de relevo é suficiente
para tornar a heurística perfeita.

=== Caso Médio — Obstáculos com Relevo Irregular

#align(center)[
  #figure(
    render_map(data_medio, (2, 1), (6, 8), text_size: 12pt, cell_inset: 7pt),
    kind: image,
    caption: [Caso médio: $10 times 10$, $P=(2,1)$, $D=(6,8)$, obstáculos moderados e relevo não monotônico],
  ) <mapa_medio>
]

Aqui os obstáculos (colunas 3 e 7, parcialmente bloqueadas) obrigam desvios locais, e o
relevo deixa de ser monotônico: há uma "crista" de altitude 6–7 nas colunas 4 e 6 que o
_rover_ precisa contornar ou atravessar, e vales de altitude 1 pelos quais é vantajoso
passar. A dificuldade é moderada porque combina dois fatores que nenhuma das duas
heurísticas enxerga por completo — o desvio causado pelos obstáculos (invisível a
ambas) e a crista de relevo (parcialmente capturada por $H_p$, que piora a estimativa
quando o caminho precisa subir e descer mais de uma vez). Com $h^*(P) = 23$,
$H_m(P) = 11$ (erro $12$) e $H_p(P) = 15$ (erro $8$): $H_p$ melhora a estimativa, mas
está longe de ser exata, evidenciando o efeito dos obstáculos.

#pagebreak()
=== Caso Difícil 1 — Labirinto com Afunilamento de Relevo Neutro

#align(center)[
  #figure(
    render_map(data_dificil1, (9, 1), (9, 22), text_size: 10pt, cell_inset: 5.75pt),
    kind: image,
    caption: [Caso difícil 1: $24 times 24$, $P=(9,1)$, $D=(9,22)$, labirinto em pente com única passagem de relevo],
  ) <mapa_dificil1>
]

Este mapa constrói um labirinto em formato de "pente": paredes horizontais quase
completas (coluna 12 bloqueada em toda a grade) dividem o mapa em uma metade esquerda e
uma direita, cuja única passagem possível fica nas linhas 18–21, onde a coluna 12 tem
altitude 7 (em vez de obstáculo). Como $P$ e $D$ têm a mesma altitude (2), $delta_"alt" (P) = max(0, 2-2) = 0$,
de modo que $H_p (P) = H_m (P) = 21$ — a informação de relevo não agrega nada nesse
caso, porque a dificuldade real está inteiramente na topologia dos obstáculos, não no
relevo. O custo ótimo real é $h^*(P) = 45$, mais que o dobro da estimativa de ambas as
heurísticas (erro de $24$ unidades para as duas). Este caso evidencia explicitamente a
limitação de $H_p$: heurísticas baseadas em relevo não compensam labirintos — exibindo
exatamente o tipo de informação que $H$ *não* consegue capturar, por não ser permitido
usar busca sobre o mapa para "enxergar" os obstáculos à frente.

=== Caso Difícil 2 — Relevo Oscilante com Barreiras Repetidas

#align(center)[
  #figure(
    render_map(data_dificil2, (1, 1), (22, 3), text_size: 10pt, cell_inset: 5pt),
    kind: image,
    caption: [Caso difícil 2: $24 times 24$, $P=(1,1)$, $D=(22,3)$, bandas de relevo crescente com passagens de altitude 9],
  ) <mapa_dificil2>
]

O mapa é organizado em seis "bandas" horizontais de altitude crescente (0, 1, 2, 3, 4 e
5), cada uma separada da seguinte por uma linha quase totalmente bloqueada, com uma
única fresta de altitude 9 no centro. Para ir de $P$ a $D$, o rover precisa atravessar
cinco dessas frestas, subindo a 9 e descendo de volta à banda seguinte a cada travessia
— um padrão de subida e descida repetido que a soma telescópica de $delta_"alt" (n)$
(@eq_delta_alt) não captura: ela mede apenas a diferença líquida entre a altitude
atual e a do destino ($7 - 0 = 7$ … dividido pelas bandas), não a soma de várias
subidas intermediárias até 9 seguidas de quedas. Com $h^*(P) = 81$, $H_m(P) = 23$ (erro
$58$) e $H_p(P) = 28$ (erro $53$), a melhoria de $H_p$ sobre $H_m$ é proporcionalmente
pequena frente ao caso fácil — exatamente a região do espaço de busca em que $H_p$ é
menos precisa, por não conseguir enxergar oscilações de relevo ao longo do caminho,
apenas seu saldo final.

== Execução e Comparação

O ponto de entrada do nosso programa é o arquivo `main.py`, que toma como argumento de entrada um input em formato `.txt`. Tais arquivos estão na pasta `inputs/`, identificados por seu nível de dificuldade e equivalentes aos mapas apresentados na seção anterior. Dessa forma, @exemplo_a_star apresenta o formato de execução do programa para cada caso.

#v(1em)
#include "codes/exemplo_a_star.typ"

#v(1em)
Para cada execução, reportamos os dados solicitados no enunciado, isto é: custos estimados por cada heurística no estado inicial, custos reais (sempre iguais), tempo de execução com cada heurística, número de estados gerados e expandidos e o maior tamanho da fronteira (lista de abertos). Esses dados são gravados automaticamente na pasta `outputs/`, em um arquivo de texto com o mesmo nome do caso de entrada, produzido pelos método `write_report()`.

=== Precisão das Heurísticas

A @tab_precisao reúne, para cada caso de teste, o custo real do caminho ótimo $h^*(P)$ e a estimativa de cada heurística no estado inicial, acompanhada do erro $h^*(P) - H(P)$.

#align(center)[
  #figure(
    table(
      columns: 6,
      align: (left, center, center, center, center, center),
      table.header(
        [*Caso*], [$h^*(P)$], [$H_m (P)$], [Erro $H_m$], [$H_p (P)$], [Erro $H_p$],
      ),
      [Fácil], [12], [8], fill_orange(4), [12], fill_blue(0),
      [Médio], [23], [11], fill_orange(12), [15], fill_blue(8),
      [Difícil 1], [45], [21], fill_gray(24), [21], fill_gray(24),
      [Difícil 2], [81], [23], fill_orange(58), [28], fill_blue(53),
    ),
    kind: table,
    caption: [Precisão das heurísticas no estado inicial de cada caso],
  ) <tab_precisao>
]

Com base na tabela, podemos fazer três apontamentos. Primeiro, todos os erros são não negativos, isto é, $H(P) <= h^*(P)$ em todos os casos e para ambas as heurísticas, o que sustenta empiricamente a admissibilidade demonstrada na @eq_heuristica_proposta. Segundo, $H_p$ nunca é menos precisa que $H_m$: o erro de $H_p$ é sempre menor ou igual ao de $H_m$, confirmando que a parcela $delta_"alt" (n)$ apenas acrescenta informação, sem comprometer a admissibilidade. A informação adicional vem exatamente do ganho de altitude obrigatório até o destino --- nos casos fácil, em que o relevo é monotônico, $delta_"alt"$ fecha toda a lacuna e torna a estimativa exata.

Por fim, os casos difíceis delimitam onde $H_p$ é menos precisa. No Difícil 1 (destacado em cinza), partida e destino têm a mesma altitude, logo $delta_"alt" (P) = 0$ e $H_p$ coincide com $H_m$: a dificuldade está na topologia dos obstáculos, invisível a qualquer heurística baseada em relevo. No Difícil 2, o relevo oscila em bandas, e como $delta_"alt"$ mede apenas o saldo líquido de altitude --- não as subidas e descidas intermediárias ---, a melhora de $H_p$ sobre $H_m$ é proporcionalmente modesta (de $58$ para $53$). A precisão de $H_p$ é, portanto, máxima em relevos monotônicos e mínima em labirintos ou relevos oscilantes.

=== Desempenho do A\*

A @tab_desempenho compara o desempenho do A\* com as duas heurísticas, reportando o custo do caminho encontrado, o tempo de execução, o número de estados gerados e expandidos e o maior tamanho da fronteira.

#align(center)[
  #figure(
    table(
      columns: 7,
      align: (left, center, center, center, center, center, center),
      table.header(
        [*Caso*], [*Heur.*], [Custo], [Tempo (s)], [Gerados], [Expand.], [Front. máx],
      ),
      [Fácil], [$H_m$], [12], [0,00139], [56], [31], [18],
      [Fácil], [$H_p$], [12], [0,00122], [48], fill_blue([21]), [26],
      [Médio], [$H_m$], [23], [0,00181], [100], [67], [19],
      [Médio], [$H_p$], [23], [0,00130], [97], fill_blue([63]), [22],
      [Difícil 1], [$H_m$], [45], [0,0064], [479], [276], [92],
      [Difícil 1], [$H_p$], [45], [0,0063], [479], fill_gray([276]), [92],
      [Difícil 2], [$H_m$], [81], [0,0097], [604], [357], [36],
      [Difícil 2], [$H_p$], [81], [0,0060], [567], fill_blue([334]), [35],
    ),
    kind: table,
    caption: [Desempenho do A\* com cada heurística nos quatro casos],
  ) <tab_desempenho>
]

Os resultados confirmam a relação esperada entre precisão e esforço de busca. Nos casos em que $H_p$ é estritamente mais precisa (Fácil, Médio e Difícil 2), ela expande menos estados que $H_m$ (destacado em azul): no caso fácil, a queda é de $31$ para $21$ estados expandidos ($-32%$), proporcional à eliminação completa do erro heurístico. No Difícil 1 (destacado em cinza), em que as duas heurísticas são idênticas, o A\* explora exatamente o mesmo número de estados ($479$ gerados, $276$ expandidos) e a mesma fronteira máxima ($92$) --- a diferença de tempo observada é apenas ruído de medição, já que o percurso de busca é igual.

Vale notar que o custo do caminho encontrado é sempre o ótimo e idêntico entre as heurísticas, como garante a admissibilidade de ambas. A fronteira máxima, por sua vez, não acompanha monotonicamente a redução de expansões: no caso fácil, $H_p$ expande menos, mas mantém uma fronteira maior ($26$ contra $18$), pois a estimativa exata adia a remoção de nós com mesmo $f$, acumulando empates temporariamente na lista de abertos. De modo geral, a melhoria de desempenho de $H_p$ é mais expressiva justamente nos casos em que sua precisão supera a de $H_m$, e nula quando ambas coincidem --- exatamente o que a análise da @tab_precisao antecipa.

Vale notar que o custo do caminho encontrado é sempre o ótimo e idêntico entre as heurísticas, como garante a admissibilidade de ambas. A fronteira máxima, por sua vez, não acompanha monotonicamente a redução de expansões: no caso fácil, $H_p$ expande menos, mas mantém uma fronteira maior ($26$ contra $18$), pois a estimativa exata adia a remoção de nós com mesmo $f$, acumulando empates temporariamente na lista de abertos. De modo geral, a melhoria de desempenho de $H_p$ é mais expressiva justamente nos casos em que sua precisão supera a de $H_m$, e nula quando ambas coincidem --- exatamente o que a análise da @tab_precisao antecipa.

