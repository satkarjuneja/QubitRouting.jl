using QubitRouting
using Test

@testset "IdentityMapper" begin
    chip = line(4)

    good = Circuit(4, [Gate(:h, (1,)), Gate(:cx, (1, 2))])
    result = initial_mapping(good, chip, IdentityMapper())
    @test result.swaps == 0
    @test result.initial == [1, 2, 3, 4]

    bad = Circuit(4, [Gate(:cx, (1, 4))])
    @test_throws ArgumentError initial_mapping(bad, chip, IdentityMapper())
end
