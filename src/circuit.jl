struct Gate
    name::Symbol
    qubit_ids::Vector{Int}
    params::Vector{Float64}
end

Gate(name, qubit_ids) = Gate(name, collect(Int, qubit_ids), Float64[])

struct Circuit
    number_of_qubits::Int
    gates::Vector{Gate}
end