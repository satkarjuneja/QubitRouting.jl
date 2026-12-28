"""
Supertype of all mappers, which choose where each logical qubit starts on the chip.
"""
abstract type AbstractMapper end

"""
Supertype of all routers, which insert SWAPs so every two-qubit gate acts on neighbours.
"""
abstract type AbstractRouter end

"""
    initial_mapping(circuit, hgraph, mapper) -> RoutingMap

Place the logical qubits of `circuit` on the chip `hgraph` using `mapper`.

Available mappers: [`IdentityMapper`](@ref), [`GreedyMapper`](@ref).

    initial_mapping(circuit, line(4), GreedyMapper())
"""
function initial_mapping end

"""
    route(mapping, hgraph, router) -> RoutingResult

Insert SWAPs into `mapping.circuit` so it can run on the chip `hgraph`.

Available routers: [`GreedyRouter`](@ref).

    route(mapping, line(4), GreedyRouter())
"""
function route end

"""
    RoutingMap(circuit, initial, final)

Output of a mapper: `circuit` on physical qubits and the layout `initial[logical] = physical`.
"""
struct RoutingMap
    circuit::Circuit
    initial::Vector{Int}   # initial[logical] = physical
    final::Vector{Int}
end

"""
    RoutingResult(circuit, initial, final, swaps)

Output of a router: the routed `circuit`, the layouts before and after routing, and the number of SWAPs added.
"""
struct RoutingResult
    circuit::Circuit
    initial::Vector{Int}   # initial[logical] = physical
    final::Vector{Int}     # including swaps
    swaps::Int
end


"""
    show_mapping([io], result, hgraph)

Print the layout and the mapped circuit, marking gates whose qubits are not neighbours on `hgraph`.
"""
function show_mapping(io::IO, result::RoutingMap, hgraph::HardwareGraph)
    println(io, "Layout (logical => physical): ", result.initial)
    println(io, "Mapped circuit (physical qubits):")
    for g in result.circuit.gates
        note = ""
        if length(g.qubit_ids) == 2
            a, b = g.qubit_ids
            if !has_edge(hgraph.graph, a, b)
                note = "   <- not adjacent, needs routing"
            end
        end
        println(io, "  ", g.name, " ", g.qubit_ids, note)
    end
end

show_mapping(result::RoutingMap, hgraph::HardwareGraph) = show_mapping(stdout, result, hgraph)
