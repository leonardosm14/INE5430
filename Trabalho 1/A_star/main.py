"""
* Arquivo: main.py - ponto de entrada da aplicação
* Autores: Leonardo Marques & Pedro Gimenez
* INE5430 - Inteligência Artificial - 2026/2
"""

# Bibliotecas
from argparse import ArgumentParser
from pathlib import Path
from dataclasses import dataclass

# Interno
from utils import read_file
from map import Map
from solver_manhattan import SolverManhattan
from solver import Solver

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

    # Resolvedor (solver) - Manhattan
    solver_m = SolverManhattan(map)

    # Resolve com heurística de Manhattan, retorna custo total
    real_cost, manhattan_cost = solver_m.solve()
    print(f"{real_cost}")
    print(f"{manhattan_cost}")

    # Resolvedor (solver) - Proposto
    solver_p = Solver(map)

    # Resolve com heurística de Manhattan, retorna custo total
    real_cost, proposed_cost = solver_p.solve()
    print(f"{real_cost}")
    print(f"{proposed_cost}")