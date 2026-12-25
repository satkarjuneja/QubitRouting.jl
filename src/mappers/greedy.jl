# greedily places logical qubits on the chip as it encounters gates, so that
# qubits which interact early end up next to each other

struct GreedyMapper <: AbstractMapper end

# returns the shortest path from source to target (both included)
# returns an empty vector if target cannot be reached

# function bfs_circuit(hgraph::HardwareGraph, source::Int, target::Int)
#     n = nv(hgraph.graph)

#     visited = fill(false, n)
#     parent = fill(0, n)      # parent[v] is the node we came from to reach v

#     queue = Int[]
#     push!(queue, source)
#     visited[source] = true

#     while !isempty(queue)
#         u = popfirst!(queue)

#         if u == target
#             break
#         end

#         for v in neighbors(hgraph.graph, u)
#             if !visited[v]
#                 visited[v] = true
#                 parent[v] = u
#                 push!(queue, v)
#             end
#         end
#     end

#     if !visited[target]
#         return Int[]
#     end

#     # walk back from target to source using parent, then reverse
#     path = Int[]
#     node = target
#     while node != source
#         push!(path, node)
#         node = parent[node]
#     end
#     push!(path, source)

#     return reverse(path)
# end

# returns the free physical qubit closest to `start` (a free neighbour if there
# is one), or 0 if no free qubit can be reached from `start`
function nearest_free_qubit(hgraph::HardwareGraph, start::Int, used::Vector{Bool})
    n = nv(hgraph.graph)
    visited = fill(false, n)

    queue = Int[]
    push!(queue, start)
    visited[start] = true

    while !isempty(queue)
        u = popfirst!(queue)

        if !used[u]
            return u
        end

        for v in neighbors(hgraph.graph, u)
            if !visited[v]
                visited[v] = true
                push!(queue, v)
            end
        end
    end

    return 0
end

# returns an edge (u, v) of the chip where both u and v are free,
# or nothing if there is no such edge
function free_edge(hgraph::HardwareGraph, used::Vector{Bool})
    for e in edges(hgraph.graph)
        u = src(e)
        v = dst(e)
        if !used[u] && !used[v]
            return (u, v)
        end
    end
    return nothing
end

# returns the lowest numbered free physical qubit
function first_free_qubit(used::Vector{Bool})
    return findfirst(==(false), used)
end


# puts logical qubit `logical` as close as possible to physical qubit `anchor`
function place_near!(layout::Vector{Int}, used::Vector{Bool}, hgraph::HardwareGraph,
    logical::Int, anchor::Int)
    p = nearest_free_qubit(hgraph, anchor, used)
    if p == 0
        # nothing free is connected to anchor, so take any free qubit
        p = first_free_qubit(used)
    end
    place!(layout, used, logical, p)
end

# puts logical qubit `logical` on physical qubit `physical`
function place!(layout::Vector{Int}, used::Vector{Bool}, logical::Int, physical::Int)
    layout[logical] = physical
    used[physical] = true
end

function initial_mapping(circuit::Circuit, hgraph::HardwareGraph, ::GreedyMapper)
    n = nv(hgraph.graph)
    nq = circuit.number_of_qubits

    if nq > n
        throw(ArgumentError("circuit needs more qubits than the chip has"))
    end

    layout = fill(0, nq)     # layout[logical] = physical, 0 means not placed yet
    used = fill(false, n)    # used[physical] is true once a logical qubit sits there

    for (i, g) in enumerate(circuit.gates)
        if length(g.qubit_ids) > 2
            throw(ArgumentError("gate $i acts on more than two qubits"))
        end

        if length(g.qubit_ids) == 2
            a, b = g.qubit_ids
            x = layout[a]
            y = layout[b]

            if x == 0 && y == 0
                # neither is placed: put them on the two ends of a free edge
                edge = free_edge(hgraph, used)
                if edge === nothing
                    place!(layout, used, a, first_free_qubit(used))
                    place_near!(layout, used, hgraph, b, layout[a])
                else
                    u, v = edge
                    place!(layout, used, a, u)
                    place!(layout, used, b, v)
                end
            elseif x != 0 && y == 0
                # a is placed: put b next to it
                place_near!(layout, used, hgraph, b, x)
            elseif x == 0 && y != 0
                # b is placed: put a next to it
                place_near!(layout, used, hgraph, a, y)
            end
            # both placed: nothing to do here, routing will deal with it
        end
    end

    # qubits that never appear in a two-qubit gate go on whatever is left
    for q in 1:nq
        if layout[q] == 0
            place!(layout, used, q, first_free_qubit(used))
        end
    end

    # rewrite the circuit so every gate uses physical qubits
    gates = Gate[]
    for g in circuit.gates
        physical_ids = [layout[q] for q in g.qubit_ids]
        push!(gates, Gate(g.name, physical_ids, g.params))
    end

    return RoutingMap(Circuit(n, gates), layout, copy(layout), 0)
end
