function result = ntldMetrics(edges)
% Compute normalized total linear discrepancy using net-height ordering.
assert(ismatrix(edges) && size(edges,1) == size(edges,2) && ~isempty(edges), ...
    'Adjacency matrix must be nonempty and square.');
edges = logical(edges);
n = size(edges,1);
assert(~any(diag(edges)), 'Self-loops are not permitted.');
reach = transitiveEdges(edges);
assert(~any(diag(reach)), 'Adjacency matrix must represent a DAG.');

% The source convention uses edges(i,j)=1 when i precedes j.
downsetSize = sum(reach,1)';
upsetSize = sum(reach,2);
netHeight = downsetSize - upsetSize;
orderingTable = sortrows([netHeight (1:n)'], [1 2]);
linearOrder = orderingTable(:,2)';
position = zeros(1,n);
position(linearOrder) = 1:n;

incomparable = triu(~reach & ~reach' & ~eye(n),1);
[pairI,pairJ] = find(incomparable);
pairDistance = abs(position(pairI) - position(pairJ));
incomparablePairs = numel(pairDistance);
allPairs = nchoosek(n,2);
assert(allPairs > 0, 'At least two vertices are required.');
incomparability = incomparablePairs / allPairs;
tld = sum(pairDistance);
normalizationMaximum = nchoosek(n+1,3);
ntld = tld / normalizationMaximum;
if incomparablePairs > 0
    meanDistance = mean(pairDistance);
    separationFactor = 3 * meanDistance / (n+1);
    assert(abs(ntld - incomparability * separationFactor) <= ...
        1e-12 * max(1,abs(ntld)), 'NTLD factorization failed.');
else
    meanDistance = NaN;
    separationFactor = NaN;
end

% Equal net heights may be ordered either way; reversing every tie must leave TLD unchanged.
reverseTable = sortrows([netHeight -(1:n)'], [1 2]);
reversePosition = zeros(1,n);
reversePosition(-reverseTable(:,2)') = 1:n;
tldReverseTieBreak = sum(abs(reversePosition(pairI) - reversePosition(pairJ)));
% Over all pairs the distances sum to nchoosek(N+1,3); comparable pairs sum to position*netHeight.
tldIdentity = normalizationMaximum - sum(position(:) .* netHeight(:));

[~,~,tieGroup] = unique(netHeight);
tieCounts = accumarray(tieGroup,1);
result = struct();
result.n = n;
result.reach = reach;
result.downsetSize = downsetSize;
result.upsetSize = upsetSize;
result.netHeight = netHeight;
result.linearOrder = linearOrder;
result.position = position;
result.incomparablePairs = incomparablePairs;
result.incomparability = incomparability;
result.pairDistance = pairDistance;
result.tld = tld;
result.tldReverseTieBreak = tldReverseTieBreak;
result.tldIdentity = tldIdentity;
result.normalizationMaximum = normalizationMaximum;
result.ntld = ntld;
result.meanDistance = meanDistance;
result.separationFactor = separationFactor;
result.netHeightTieGroups = nnz(tieCounts > 1);
result.maximumTieSize = max(tieCounts);
end
