#figure(
  ```python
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
  ```,
  kind: "code",
  supplement: "Código",
  caption: [Implementação do método `solve` da classe `SolverManhattan`],
) <solver_m>
