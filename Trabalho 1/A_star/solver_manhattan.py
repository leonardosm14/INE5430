"""
* Arquivo: solver_.py - apresenta versão do resolvedor com heurística de referência (A*)
* Autores: Leonardo Marques & Pedro Gimenez
* INE5430 - Inteligência Artificial - 2026/2
"""

from heapq import heappush, heappop

from map import Map
from utils import Node

class SolverManhattan:
    map: Map

    # Construtor
    def __init__(self, map: Map) -> None:
        self.map = map
        # Métricas de busca, preenchidas por solve()
        self.generated = 0     # estados gerados (inseridos na fronteira)
        self.expanded = 0      # estados expandidos (removidos e processados)
        self.max_frontier = 0  # maior tamanho da fronteira (lista de abertos)

    def solve(self) -> tuple[int, int]:
        """Resolve usando A*, retorna custo real e heurística do nó inicial"""
        x, y = self.map.get_start()
        xf, yf = self.map.get_finish()
        
        # Heurística inicial
        h_inicial = self.heuristic(x, y)
        
        # Fila de prioridade (heap) - ordena por f(n) = g(n) + h(n)
        open_set: list[Node] = list()
        heappush(open_set, Node(x, y, 0, h_inicial))
        
        # Conjunto de nós visitados com seus custos
        visited: dict[tuple[int, int], int] = dict()

        self.generated = 1
        self.expanded = 0
        self.max_frontier = 1

        while (open_set):
            # Extrai nó com menor f(n)
            current = heappop(open_set)
            
            # Verifica se já visitamos com custo menor
            if (current.x, current.y) in visited:
                continue
            
            visited[(current.x, current.y)] = current.g
            self.expanded += 1

            # Objetivo alcançado
            if (current.x == xf and current.y == yf):
                return (current.g, h_inicial)
            
            # Expande vizinhos
            neighbors = self._get_neighbors(current.x, current.y)
            for (next_x, next_y, move_cost) in neighbors:
                if (next_x, next_y) not in visited:
                    g_novo = current.g + move_cost
                    h_novo = self.heuristic(next_x, next_y)
                    heappush(open_set, Node(next_x, next_y, g_novo, h_novo))
                    self.generated += 1

            self.max_frontier = max(self.max_frontier, len(open_set))
        
        # Se não encontrou caminho
        return (-1, h_inicial)
    
    # Métodos internos
    
    def _is_valid(self, x: int, y: int) -> bool:
        """Verifica se a posição é válida"""
        if (x < 0 or x >= self.map.get_num_lines()):
            return False
        if (y < 0 or y >= self.map.get_num_columns()):
            return False
        return self.map.get_value(l=x, c=y) != '#'
    
    def _get_neighbors(self, x: int, y: int) -> list[tuple[int, int, int]]:
        """Retorna vizinhos válidos com seus custos de movimento"""
        neighbors = []
        
        # Cima, Baixo, Esquerda, Direita
        directions = [(-1, 0), (1, 0), (0, -1), (0, 1)]
        
        for (dx, dy) in directions:
            next_x, next_y = x + dx, y + dy
            if (self._is_valid(next_x, next_y)):
                cost = self._moviment_cost((x, y), (next_x, next_y))
                neighbors.append((next_x, next_y, cost))
        
        return neighbors
    
    def _moviment_cost(self, u: tuple[int, int], v: tuple[int, int]) -> int:
        """Calcula o custo de movimento entre dois nós"""
        val_u = self.map.get_value(l=u[0], c=u[1])
        val_v = self.map.get_value(l=v[0], c=v[1])
        cost = 1 + max(0, val_v - val_u)
        return cost
    
    def _distance_manhattan(self, x: int, y: int) -> int:
        """Heurística de Manhattan"""
        finish_x, finish_y = self.map.get_finish()
        dist = abs(x - finish_x) + abs(y - finish_y)
        return dist
    
    def heuristic(self, x: int, y: int) -> int:
        return self._distance_manhattan(x, y)
