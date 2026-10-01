"""
* Arquivo: main.py - ponto de entrada da aplicação
* Autores: Leonardo Marques & Pedro Gimenez
* INE5430 - Inteligência Artificial - 2026/2
"""

# Bibliotecas
from argparse import ArgumentParser
from datetime import datetime
from pathlib import Path

# Interno
from utils import read_file, write_report, Result
from map import Map
from solver_manhattan import SolverManhattan
from solver import Solver

# Metódos (constantes)
MANHATTAN = "Manhattan"
PROPOSED = "Proposed"

# Executa um método, cronometra, imprime o resumo e devolve as métricas
def solve(map: Map, method: str) -> Result:
    print(f"Solving with {method} method...")

    # Seleciona o solver
    if (method == MANHATTAN):
        solver = SolverManhattan(map)
    else:
        solver = Solver(map)

    start = datetime.now()
    real_cost, estimated_cost = solver.solve()
    elapsed = (datetime.now() - start).total_seconds()

    result = Result(
        method=method,
        real_cost=real_cost,
        estimated_cost=estimated_cost,
        time_seconds=elapsed,
        generated=solver.generated,
        expanded=solver.expanded,
        max_frontier=solver.max_frontier,
    )

    print(f"real_cost={result.real_cost}, estimated_cost={result.estimated_cost}\n")

    return result

if __name__ == "__main__":
    # Lógica de parsing para capturar JSON de entrada
    parser = ArgumentParser(description="Parser de entrada da aplicação.")
    parser.add_argument("--input", '-i', help="Caminho para o JSON de entrada.")
    args = parser.parse_args()

    # Lê mapa de .txt
    file_path = Path(args.input)
    file_content = read_file(file_path=file_path)

    # Instancia Map e constrói a partir do file_content
    map = Map(map=file_content)
    map.build_map(map=file_content)

    # Resolve com Manhattan e com o método proposto
    results = [
        solve(map=map, method=MANHATTAN),
        solve(map=map, method=PROPOSED),
    ]

    # Gera o relatório em output/ reusando o nome do arquivo de entrada
    output_path = write_report(file_path, map, results)
    print(f"Report written to {output_path}")