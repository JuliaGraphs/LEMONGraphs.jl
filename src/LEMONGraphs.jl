module LEMONGraphs

import Graphs
import Graphs: Graph, Edge, vertices, edges, nv, ne

module Lib
  using CxxWrap
  import LEMON_jll
  @wrapmodule(LEMON_jll.get_liblemoncxxwrap_path)

  function __init__()
    @initcxx
  end

  id(n::ListGraphNodeIt) = id(convert(ListGraphNode, n))
  id(n::ListGraphEdgeIt) = id(convert(ListGraphEdge, n))
  id(n::ListDigraphNodeIt) = id(convert(ListDigraphNode, n))
  # not defined in the c++ wrapper
  #id(n::ListDigraphArcIt) = id(convert(ListDigraphArc, n))
end

function _listgraph_nodes(sourcegraph::Graph)
    g = Lib.ListGraph()
    ns = [Lib.addNode(g) for i in vertices(sourcegraph)]
    return g, ns
end

function toListGraph(sourcegraph::Graph)
    g, ns = _listgraph_nodes(sourcegraph)
    es = [Lib.addEdge(g,ns[src],ns[dst]) for (;src, dst) in edges(sourcegraph)]
    return (g,ns,es)
end

Lib.ListGraph(sourcegraph::Graph) = toListGraph(sourcegraph)[1]

function _weighted_edges(graph, weights::AbstractVector{<:Integer})
    length(weights) == ne(graph) || throw(DimensionMismatch("Expected one weight per edge"))
    return zip(edges(graph), weights)
end

function _weighted_edges(graph, weights::AbstractDict{<:Edge,<:Integer})
    return ((e, weights[e]) for e in edges(graph) if haskey(weights, e))
end

function _weightedperfectmatching(transform, graph, weights)
    g, ns = _listgraph_nodes(graph)
    mapedge = Lib.ListGraphEdgeMap{Cint}(g)
    for (e, w) in _weighted_edges(graph, weights)
        edge = Lib.addEdge(g, ns[e.src], ns[e.dst])
        Lib.set(mapedge, edge, transform(Cint(w)))
    end

    # LEMON borrows the graph and edge map. Only read mates after a successful run.
    GC.@preserve g mapedge begin
        mwpm = Lib.MaxWeightedPerfectMatchingListGraphInt(g, mapedge)
        Lib.run(mwpm) || throw(ArgumentError("No perfect matching exists for the eligible edges"))
        mate = [Lib.id(Lib.mate(mwpm, i)) + 1 for i in ns]
        return transform(Lib.matchingWeight(mwpm)), mate
    end
end

"""
    maxweightedperfectmatching(graph, weights)

Return `(weight, mate)` for a maximum-weight perfect matching, where `mate[i]` is
the vertex matched to vertex `i`. Supply one integer per edge in `edges(graph)`
order or a dictionary of integer weights keyed by edges. Edges missing from
the dictionary are excluded. If no perfect matching exists, throw `ArgumentError`.

LEMON uses 32-bit signed integer arithmetic, including for intermediate values.
"""
maxweightedperfectmatching(graph::Graph, weights) = _weightedperfectmatching(identity, graph, weights)

"""
    minweightedperfectmatching(graph, weights)

Find a minimum-weight perfect matching. The arguments, return values and
errors are the same as for [`maxweightedperfectmatching`](@ref).
"""
minweightedperfectmatching(graph::Graph, weights) = _weightedperfectmatching(-, graph, weights)

end
