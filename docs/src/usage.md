# Mappers and routers

A circuit is written for *logical* qubits that can all interact with each other.
A chip has *physical* qubits, and a two-qubit gate only works on qubits that are
connected. Getting from one to the other takes two steps:

1. **Mapping**: choose which physical qubit each logical qubit starts on.
2. **Routing**: insert SWAPs whenever a gate's qubits are not neighbours.

```@example usage
using QubitRouting

chip = line(4)   # 1 — 2 — 3 — 4
nothing # hide
```

## Mapping

[`initial_mapping`](@ref) takes a circuit, a chip and a mapper, and returns a
[`RoutingMap`](@ref): the circuit rewritten on physical qubits, and the layout
`initial[logical] = physical`.

### IdentityMapper

[`IdentityMapper`](@ref) puts logical qubit `i` on physical qubit `i`. It only
accepts circuits whose two-qubit gates already sit on neighbours.

```@example usage
circuit = Circuit(4, [Gate(:h, (1,)), Gate(:cx, (1, 2)), Gate(:cx, (2, 3))])

mapping = initial_mapping(circuit, chip, IdentityMapper())
show_mapping(mapping, chip)
```

### GreedyMapper

[`GreedyMapper`](@ref) goes through the gates in order and places each new
qubit next to the qubit it first interacts with.

```@example usage
circuit = Circuit(4, [Gate(:cx, (1, 4)), Gate(:cx, (4, 2)), Gate(:cx, (2, 3))])

mapping = initial_mapping(circuit, chip, GreedyMapper())
show_mapping(mapping, chip)
```

Not every circuit fits the chip. Here qubits 1, 2 and 3 all interact, which a
line cannot provide, so one gate is left for the router:

```@example usage
triangle = Circuit(3, [Gate(:cx, (1, 2)), Gate(:cx, (2, 3)), Gate(:cx, (3, 1))])

mapping = initial_mapping(triangle, chip, GreedyMapper())
show_mapping(mapping, chip)
```

## Routing

[`route`](@ref) takes the `RoutingMap` from a mapper, the chip and a router, and
returns a [`RoutingResult`](@ref): the routed circuit, the layouts before and
after routing, and the number of SWAPs added.

### GreedyRouter

[`GreedyRouter`](@ref) handles one gate at a time. When the two qubits are not
neighbours, it swaps the first one along the shortest path until it is next to
the second. Qubits stay where the SWAPs leave them.

```@example usage
result = route(mapping, chip, GreedyRouter())

for g in result.circuit.gates
    println(g.name, " ", g.qubit_ids)
end
println("swaps: ", result.swaps)
println("initial layout: ", result.initial)
println("final layout:   ", result.final)
```
