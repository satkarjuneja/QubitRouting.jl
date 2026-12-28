"""
    HardwareGraph(graph)

A chip: physical qubits are vertices, and an edge means two qubits can share a two-qubit gate.
`graph` must be a Graphs.jl `SimpleGraph` (undirected); other graph types are not supported.
"""
struct HardwareGraph
    graph::SimpleGraph{Int}
end

"""
    line(n)

A chip with `n` qubits connected in a line: 1 — 2 — … — n.
"""
line(n) = HardwareGraph(path_graph(n))
