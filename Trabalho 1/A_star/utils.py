"""
* Arquivo: utils.py - utilitários utilizados pela aplicação
* Autores: Leonardo Marques & Pedro Gimenez
* INE5430 - Inteligência Artificial - 2026/2
"""

from pathlib import Path

# Abre o txt em modo de leitura e cria a string
def read_file(file_path: Path) -> str:
    file_content = str()
    with open(file=file_path, mode="r") as f:
        file_content = f.read()
    print(file_content)
    return file_content