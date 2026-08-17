# Classe de Grafos
from dataclasses import dataclass, field

@dataclass
class Vertice:
    value: str
    neighbours: list['Vertice'] = field(default_factory=list)

    def __hash__(self):
        return hash(self.value)

    def __eq__(self, other):
        return self.value == other.value

@dataclass
class Edge:
    src: Vertice
    dst: Vertice
    value: float
    
@dataclass
class Graph:
    vertices: list[Vertice]
    edges: list[Edge]