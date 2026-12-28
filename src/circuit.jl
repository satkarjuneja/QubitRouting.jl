"""
    Gate(name, qubit_ids, params)
    Gate(name, qubit_ids)

A gate called `name` (e.g. `:cx`) acting on the qubits `qubit_ids`, with optional parameters.
"""
struct Gate
    name::Symbol
    qubit_ids::Vector{Int}
    params::Vector{Float64}
end

Gate(name, qubit_ids) = Gate(name, collect(Int, qubit_ids), Float64[])

"""
    Circuit(number_of_qubits, gates)

A quantum circuit: a list of gates applied in order to `number_of_qubits` qubits.
"""
struct Circuit
    number_of_qubits::Int
    gates::Vector{Gate}
end