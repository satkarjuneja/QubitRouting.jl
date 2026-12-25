using Documenter
using QubitRouting

makedocs(
    sitename = "QubitRouting.jl",
    modules = [QubitRouting],
    pages = ["Home" => "index.md"],
    warnonly = [:missing_docs],   # most names have no docstrings yet
)

# only does anything on GitHub Actions; skipped when building locally
deploydocs(
    repo = "github.com/satkarjuneja/QubitRouting.jl.git",
    devbranch = "main",
)
