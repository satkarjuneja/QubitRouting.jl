struct RoutingResult
    circuit::Circuit
    initial::Vector{Int}   # initial[logical] = physical
    final::Vector{Int}
    swaps::Int
end