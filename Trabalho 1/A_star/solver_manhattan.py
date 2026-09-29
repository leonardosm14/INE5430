"""
* Arquivo: solver.py - apresenta versão do resolvedor original (Manhattan)
* Autores: Leonardo Marques & Pedro Gimenez
* INE5430 - Inteligência Artificial - 2026/2
"""

from dataclasses import dataclass
from map import Map


@dataclass(frozen=True)
class SolverManhattan:
    map: Map

    # Resolve utilizando heurística de manhattan, retorna custo real e estimado
    def solve(self) -> tuple[int, int]:
        x, y = self.map.get_start()
        xf, yf = self.map.get_finish()
        real_cost = 0
        manhattan_cost = self._distance_manhattan(x, y)

        while (x != xf or y != yf):
            next_x, next_y, cost = self._get_best_move(x, y)
            real_cost += cost
            x, y = next_x, next_y

        return (real_cost, manhattan_cost)

    # Métodos internos

    # Verifica se a posição é válida (dentro do mapa e não é obstáculo)
    def _is_valid(self, x: int, y: int) -> bool:
        if (x < 0 or x >= self.map.get_num_lines()):
            return False
        if (y < 0 or y >= self.map.get_num_columns()):
            return False
        return self.map.get_value(l=x, c=y) != '#'

    # Retorna melhor movimento baseado na menor heurística de Manhattan (versão original) - A*
    def _get_best_move(self, x: int, y: int) -> tuple[int, int, int]:
        next_x, next_y = x, y
        best_cost, best_h = 0, float('inf')

        # Cima
        if (self._is_valid(x - 1, y)):
            h = self._distance_manhattan(x - 1, y)
            if (h < best_h):
                best_h = h
                best_cost = self._moviment_cost((x, y), (x - 1, y))
                next_x, next_y = x - 1, y

        # Baixo
        if (self._is_valid(x + 1, y)):
            h = self._distance_manhattan(x + 1, y)
            if (h < best_h):
                best_h = h
                best_cost = self._moviment_cost((x, y), (x + 1, y))
                next_x, next_y = x + 1, y

        # Esquerda
        if (self._is_valid(x, y - 1)):
            h = self._distance_manhattan(x, y - 1)
            if (h < best_h):
                best_h = h
                best_cost = self._moviment_cost((x, y), (x, y - 1))
                next_x, next_y = x, y - 1

        # Direita
        if (self._is_valid(x, y + 1)):
            h = self._distance_manhattan(x, y + 1)
            if (h < best_h):
                best_h = h
                best_cost = self._moviment_cost((x, y), (x, y + 1))
                next_x, next_y = x, y + 1

        return (next_x, next_y, best_cost)

    def _moviment_cost(self, u: tuple[int, int], v: tuple[int, int]) -> int:
        val_u = self.map.get_value(l=u[0], c=u[1])
        val_v = self.map.get_value(l=v[0], c=v[1])
        cost = 1 + max(0, val_v - val_u)
        return cost

    def _distance_manhattan(self, x: int, y: int) -> int:
        finish_x, finish_y = self.map.get_finish()
        dist = abs(x - finish_x) + abs(y - finish_y)
        return dist
    