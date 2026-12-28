using QubitRouting
using Test

@testset "IdentityMapper" begin
    chip = line(4)

    good = Circuit(4, [Gate(:h, (1,)), Gate(:cx, (1, 2))])
    result = initial_mapping(good, chip, IdentityMapper())
    @test result.initial == [1, 2, 3, 4]

    bad = Circuit(4, [Gate(:cx, (1, 4))])
    @test_throws ArgumentError initial_mapping(bad, chip, IdentityMapper())
end

@testset "GreedyMapper" begin
    chip = line(4)   # 1 — 2 — 3 — 4

    # cx 1 4 -> logical 1 and 4 go on the first free edge: 1 => 1, 4 => 2
    # cx 4 2 -> logical 2 goes next to 4:                   2 => 3
    # cx 2 3 -> logical 3 goes next to 2:                   3 => 4
    circ = Circuit(4, [Gate(:cx, (1, 4)), Gate(:cx, (4, 2)), Gate(:cx, (2, 3))])
    result = initial_mapping(circ, chip, GreedyMapper())

    @test result.initial == [1, 3, 4, 2]

    # the gates now use physical qubits, and all of them are neighbours
    @test result.circuit.gates[1].qubit_ids == [1, 2]
    @test result.circuit.gates[2].qubit_ids == [2, 3]
    @test result.circuit.gates[3].qubit_ids == [3, 4]
end

@testset "GreedyRouter" begin
    chip = line(5)

    # start from the identity layout so that cx 1 5 is far apart
    circ = Circuit(5, [Gate(:h, (1,)), Gate(:cx, (1, 5)), Gate(:cx, (1, 2)), Gate(:x, (5,))])
    mapping = RoutingMap(circ, [1, 2, 3, 4, 5], [1, 2, 3, 4, 5])

    result = route(mapping, chip, GreedyRouter())

    @test result.initial == [1, 2, 3, 4, 5]
    @test result.swaps == 5
    @test result.final == [2, 1, 3, 4, 5]

    # the routed circuit, gate by gate
    gates = [(g.name, g.qubit_ids) for g in result.circuit.gates]
    @test gates == [
        (:h,    [1]),
        (:swap, [1, 2]),   # move logical 1 towards 5
        (:swap, [2, 3]),
        (:swap, [3, 4]),
        (:cx,   [4, 5]),   # cx 1 5
        (:swap, [4, 3]),   # move logical 1 back towards 2
        (:swap, [3, 2]),
        (:cx,   [2, 1]),   # cx 1 2
        (:x,    [5]),      # x 5, logical 5 never moved
    ]
end
