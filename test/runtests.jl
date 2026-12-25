using QubitRouting
using Test

@testset "IdentityRouter" begin
    chip = line(4)

    good = Circuit(4, [Gate(:h, (1,)), Gate(:cx, (1, 2))])
    result = route(good, chip, IdentityRouter())
    @test result.swaps == 0
    @test result.initial == [1, 2, 3, 4]

    bad = Circuit(4, [Gate(:cx, (1, 4))])
    @test_throws ArgumentError route(bad, chip, IdentityRouter())
end
