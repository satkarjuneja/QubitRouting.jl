# Example: mapping a circuit with IdentityMapper.
using QubitRouting

# 4 qubits connected in a line: 1 — 2 — 3 — 4
chip = line(4)

# A circuit that prepares a 4-qubit GHZ state. Every two-qubit gate acts on
# neighbouring qubits, so the identity layout already fits the line chip.
ghz = Circuit(4, [
    Gate(:h,  (1,)),
    Gate(:cx, (1, 2)),
    Gate(:cx, (2, 3)),
    Gate(:cx, (3, 4)),
])

result = initial_mapping(ghz, chip, IdentityMapper())
show_mapping(result, chip)


# Example 2

# gate between two qubits that are not connected on the chip is rejected.
far = Circuit(4, [Gate(:cx, (1, 4))])

try
    initial_mapping(far, chip, IdentityMapper())
catch err
    if !(err isa ArgumentError)
        rethrow()
    end
    println("\nCould not map `cx 1 4` on a line: ", err.msg)
end
