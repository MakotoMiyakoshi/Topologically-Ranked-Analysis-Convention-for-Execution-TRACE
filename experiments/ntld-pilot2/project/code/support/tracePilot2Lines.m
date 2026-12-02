function lines = tracePilot2Lines(fit, metric, stage, interaction)
% Express fitted lines in raw structural units and compute their zero crossings.
centers = [mean(metric(stage==12),'omitnan'),mean(metric(stage==24),'omitnan')];
intercepts = [fit.beta(1),fit.beta(1)+fit.beta(3)];
slope = repmat(fit.beta(2),1,2);
if interaction
    slope(2) = slope(2)+fit.beta(4);
end
rawSlope = slope/fit.moderator_scale;
crossing = centers-intercepts./rawSlope;
crossing(~isfinite(crossing)) = NaN;
lines = struct('centers',centers,'centeredIntercept',intercepts,'standardizedSlope',slope, ...
    'rawSlope',rawSlope,'crossing',crossing);
end
