struct HardwareGraph
    graph::SimpleGraph{Int}
end

line(n) = HardwareGraph(path_graph(n))
