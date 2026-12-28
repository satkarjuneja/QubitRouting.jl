using Documenter
using QubitRouting

makedocs(
    sitename = "QubitRouting.jl",
    modules = [QubitRouting],
    pages = [
        "Home" => "index.md",
        "Mappers and routers" => "usage.md",
        "API" => "api.md",
    ],
)

# only does anything on GitHub Actions; skipped when building locally
deploydocs(
    repo = "github.com/satkarjuneja/QubitRouting.jl.git",
    devbranch = "main",
)
