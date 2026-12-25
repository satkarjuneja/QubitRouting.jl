# maps iᵗʰ logical qubit to iᵗʰ physical qubit

function route(circuit::Circuit,hgraph::Hardware_Graph, ::RoutingResult)
    n=nv(hgraph.graph)
    circ.nqubits <= n || throw(ArgumentError("circuit needs more qubits than the chip has"))

    for (i, g) in enumerate(circuit.gates)
        length(g.qubits) <= 2 ||
            throw(ArgumentError("gate $i acts on more than two qubits")) # only two for now
        if length(g.qubits) == 2
            a, b = g.qubits
            has_edge(hgraph.graph, a, b) ||
                throw(ArgumentError("gate $i: qubits $a and $b are not connected"))
        end
    end

    mapping = collect(1:circ.nqubits) # 1:1 , 2:2, .... for identity

    return RoutingResult(Circuit(n, copy(hgraph.gates)),mapping,copy(mapping),0)

    

end