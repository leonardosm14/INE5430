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
