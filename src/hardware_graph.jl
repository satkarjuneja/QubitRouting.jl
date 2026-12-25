struct Hardware_Graph
    graph::SimpleGraph{Int}
end

line(n) = Hardware_Graph(path_graph(n))
