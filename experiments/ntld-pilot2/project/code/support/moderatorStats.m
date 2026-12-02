function fit = moderatorStats(delta, moderator, stage, extra, permutationCount, seed)
% Fit the paired moderator model with HC3 and stratified residual permutation.
group = unique(stage);
assert(isequal(group(:),[12;24]));
z = moderator;
for s = group(:)'
    in = stage == s;
    z(in) = z(in) - mean(z(in),'omitnan');
end
scale = sqrt(sum(z.^2,'omitnan')/(nnz(isfinite(z))-2));
z = z/scale;
x = [ones(numel(stage),1) z double(stage==24) extra];
valid = isfinite(delta) & all(isfinite(x),2);
fit = struct('n',nnz(valid),'moderator_scale',scale,'beta',[],'HC3_SE',[],'HC3_CI',[], ...
    'HC3_p',[],'OLS_SE',[],'OLS_CI',[],'OLS_p',[],'permutation_p',NaN, ...
    'used',find(valid),'residual',[],'diagnostics',[],'condition_number',NaN);
y = delta(valid);
x = x(valid,:);
s = stage(valid);
df = size(x,1)-size(x,2);
if df < 1 || rank(x)<size(x,2) || range(y)==0
    return
end
[q,r] = qr(x,0);
b = r\(q'*y);
invDesign = r\q';
e = y-x*b;
h = sum(q.^2,2);
if any(h>=1-1e-10)
    return
end
mse = sum(e.^2)/df;
hc3 = sqrt(sum((invDesign .* (e./(1-h))').^2,2));
ols = sqrt(mse*sum(invDesign.^2,2));
quantile = tinv(.975,df);
fit.beta = b;
fit.HC3_SE = hc3;
fit.HC3_CI = b + hc3*[-quantile quantile];
fit.HC3_p = 2*tcdf(-abs(b./hc3),df);
fit.OLS_SE = ols;
fit.OLS_CI = b + ols*[-quantile quantile];
fit.OLS_p = 2*tcdf(-abs(b./ols),df);
fit.residual = e;
fit.condition_number = cond(x);
cook = (e.^2 .* h) ./ (size(x,2)*mse*(1-h).^2);
deletedSlopes = b(2)-invDesign(2,:)'.*e./(1-h);
fit.diagnostics = [h cook deletedSlopes];
if permutationCount <= 0
    return
end
prior = rng;
restore = onCleanup(@() rng(prior));
rng(seed,'twister');
reduced = x(:,[1 3:end]);
nullFit = reduced*(reduced\y);
nullResidual = y-nullFit;
reference = abs(b(2)/hc3(2));
exceed = 0;
for draw = 1:permutationCount
    order = (1:numel(y))';
    for stratum = group(:)'
        j = find(s==stratum);
        order(j) = j(randperm(numel(j)));
    end
    yp = nullFit + nullResidual(order);
    bp = invDesign*yp;
    ep = yp-x*bp;
    se = norm(invDesign(2,:)'.*ep./(1-h));
    exceed = exceed + (abs(bp(2)/se) >= reference);
end
fit.permutation_p = (1+exceed)/(1+permutationCount);
end
