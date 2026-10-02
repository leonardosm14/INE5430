# Trabalho 1 — Heurísticas e Utilidade

Trabalho 1 da disciplina **INE5430 - Inteligência Artificial**
(2026/2), do curso de Ciências da Computação da Universidade Federal de Santa
Catarina (UFSC).

## Autores

- Leonardo de Sousa Marques
- Pedro Henrique Gimenez

## Estrutura

- `A_star/` — Parte 1: busca A\* para navegação de um _rover_ em terreno acidentado.
- `Konane/` — Parte 2: MinMax — _Konane_

## Parte 1 — A\* em Terreno Acidentado

Dado um terreno representado por uma matriz de células, cada uma com uma altitude
inteira (0 a 9) ou um obstáculo (`#`), um _rover_ precisa ir de uma célula de
partida até uma célula de destino.
O objetivo é encontrar o caminho de custo mínimo com o algoritmo **A\***,
comparando a heurística de referência (distância de Manhattan) com uma heurística
proposta que também considera o ganho de altitude obrigatório até o destino.

### Execução

Primeiramente, verifique que você tem todas dependências baixadas:

```bash
pip3 install -r A_star/requirements.txt
```

O programa recebe um mapa em `.txt` e gera um relatório na pasta `outputs/` com o
custo, o tempo de execução e as métricas de busca de cada heurística:

```bash
python3 A_star/main.py --input A_star/inputs/facil.txt
```

Os casos de teste estão em `A_star/inputs/` e o relatório detalhado em
`docs`.

## Parte 2 — Konane

Jogo Konane 6×6 com MinMax e poda alfa-beta (profundidade 3), a partir do código-base
do professor. O `konane_scaffold_torneio.html` é o código-base com duas linhas
alteradas, e o `script.js` tem a nossa parte: a função de utilidade, a heurística H1
e um painel de análise.

### Execução

Basta abrir `Konane/konane_scaffold_torneio.html` no navegador:

- **Rodar confronto** (do código-base): torneio do enunciado, com P1 = H1 e P2 = Referência.
- **Rodar análise**: torneio estendido (200 partidas) e comparação da H1 sem cada critério.
