# Example: routing a circuit with IdentityRouter.
using QubitRouting

# A chip with 4 qubits connected in a line: 1 — 2 — 3 — 4
chip = line(4)

# A circuit that prepares a 4-qubit GHZ state. Every two-qubit gate acts on
# neighbouring qubits, so it already fits the line chip without any SWAPs.
ghz = Circuit(4, [
    Gate(:h,  (1,)),
    Gate(:cx, (1, 2)),
    Gate(:cx, (2, 3)),
    Gate(:cx, (3, 4)),
])

result = route(ghz, chip, IdentityRouter())

println("Routed circuit:")
for g in result.circuit.gates
    println("  ", g.name, " ", g.qubit_ids)
end
println("Initial layout (logical => physical): ", result.initial)
println("Final layout   (logical => physical): ", result.final)
println("SWAPs inserted: ", result.swaps)


# Example 2

# IdentityRouter never inserts SWAPs, so a gate between two qubits that are
# not connected on the chip is rejected.
far = Circuit(4, [Gate(:cx, (1, 4))])

try
    route(far, chip, IdentityRouter())
catch err
    err isa ArgumentError || rethrow()
    println("\nCould not route `cx 1 4` on a line: ", err.msg)
end
