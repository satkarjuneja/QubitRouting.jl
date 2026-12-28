"""
    GreedyRouter()

For each two-qubit gate on non-neighbours, swaps the first qubit along the shortest path until it is next to the second.
"""
struct GreedyRouter <: AbstractRouter end

function bfs_circuit(hgraph::HardwareGraph, source::Int, target::Int)
    n = nv(hgraph.graph)

    visited = fill(false, n)
    parent = fill(0, n)      # parent[v] is the node we came from to reach v

    queue = Int[]
    push!(queue, source)
    visited[source] = true

    while !isempty(queue)
        u = popfirst!(queue)

        if u == target
            break
        end

        for v in neighbors(hgraph.graph, u)
            if !visited[v]
                visited[v] = true
                parent[v] = u
                push!(queue, v)
            end
        end
    end

    if !visited[target]
        return Int[]
    end

    # walk back from target to source using parent, then reverse
    path = Int[]
    node = target
    while node != source
        push!(path, node)
        node = parent[node]
    end
    push!(path, source)

    return reverse(path)
end

# swaps whatever sits on physical qubits u and v, and updates both lookups
function swap_qubits!(layout::Vector{Int}, at::Vector{Int}, u::Int, v::Int)
    lu = at[u]
    lv = at[v]
    at[u] = lv
    at[v] = lu
    if lu != 0
        layout[lu] = v
    end
    if lv != 0
        layout[lv] = u
    end
end

# goes through the gates in order; when a two-qubit gate is on qubits that are
# not neighbours, swaps the first qubit along the shortest path until it is next
# to the second. Qubits stay where the swaps leave them (no swapping back).
function route(mapping::RoutingMap, hgraph::HardwareGraph, ::GreedyRouter)
    n = nv(hgraph.graph)
    nq = length(mapping.initial)

    layout = copy(mapping.initial)   # layout[logical] = physical, updated after every swap

    at = fill(0, n)                  # at[physical] = logical qubit sitting there, 0 if empty
    for l in 1:nq
        at[layout[l]] = l
    end

    # the mapped circuit uses the physical qubits of the initial layout,
    # this turns them back into logical qubits
    logical_at_start = copy(at)

    gates = Gate[]
    swaps = 0

    for g in mapping.circuit.gates
        logical_ids = [logical_at_start[p] for p in g.qubit_ids]

        if length(logical_ids) == 2
            a, b = logical_ids
            path = bfs_circuit(hgraph, layout[a], layout[b])

            # path = [a, p1, p2, ..., b]: move a forward until it is next to b
            for k in 1:length(path)-2
                swap_qubits!(layout, at, path[k], path[k+1])
                push!(gates, Gate(:swap, (path[k], path[k+1])))
                swaps += 1
            end
        end

        physical_ids = [layout[l] for l in logical_ids]
        push!(gates, Gate(g.name, physical_ids, g.params))
    end

    return RoutingResult(Circuit(n, gates), copy(mapping.initial), layout, swaps)
end