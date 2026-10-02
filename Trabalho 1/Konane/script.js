// Parte 2 da AP1: tudo o que é nosso. O resto é o código do professor em
// konane_scaffold_torneio.html, que carrega este arquivo no final e chama
// utilidade() no minimax quando um jogador fica sem lance.

// ── UTILIDADE ────────────────────────────────────────────────────────────────
//   U(s) = sinal · (10000 + 100·d) + (n1 − n2)
//   sinal = +1 se P1 venceu, −1 se P2 venceu
//   d     = profundidade que ainda restava na busca (maior = fim mais perto)
//   n1−n2 = diferença de peças no fim (só desempate)
// Cada nível de peso é maior que tudo o que os níveis abaixo somam:
// a margem vai de −17 a +17 (diferença máxima 34 < 100), e a pior vitória
// (10000 − 17) fica acima da melhor derrota (−10000 + 17) e de qualquer H1 (|H1| ≤ 595).

function utilidade(state, perdedor, d) {
  const sinal = (perdedor === 1) ? -1 : 1;
  return sinal * (10000 + 100 * d) + (contarPecas(state, 1) - contarPecas(state, 2));
}

// ── HEURÍSTICA H1 ────────────────────────────────────────────────────────────
//   H1(s) = 4·(M1 − M2) + 2·(Q1 − Q2) + 1·(n1 − n2)
//   M = lances legais, Q = peças com algum lance, n = peças

const PESOS_H1 = { mobilidade: 4, pecasMoveis: 2, material: 1 };

function pecasComLance(lances) {
  return new Set(lances.map(m => m.de.l + ',' + m.de.c)).size;
}

function avaliar(state, pesos) {
  const m1 = movimentosValidos(state, 1), m2 = movimentosValidos(state, 2);
  return pesos.mobilidade  * (m1.length - m2.length)
       + pesos.pecasMoveis * (pecasComLance(m1) - pecasComLance(m2))
       + pesos.material    * (contarPecas(state, 1) - contarPecas(state, 2));
}

function heuristica_1(state) {
  return avaliar(state, PESOS_H1);
}

HEURISTICAS.h1 = heuristica_1;
atualizarSeletores();

// ── ANÁLISE: torneio estendido e ablação (H1 sem cada critério) ─────────────

function confronto(hA, hB, pares) {
  setSeed(42);
  const A = { vit: 0, exp: 0, jog: 0, ms: 0 }, B = { vit: 0, exp: 0, jog: 0, ms: 0 };
  for (let i = 0; i < pares; i++) {
    for (const ladoA of [1, 2]) {
      const r = (ladoA === 1) ? jogarPartida(hA, hB) : jogarPartida(hB, hA);
      if (r.vencedor === ladoA) A.vit++; else B.vit++;
      for (const [acc, lado] of [[A, ladoA], [B, 3 - ladoA]]) {
        acc.exp += r.stats[lado].expandidos;
        acc.jog += r.stats[lado].jogadas;
        acc.ms  += r.stats[lado].ms;
      }
    }
  }
  return { A, B };
}

const sem = criterio => state => avaliar(state, { ...PESOS_H1, [criterio]: 0 });

const CONFRONTOS_ANALISE = [
  ['H1', 'Referência', heuristica_1, heuristica_referencia],
  ['H1 sem mobilidade', 'H1', sem('mobilidade'), heuristica_1],
  ['H1 sem peças móveis', 'H1', sem('pecasMoveis'), heuristica_1],
  ['H1 sem material', 'H1', sem('material'), heuristica_1],
  ['Só mobilidade', 'H1', state => avaliar(state, { mobilidade: 4, pecasMoveis: 0, material: 0 }), heuristica_1],
];

async function rodarAnalise() {
  const pares = 100;
  const saida = document.getElementById('analise');
  saida.innerHTML = '';
  for (const [nomeA, nomeB, hA, hB] of CONFRONTOS_ANALISE) {
    await new Promise(r => setTimeout(r, 0));
    const { A, B } = confronto(hA, hB, pares);
    saida.insertAdjacentHTML('beforeend',
      `<tr><td>${nomeA} × ${nomeB}</td><td>${A.vit} × ${B.vit}</td>` +
      `<td>${(A.exp / A.jog).toFixed(0)} × ${(B.exp / B.jog).toFixed(0)}</td>` +
      `<td>${(A.ms / A.jog).toFixed(2)} × ${(B.ms / B.jog).toFixed(2)}</td></tr>`);
  }
}

document.querySelector('.panels').insertAdjacentHTML('beforeend', `
  <div class="panel">
    <h3>Análise (nossa)</h3>
    <div class="tournament" style="font-size:0.72rem;color:#666;margin-bottom:8px">
      200 partidas por confronto, seed 42. Leva alguns segundos.
    </div>
    <button onclick="rodarAnalise()">▶ Rodar análise</button>
    <table class="tourn-tab">
      <thead><tr><th>A × B</th><th>vit.</th><th>exp./jog.</th><th>ms/jog.</th></tr></thead>
      <tbody id="analise"></tbody>
    </table>
  </div>`);
