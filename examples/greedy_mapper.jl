using QubitRouting

# A chip with 4 qubits connected in a line: 1 — 2 — 3 — 4
chip = line(4)


# Example 1: a chain of interactions
#
# The qubits interact in the order 1-4, 4-2, 2-3. With the identity layout
# the first gate, cx 1 4, is not on neighbouring qubits, so IdentityMapper
# rejects this circuit. GreedyMapper instead puts each qubit next to the one
# it talks to, so every gate fits the line.

chain = Circuit(4, [
    Gate(:h,  (1,)),
    Gate(:cx, (1, 4)),
    Gate(:cx, (4, 2)),
    Gate(:cx, (2, 3)),
])

println("Example 1: chain of interactions")
show_mapping(initial_mapping(chain, chip, GreedyMapper()), chip)


# Example 2: interactions that cannot all fit
#
# Qubits 1, 2 and 3 all interact with each other, which would need a triangle.
# A line has no triangle, so whatever the layout, one of these gates lands on
# qubits that are not neighbours. GreedyMapper keeps the first gates adjacent
# and leaves the rest for a router.
triangle = Circuit(3, [
    Gate(:cx, (1, 2)),
    Gate(:cx, (2, 3)),
    Gate(:cx, (3, 1)),
])

println("\nExample 2: a triangle of interactions on a line")
show_mapping(initial_mapping(triangle, chip, GreedyMapper()), chip)
