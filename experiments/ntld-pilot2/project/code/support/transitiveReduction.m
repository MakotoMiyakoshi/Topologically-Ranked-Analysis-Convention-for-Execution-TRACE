function reduced = transitiveReduction(edges)
% Transitive reduction of a DAG adjacency matrix (edges(i,j) = true when i precedes j).
% An edge i->j is redundant exactly when some k satisfies reach(i,k) and reach(k,j), i.e. when j is
% also reachable from i through a path of length at least two. For a DAG the result is unique.
assert(ismatrix(edges) && size(edges,1) == size(edges,2), 'Adjacency matrix must be square.');
edges = logical(edges);
reach = transitiveEdges(edges);
assert(~any(diag(reach)), 'Adjacency matrix must represent a DAG.');
longPath = (double(reach) * double(reach)) > 0;
reduced = edges & ~longPath;
end
