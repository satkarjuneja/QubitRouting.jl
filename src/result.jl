
abstract type AbstractMapper end


struct RoutingMap
    circuit::Circuit
    initial::Vector{Int}   # initial[logical] = physical
    final::Vector{Int}
    swaps::Int
end
