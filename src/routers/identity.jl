# maps iᵗʰ logical qubit to iᵗʰ physical qubit

abstract type AbstractRouter end

struct IdentityRouter <: AbstractRouter end

# maps logical qubit i to physical qubit i
function route(circuit::Circuit, hgraph::Hardware_Graph, ::IdentityRouter)
    n = nv(hgraph.graph)
    circuit.number_of_qubits <= n ||
        throw(ArgumentError("circuit needs more qubits than the chip has"))

    for (i, g) in enumerate(circuit.gates)
        length(g.qubit_ids) <= 2 ||
            throw(ArgumentError("gate $i acts on more than two qubits"))
        if length(g.qubit_ids) == 2
            a, b = g.qubit_ids
            has_edge(hgraph.graph, a, b) ||
                throw(ArgumentError("gate $i: qubits $a and $b are not connected"))
        end
    end

    mapping = collect(1:circuit.number_of_qubits)
    return RoutingResult(Circuit(n, copy(circuit.gates)), mapping, copy(mapping), 0)
end