#figure(
  ```python
class Map:
  num_lines: int = 0
  num_columns: int = 0
  start: tuple[int, int] = (0, 0)
  finish: tuple[int, int] = (0, 0)
  grid: list[list[int | Literal['#']]] = list()

  def __init__(self, map: str) -> None:
      self.build_map(map)
  ```,
  kind: "code",
  supplement: "Código",
  caption: [Implementação da heurística proposta],
) <map_definition>
