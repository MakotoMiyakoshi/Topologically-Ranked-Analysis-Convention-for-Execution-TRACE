function reach = transitiveEdges(edges)
% Compute transitive reachability independently of a particular traversal order.
reach = edges;
for stage = 1:size(reach, 1)
    reach = reach | (reach(:, stage) & reach(stage, :));
end
end
