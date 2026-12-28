
abstract type AbstractMapper end
abstract type AbstractRouter end

struct RoutingMap
    circuit::Circuit
    initial::Vector{Int}   # initial[logical] = physical
    final::Vector{Int}
end

struct RoutingResult
    circuit::Circuit
    initial::Vector{Int}   # initial[logical] = physical
    final::Vector{Int}     # including swaps
    swaps::Int
end


# prints the layout and the mapped circuit, and marks the two-qubit gates whose
# qubits are not neighbours on the chip (those still need routing)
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
