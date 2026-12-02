function fit = ntldFitModel(delta, moderator, stage, computeInference)
% Fit a shared-slope moderator model with stage-specific centering.
if nargin < 4
    computeInference = true;
end
delta = delta(:);
stage = stage(:);
moderator = double(moderator);
if isvector(moderator)
    moderator = moderator(:);
end
assert(size(moderator,1) == numel(stage) && numel(delta) == numel(stage), ...
    'Outcome, moderator, and stage lengths must agree.');
assert(isequal(unique(stage),[12;24]), 'Stages must be 12 and 24.');
assert(all(isfinite(moderator),'all'), 'Structural moderators must be finite.');

nPredictors = size(moderator,2);
groups = [12;24];
centered = NaN(size(moderator));
means = NaN(numel(groups),nPredictors);
for g = 1:numel(groups)
    in = stage == groups(g);
    assert(any(in), 'Both stage strata must be represented.');
    means(g,:) = mean(moderator(in,:),1);
    centered(in,:) = moderator(in,:) - means(g,:);
end
scales = sqrt(sum(centered.^2,1) ./ (sum(isfinite(centered),1)-2));
assert(all(isfinite(scales) & scales > 0), 'A moderator has zero or invalid scale.');
z = centered ./ scales;
X = [ones(numel(stage),1) z double(stage==24)];
valid = isfinite(delta) & all(isfinite(X),2);
y = delta(valid);
Xfit = X(valid,:);
n = numel(y);
p = size(Xfit,2);
fit = struct('n',n,'nPredictors',nPredictors,'groups',groups, ...
    'means',means,'scales',scales,'beta',[],'HC3_covariance',[], ...
    'HC3_SE',[],'HC3_CI',[],'HC3_p',[],'residual',[], ...
    'fitted',[],'leverage',[],'used',find(valid),'X',Xfit,'y',y, ...
    'rss',NaN,'r2',NaN,'adjustedR2',NaN,'conditionNumber',NaN, ...
    'df',n-p,'rank',0,'valid',false);
if n <= p
    return
end
[q,r] = qr(Xfit,0);
diagonal = abs(diag(r));
if isempty(diagonal) || max(diagonal) == 0
    return
end
tolerance = max(size(Xfit))*eps(max(diagonal));
fit.rank = nnz(diagonal > tolerance);
if fit.rank < p || range(y) == 0
    return
end
beta = r \ (q' * y);
fit.beta = beta;
fit.valid = true;
if ~computeInference
    return
end
influence = r \ q';
residual = y - Xfit * beta;
leverage = sum(q.^2,2);
if any(leverage >= 1-1e-10)
    fit.valid = false;
    return
end
rss = sum(residual.^2);
tss = sum((y-mean(y)).^2);
r2 = 1 - rss/tss;
adjustedR2 = 1 - (1-r2) * (n-1)/(n-p);
fit.residual = residual;
fit.fitted = Xfit * beta;
fit.leverage = leverage;
fit.rss = rss;
fit.r2 = r2;
fit.adjustedR2 = adjustedR2;
fit.conditionNumber = cond(Xfit);
adjustedResidual = residual ./ (1-leverage);
HC3covariance = influence * diag(adjustedResidual.^2) * influence';
HC3se = sqrt(diag(HC3covariance));
critical = tinv(.975,n-p);
fit.HC3_covariance = HC3covariance;
fit.HC3_SE = HC3se;
fit.HC3_CI = [beta-critical*HC3se beta+critical*HC3se];
fit.HC3_p = 2*tcdf(-abs(beta./HC3se),n-p);
end
