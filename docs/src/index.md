# QubitRouting.jl

Map the logical qubits of a quantum circuit onto the physical qubits of a chip,
then insert SWAPs so that every two-qubit gate acts on connected qubits.

## Quick start

```@example
using QubitRouting

chip = line(5)   # 1 — 2 — 3 — 4 — 5
circuit = Circuit(5, [Gate(:h, (1,)), Gate(:cx, (1, 5)), Gate(:cx, (1, 2))])

mapping = initial_mapping(circuit, chip, GreedyMapper())
result = route(mapping, chip, GreedyRouter())
result.swaps
```

See [Mappers and routers](@ref) for how the two steps work, and the [API](@ref) for every function and type.
