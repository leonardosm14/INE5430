#figure(
  ```python
class Solver(SolverManhattan):
  def heuristic(self, x: int, y: int) -> int:
    finish_x, finish_y = self.map.get_finish()
    alt_atual = self.map.get_value(l=x, c=y)
    alt_destino = self.map.get_value(l=finish_x, c=finish_y)
    ganho_altitude = max(0, alt_destino - alt_atual)
    return (self._distance_manhattan(x, y) + ganho_altitude)
  ```,
  kind: "code",
  supplement: "Código",
  caption: [Implementação da heurística proposta],
) <solver_proposed>
