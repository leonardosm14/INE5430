# Classe de Grafos
from dataclasses import dataclass, field

@dataclass
class Vertice:
    value: str
    neighbours: set['Vertice'] = field(default_factory=set)
    heuristic_value: float = 0.0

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

    def get_cost(self, A: Vertice, B: Vertice) -> float:
        for e in self.edges:
            if ((e.src == A and e.dst == B) or (e.src == B and e.dst == A)):
                return e.value
        return -1

def add_neighbours(edges: set[Edge]) -> set[Edge]:
    for edge in edges: 
        edge.src.neighbours.add(edge.dst)
        edge.dst.neighbours.add(edge.src)
    return edges