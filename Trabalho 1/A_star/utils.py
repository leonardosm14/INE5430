"""
* Arquivo: utils.py - utilitários utilizados pela aplicação
* Autores: Leonardo Marques & Pedro Gimenez
* INE5430 - Inteligência Artificial - 2026/2
"""

from dataclasses import dataclass
from pathlib import Path

# Classe de Nodo utilizado nos algoritmos de busca (A*)
@dataclass
class Node:
    x: int
    y: int
    g: int  # custo real do caminho desde o início
    h: int  # heurística estimada até o objetivo
    
    def __lt__(self, other):
        """Comparação para usar em heap (por f = g + h)"""
        return (self.g + self.h) < (other.g + other.h)

# Abre o txt em modo de leitura e cria a string
def read_file(file_path: Path) -> str:
    file_content = str()
    with open(file=file_path, mode="r") as f:
        file_content = f.read()
    return file_content

# Resultado de uma execução do A*, reunindo custos e métricas de busca
@dataclass
class Result:
    method: str
    real_cost: int        # custo do caminho encontrado (h* no estado inicial)
    estimated_cost: int   # heurística no estado inicial, H(P)
    time_seconds: float   # tempo de execução
    generated: int        # estados gerados
    expanded: int         # estados expandidos
    max_frontier: int     # maior tamanho da fronteira

# Monta o conteúdo textual do relatório a partir dos resultados
def build_report(name: str, map, results: list[Result]) -> str:
    sl, sc = map.get_start()
    dl, dc = map.get_finish()

    lines = [
        f"Relatório de Execução A* - {name}",
        f"Dimensões: {map.get_num_lines()} x {map.get_num_columns()}",
        f"Partida: ({sl}, {sc}) | Destino: ({dl}, {dc})",
        "",
        "Precisão da heurística (estado inicial)",
        f"{'Método':<12}{'H(P)':>8}{'h*(P)':>8}{'Erro':>8}",
    ]
    for r in results:
        error = r.real_cost - r.estimated_cost
        lines.append(f"{r.method:<12}{r.estimated_cost:>8}{r.real_cost:>8}{error:>8}")

    lines += [
        "",
        "Desempenho da busca",
        f"{'Método':<12}{'Custo':>8}{'Tempo(s)':>12}{'Gerados':>10}{'Expand.':>10}{'Front.máx':>11}",
    ]
    for r in results:
        lines.append(
            f"{r.method:<12}{r.real_cost:>8}{r.time_seconds:>12.6f}"
            f"{r.generated:>10}{r.expanded:>10}{r.max_frontier:>11}"
        )

    return "\n".join(lines) + "\n"

# Escreve o relatório na pasta de saída, reusando o nome do arquivo de entrada
def write_report(input_path: Path, map, results: list[Result],
                 output_dir: Path = Path("outputs")) -> Path:
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / f"{input_path.stem}.txt"
    content = build_report(input_path.stem, map, results)
    with open(output_path, mode="w") as f:
        f.write(content)
    return output_path
