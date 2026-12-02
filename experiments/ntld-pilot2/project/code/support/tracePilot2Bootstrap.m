function [draws, summaries, grid] = tracePilot2Bootstrap(y, metric, stage, sample, fit, interaction, name)
% Refit the model using within-stratum sufficient statistics in each DAG resample.
n = size(sample{1},2);
stages = [12 24];
centers = NaN(n,2);
allSS = NaN(n,2);
xSS = allSS;
xy = allSS;
ySS = allSS;
meanX = allSS;
meanY = allSS;
observed = allSS;
support = NaN(2,2);
for g = 1:2
    x = metric(sample{g});
    response = y(sample{g});
    centers(:,g) = mean(x,1)';
    allSS(:,g) = sum((x-centers(:,g)').^2,1)';
    valid = isfinite(response);
    x(~valid) = NaN;
    meanX(:,g) = mean(x,1,'omitnan')';
    meanY(:,g) = mean(response,1,'omitnan')';
    x0 = x-meanX(:,g)';
    y0 = response-meanY(:,g)';
    xSS(:,g) = sum(x0.^2,1,'omitnan')';
    xy(:,g) = sum(x0.*y0,1,'omitnan')';
    ySS(:,g) = sum(y0.^2,1,'omitnan')';
    observed(:,g) = sum(valid,1)';
    original = metric(stage==stages(g) & isfinite(y));
    support(g,:) = [min(original) max(original)];
end
scale = sqrt(sum(allSS,2)/(numel(stage)-2));
minimumSS = eps(max(abs(metric)))^2*numel(stage)*16;
rankDeficient = any(observed==0,2) | scale==0 | sum(xSS,2)<=minimumSS;
if interaction
    rankDeficient = rankDeficient | any(xSS<=minimumSS,2);
    slope = xy./xSS;
else
    slope = repmat(sum(xy,2)./sum(xSS,2),1,2);
end
invalid = ~rankDeficient & (sum(observed,2)<=3+interaction | ...
    (sum(ySS,2)==0 & meanY(:,1)==meanY(:,2)) | any(~isfinite(slope),2));
validFit = ~(rankDeficient | invalid);
slope(~validFit,:) = NaN;
intercept = meanY+slope.*(centers-meanX);
standardizedSlope = slope.*scale;
beta = [intercept(:,1) standardizedSlope(:,1) intercept(:,2)-intercept(:,1)];
if interaction
    beta(:,4) = standardizedSlope(:,2)-standardizedSlope(:,1);
end
crossing = centers-intercept./slope;
crossing(~isfinite(crossing)) = NaN;
draws = struct('beta',beta,'scale',scale,'centers',centers,'centeredIntercept',intercept, ...
    'rawSlope',slope,'standardizedSlope',standardizedSlope,'crossing',crossing, ...
    'rankDeficient',rankDeficient,'otherInvalid',invalid,'validFit',validFit,'observed',observed);
point = tracePilot2Lines(fit,metric,stage,interaction);
summaries = table;
grid = table;
assert(any(validFit),'No valid bootstrap fit for %s.',name);
for g = 1:2
    finite = isfinite(crossing(:,g));
    within = finite & crossing(:,g)>=support(g,1) & crossing(:,g)<=support(g,2);
    crossCI = [NaN NaN NaN];
    if any(finite)
        crossCI = prctile(crossing(finite,g),[2.5 50 97.5]);
    end
    slopeCI = prctile(standardizedSlope(validFit,g),[2.5 50 97.5]);
    root = point.crossing(g);
    rootPosition = "inside";
    if ~isfinite(root), rootPosition = "undefined"; end
    if root<support(g,1), rootPosition = "below"; end
    if root>support(g,2), rootPosition = "above"; end
    entry = table(name,stages(g),nnz(stage==stages(g) & isfinite(y)),support(g,1),support(g,2), ...
        root,rootPosition,crossCI(1),crossCI(2),crossCI(3),n,nnz(validFit),nnz(rankDeficient), ...
        nnz(invalid),nnz(finite),nnz(within),100*nnz(finite)/n,100*nnz(within)/n, ...
        100*nnz(within)/max(1,nnz(finite)),point.standardizedSlope(g),point.rawSlope(g), ...
        slopeCI(1),slopeCI(2),slopeCI(3),100*nnz(slope(:,g)>0)/nnz(validFit), ...
        'VariableNames',{'model','stages','n','support_min','support_max','crossover','point_location', ...
        'crossover_lower','crossover_median','crossover_upper','replicates','valid_fits', ...
        'rank_deficient','other_invalid','finite_crossovers','in_support','finite_pct_all', ...
        'in_support_pct_all','in_support_pct_finite','standardized_slope','raw_slope', ...
        'slope_lower','slope_median','slope_upper','positive_slope_pct_valid'});
    summaries = [summaries;entry]; %#ok<AGROW>
    x = linspace(support(g,1),support(g,2),101)';
    fitted = point.centeredIntercept(g)+point.rawSlope(g)*(x-point.centers(g));
    predicted = intercept(validFit,g)+slope(validFit,g).*(x'-centers(validFit,g));
    ci = prctile(predicted,[2.5 97.5],1)';
    region = repmat("uncertain",numel(x),1);
    region(ci(:,2)<0) = "TRACE savings";
    region(ci(:,1)>0) = "Conventional savings";
    entry = table(repmat(name,numel(x),1),repmat(stages(g),numel(x),1),x,fitted,ci(:,1),ci(:,2),region, ...
        'VariableNames',{'model','stages','distance','fitted','lower95','upper95','region'});
    grid = [grid;entry]; %#ok<AGROW>
end
end
