struct Gate
    name::Symbol
    qubit_ids::Vector{Int}
    params::Vector{Int}
end

struct Circuit
    number_of_qubits::Int
    gates::Vector{Gate}
end

