function result = ntldBruteForceMinimum(edges)
% Enumerate every linear extension and return the minimum total distance.
n = size(edges,1);
assert(size(edges,2) == n && n >= 2 && n <= 8, ...
    'Brute-force validation supports square DAGs with 2 to 8 vertices.');
edges = logical(edges);
reach = transitiveEdges(edges);
assert(~any(diag(reach)), 'Adjacency matrix must represent a DAG.');
[from,to] = find(edges);
incomparable = triu(~reach & ~reach' & ~eye(n),1);
[pairI,pairJ] = find(incomparable);
permutations = perms(1:n);
minimum = Inf;
validExtensions = 0;
for row = 1:size(permutations,1)
    order = permutations(row,:);
    position = zeros(1,n);
    position(order) = 1:n;
    if all(position(from) < position(to))
        validExtensions = validExtensions + 1;
        value = sum(abs(position(pairI) - position(pairJ)));
        minimum = min(minimum,value);
    end
end
assert(validExtensions > 0, 'No linear extension was found.');
result = struct('minimumTLD',minimum, ...
    'validLinearExtensions',validExtensions);
end
