"""
* Arquivo: map.py - classe Map
* Autores: Leonardo Marques & Pedro Gimenez
* INE5430 - Inteligência Artificial - 2026/2
"""

from typing import Literal

# Cria classe que irá representar o mapa (Map). Tem como atributos
# a quantidade de linhas, colunas, coordenada inicial, final
# e a matriz que representa o mapa de fato
class Map:
    num_lines: int = 0
    num_columns: int = 0
    start: tuple[int, int] = (0, 0)
    finish: tuple[int, int] = (0, 0)
    grid: list[list[int | Literal['#']]] = list()

    def __init__(self, map: str) -> None:
        self.build_map(map)

    # Getters
    def get_num_lines(self) -> int:
        return self.num_lines

    def get_num_columns(self) -> int:
        return self.num_columns

    def get_start(self) -> tuple[int, int]:
        return self.start

    def get_finish(self) -> tuple[int, int]:
        return self.finish
    
    def get_value(self, l: int, c: int) -> int:
        # Considerando indexação començando em zero
        return self.grid[l][c]
    
    """
    Função de construção do mapa a partir de string no formato esperado:
    L C
    l_P c_P l_D c_D
    <linha 0: C células separadas por espaço>
    ...
    <linha L-1>
    """
    def build_map(self, map: str) -> None:
        values = map.split()

        self.num_lines = int(values[0])
        self.num_columns = int(values[1])
        self.start = (int(values[2]), int(values[3]))
        self.finish = (int(values[4]), int(values[5]))

        # Zera a grid, para poder sobrescrever com valores certos
        self.grid = [
            [0] * self.num_columns
            for i in range(0, self.num_lines)
        ]

        # Lê valores, seguindo ordem 6 + i*C + j
        for i in range(0, self.num_lines):
            for j in range(0, self.num_columns):
                val = values[6+i*self.num_columns+j]
                if (val != '#'):
                    val = int(val)
                self.grid[i][j] = val

        return