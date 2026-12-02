% Render the reproduction figure set for the TRACE Pilot 2 NTLD analysis (annotative stage of p1220).
% Reads p0100 (the actual experimental DAGs) and p1220 products; writes only p1221_reproduction_figures.
% Presentation and verification only: every plotted estimate comes from p1220 and is cross-checked
% here; the transitive-reduction check recomputes reachability and NTLD for all 30 main DAGs.
codeDir = fileparts(mfilename('fullpath'));
[root, codeName] = fileparts(codeDir);
assert(strcmp(codeName,'code'), 'Not in <project>/code/: %s', codeDir);
addpath(fullfile(codeDir,'support'));

% Ranked input paths are literal by TRACE Rulebook D4.
designDir = fullfile(root,'p0100_design');
ntldDir = fullfile(root,'p1220_ntld_structural_analysis');
outDir = fullfile(root,'p1221_reproduction_figures');

inputs = struct( ...
    'design',fullfile(designDir,'design.mat'), ...
    'selectedFeatures',fullfile(designDir,'selected_features.csv'), ...
    'classification',fullfile(ntldDir,'failure_aware_classification.csv'), ...
    'ntldValues',fullfile(ntldDir,'ntld_values.csv'), ...
    'grid',fullfile(ntldDir,'prediction_grid.csv'), ...
    'legacyGrid',fullfile(ntldDir,'legacy_n29','prediction_grid.csv'), ...
    'crossovers',fullfile(ntldDir,'crossover_estimates.csv'), ...
    'bootstrap',fullfile(ntldDir,'bootstrap_draws.mat'), ...
    'modelResults',fullfile(ntldDir,'model_results.json'));
inputPaths = string(struct2cell(inputs));
assert(all(isfile(inputPaths)), 'A p0100 or p1220 product is missing; run p1220 first.');
inputLabels = replace(extractAfter(inputPaths,strlength(string(root))+1),filesep,"/");
inputHashes = strings(numel(inputPaths),1);
for k = 1:numel(inputPaths)
    inputHashes(k) = string(fileSHA256(char(inputPaths(k))));
end

% The stage owns its output directory and removes its prior products (Rulebook O2).
ownershipName = '.p1221_stage_owned';
if isfolder(outDir)
    assert(isfile(fullfile(outDir,ownershipName)), ...
        'The p1221 output directory exists without its ownership marker. Stop for inspection.');
    [ok,message] = rmdir(outDir,'s');
    assert(ok,'%s',message);
end
[ok,message] = mkdir(outDir);
assert(ok,'%s',message);
writeText(fullfile(outDir,ownershipName),'Owned by p1221_reproduction_figures.m.');

% Load products.
designData = load(inputs.design,'selectedDAGs');
features = readtable(inputs.selectedFeatures,'TextType','string');
classification = readtable(inputs.classification,'TextType','string');
ntldTable = readtable(inputs.ntldValues,'TextType','string');
grid = readtable(inputs.grid,'TextType','string');
legacyGrid = readtable(inputs.legacyGrid,'TextType','string');
crossovers = readtable(inputs.crossovers,'TextType','string');
boot = load(inputs.bootstrap,'bootCrossing','moderatorLabels','variantLabels','bootstrapReplicates');
modelResults = jsondecode(fileread(inputs.modelResults));

stageValues = [12 24];
stage = double(classification.stages);
delta = double(classification.raw_delta);
originalDelta = double(classification.original_raw_delta);
incomparability = double(classification.incomparability);
ntld = double(classification.ntld);
assert(height(classification) == 30 && isequal(double(classification.dag),(1:30)') && all(isfinite(delta)), ...
    'Expected the 30 complete primary pairs from p1220.');
assert(isequal(find(~isfinite(originalDelta)),8), 'The historical set must miss only DAG 8.');
assert(isequal(double(ntldTable.dag),(1:30)') && max(abs(double(ntldTable.ntld)-ntld)) == 0, ...
    'p1220 NTLD values disagree between products.');
dag8 = 8;

stageColors = [0.13 0.36 0.66; 0.84 0.42 0.09];
ink = [0.15 0.15 0.15];
gray = [0.55 0.55 0.55];
inventory = struct('file',{},'topic',{},'sources',{},'minimumFontPt',{},'minimumLocalAnnotationFontPt',{});

%% Figure 1: paired token differences.
traceFailed = classification.performance_class == "TRACE unsuccessful, Conventional successful";
order = zeros(30,1);
xPosition = zeros(30,1);
for s = 1:2
    members = find(stage == stageValues(s));
    [~,sorted] = sort(delta(members));
    order((s-1)*15 + (1:15)) = members(sorted);
    xPosition((s-1)*15 + (1:15)) = (s-1)*16 + (1:15);
end
groupNames = ["12-stage";"24-stage";"All DAGs";"All, historical"];
groupData = {delta(stage == 12); delta(stage == 24); delta; originalDelta(isfinite(originalDelta))};
groupMean = NaN(4,1);
groupHalf = NaN(4,1);
groupN = NaN(4,1);
for g = 1:4
    values = groupData{g};
    groupN(g) = numel(values);
    groupMean(g) = mean(values);
    groupHalf(g) = tinv(0.975,groupN(g)-1)*std(values)/sqrt(groupN(g));
end
assert(abs(groupMean(3)-modelResults.pairedMean.meanDifference) < 1e-9 && ...
    max(abs(groupMean(3)+[-1 1]*groupHalf(3)-reshape(modelResults.pairedMean.differenceCI,1,[]))) < 1e-9, ...
    'The paired mean disagrees with p1220.');
figure1 = figure('Visible','off','Color','w','Units','inches','Position',[0.5 0.5 11 8.5]);
layout = tiledlayout(figure1,1,3,'TileSpacing','compact','Padding','compact');
ax = nexttile(layout,[1 2]);
hold(ax,'on');
yline(ax,0,':','Color',ink,'LineWidth',1);
handles = gobjects(5,1);
for k = 1:30
    d = order(k);
    color = stageColors(1+(stage(d) == 24),:);
    plot(ax,[xPosition(k) xPosition(k)],[0 delta(d)],'-','Color',color,'LineWidth',1.6);
    if traceFailed(d)
        plot(ax,xPosition(k),delta(d),'s','MarkerSize',8,'MarkerFaceColor','w', ...
            'MarkerEdgeColor',color,'LineWidth',1.5);
    else
        handles(1+(stage(d) == 24)) = plot(ax,xPosition(k),delta(d),'o','MarkerSize',7, ...
            'MarkerFaceColor',color,'MarkerEdgeColor','w');
    end
    if d == dag8
        handles(4) = plot(ax,xPosition(k),delta(d),'ko','MarkerSize',13,'LineWidth',1.4);
    end
end
yLimits = [min(delta) max(delta)] + [-0.10 0.14]*range(delta);
for s = 1:2
    text(ax,(s-1)*16+8,yLimits(2),sprintf('%d-stage DAGs (n = 15)',stageValues(s)),'FontSize',11, ...
        'HorizontalAlignment','center','VerticalAlignment','top','Color',stageColors(s,:));
end
xline(ax,16,'-','Color',gray,'LineWidth',0.8);
xticks(ax,xPosition);
xticklabels(ax,string(order));
xlim(ax,[0 32]);
ylim(ax,yLimits);
xlabel(ax,'DAG number (sorted by paired difference within stage)','FontSize',11);
ylabel(ax,'Raw input tokens, TRACE - Conventional (negative favors TRACE)','FontSize',11);
title(ax,'Per-DAG paired difference, Task A (primary n = 30)','FontSize',12,'FontWeight','normal');
styleAxes(ax,ink);
handles(3) = plot(ax,NaN,NaN,'s','MarkerSize',8,'MarkerFaceColor','w','MarkerEdgeColor',[0.35 0.35 0.35], ...
    'LineWidth',1.5);
handles(5) = plot(ax,NaN,NaN,'-','Color',gray,'LineWidth',1.6);
legend(ax,handles,{'12-stage, both strict success','24-stage, both strict success', ...
    'TRACE strict failure (DAGs 13, 20)','DAG 8: rescue replacement pair (launches 131/132)', ...
    'Stem: difference from zero'},'Location','southoutside','NumColumns',2,'FontSize',10,'Box','off');
ax = nexttile(layout);
hold(ax,'on');
yline(ax,0,':','Color',ink,'LineWidth',1);
groupColors = [stageColors; ink; gray];
for g = 1:4
    errorbar(ax,g,groupMean(g),groupHalf(g),'o','Color',groupColors(g,:),'MarkerFaceColor',groupColors(g,:), ...
        'MarkerSize',8,'LineWidth',1.6,'CapSize',10);
    text(ax,g+0.18,groupMean(g),sprintf('%.0f',groupMean(g)),'FontSize',10,'Color',ink, ...
        'VerticalAlignment','middle');
end
xticks(ax,1:4);
xticklabels(ax,groupNames + " (n = " + string(groupN) + ")");
xtickangle(ax,30);
xlim(ax,[0.4 4.8]);
ylim(ax,yLimits);
ylabel(ax,'Mean paired difference with 95% t interval (tokens)','FontSize',11);
title(ax,'Mean paired difference','FontSize',12,'FontWeight','normal');
styleAxes(ax,ink);
title(layout,'Paired Task A token differences by DAG (TRACE - Conventional raw input tokens)','FontSize',15);
subtitle(layout,{sprintf('Primary set: 30 complete pairs. Overall mean %.1f tokens (95%% CI %.1f to %.1f): an average saving is not established.', ...
    groupMean(3),groupMean(3)-groupHalf(3),groupMean(3)+groupHalf(3)), ...
    'Right panel: stage-specific and overall means; the historical n = 29 set (DAG 8 missing) is shown in gray for comparison.'},'FontSize',10);
[mainFont,localFont] = exportLetter(figure1,fullfile(outDir,'figure1_paired_token_differences.png'));
close(figure1);
inventory(end+1) = struct('file','figure1_paired_token_differences.png', ...
    'topic','Paired token differences', ...
    'sources','p1220 failure_aware_classification.csv (raw_delta, original_raw_delta), model_results.json (pairedMean)', ...
    'minimumFontPt',mainFont,'minimumLocalAnnotationFontPt',localFont);

%% Figure 2: incomparability regression (primary n = 30), drawn as in p1220 Figure 1.
crossRows = crossovers(crossovers.model == "primary" & crossovers.moderator == "incomparability",:);
primaryGrid = grid(grid.model == "primary" & grid.moderator == "incomparability",:);
historyGrid = legacyGrid(legacyGrid.model == "primary" & legacyGrid.moderator == "incomparability",:);
assert(height(crossRows) == 2 && height(primaryGrid) == 202 && height(historyGrid) == 202, ...
    'Incomparability prediction grid or crossover rows are missing.');
figure2 = figure('Visible','off','Color','w','Units','inches','Position',[0.5 0.5 11 8.5]);
layout = tiledlayout(figure2,1,2,'TileSpacing','compact','Padding','compact');
yValues = [delta; primaryGrid.prediction_lower95; primaryGrid.prediction_upper95];
yLimits = [min(yValues) max(yValues)] + [-0.08 0.12]*range(yValues);
xLimits = [min(incomparability) max(incomparability)] + [-0.05 0.05]*range(incomparability);
for s = 1:2
    ax = nexttile(layout);
    hold(ax,'on');
    block = primaryGrid(primaryGrid.stages == stageValues(s),:);
    history = historyGrid(historyGrid.stages == stageValues(s),:);
    crossingRow = crossRows(crossRows.stages == stageValues(s),:);
    fill(ax,[block.moderator_value; flipud(block.moderator_value)], ...
        [block.hc3_mean_lower95; flipud(block.hc3_mean_upper95)],stageColors(s,:), ...
        'FaceAlpha',0.18,'EdgeColor','none');
    plot(ax,block.moderator_value,block.prediction_lower95,'--','Color',stageColors(s,:),'LineWidth',1.1);
    plot(ax,block.moderator_value,block.prediction_upper95,'--','Color',stageColors(s,:),'LineWidth',1.1);
    plot(ax,block.moderator_value,block.fitted,'-','Color',stageColors(s,:),'LineWidth',2.6);
    plot(ax,history.moderator_value,history.fitted,'-.','Color',[0.12 0.12 0.12],'LineWidth',1.2);
    use = stage == stageValues(s);
    scatter(ax,incomparability(use),delta(use),46,stageColors(s,:),'filled','MarkerEdgeColor','w','LineWidth',0.5);
    if stage(dag8) == stageValues(s)
        scatter(ax,incomparability(dag8),delta(dag8),150,'k','o','LineWidth',1.5);
        labelPoint = [incomparability(dag8)-0.03, delta(dag8)+0.12*range(yLimits)];
        plot(ax,[incomparability(dag8) labelPoint(1)],[delta(dag8) labelPoint(2)],'-','Color',ink,'LineWidth',0.6);
        text(ax,labelPoint(1),labelPoint(2),'DAG 8 (rescue pair) ','FontSize',10,'Color',ink, ...
            'HorizontalAlignment','right','VerticalAlignment','bottom');
    end
    yline(ax,0,':','Color',ink,'LineWidth',1);
    xline(ax,[crossingRow.support_min crossingRow.support_max],'-','Color',gray,'LineWidth',0.8);
    plot(ax,crossingRow.crossover,0,'kd','MarkerFaceColor','k','MarkerSize',7);
    text(ax,0.98,0.03,sprintf(['Observed support: %.3f-%.3f\nPoint zero crossing: %.3f\n' ...
        'Bootstrap 95%% interval: %.3f to %.3f'],crossingRow.support_min,crossingRow.support_max, ...
        crossingRow.crossover,crossingRow.crossover_lower,crossingRow.crossover_upper), ...
        'Units','normalized','FontSize',10,'Color',ink,'HorizontalAlignment','right', ...
        'VerticalAlignment','bottom','BackgroundColor','w','Margin',2);
    title(ax,sprintf('%d-stage DAGs (%d complete pairs)',stageValues(s),nnz(use)),'FontSize',12,'FontWeight','normal');
    xlabel(ax,'Incomparability fraction','FontSize',11);
    xlim(ax,xLimits);
    ylim(ax,yLimits);
    styleAxes(ax,ink);
end
legendGray = [0.35 0.35 0.35];
legendHandles = [plot(ax,NaN,NaN,'-','Color',legendGray,'LineWidth',2); ...
    patch(ax,NaN,NaN,legendGray,'FaceAlpha',0.18,'EdgeColor','none'); ...
    plot(ax,NaN,NaN,'--','Color',legendGray,'LineWidth',1.1); ...
    scatter(ax,NaN,NaN,46,legendGray,'filled'); ...
    scatter(ax,NaN,NaN,150,'k','o','LineWidth',1.5); ...
    plot(ax,NaN,NaN,'-.','Color',[0.12 0.12 0.12],'LineWidth',1.3); ...
    plot(ax,NaN,NaN,'kd','MarkerFaceColor','k','MarkerSize',7)];
title(layout,'Primary incomparability model (n = 30): Task A raw input tokens, TRACE - Conventional','FontSize',15);
subtitle(layout,{'Shaded band: pointwise 95% HC3 confidence interval for the conditional mean (not a prediction interval).', ...
    'Dashed lines: approximate 95% prediction interval for a new DAG. Gray verticals bound the observed support; fits are drawn only inside it.'}, ...
    'FontSize',10);
ylabel(layout,'Raw input tokens, TRACE - Conventional (negative favors TRACE)','FontSize',11);
legendObject = legend(legendHandles,{'Fitted conditional mean (primary, n = 30)','Pointwise 95% HC3 CI (mean)', ...
    'Approximate 95% prediction interval','Observed DAG pair (n = 30)', ...
    'DAG 8: rescue replacement pair (launches 131/132)','Historical n = 29 fitted mean', ...
    'Point zero crossing (n = 30)'},'NumColumns',3,'FontSize',10,'Box','off');
legendObject.Layout.Tile = 'south';
[mainFont,localFont] = exportLetter(figure2,fullfile(outDir,'figure2_incomparability_regression.png'));
close(figure2);
inventory(end+1) = struct('file','figure2_incomparability_regression.png', ...
    'topic','Incomparability regression', ...
    'sources','p1220 prediction_grid.csv, legacy_n29/prediction_grid.csv, crossover_estimates.csv, failure_aware_classification.csv', ...
    'minimumFontPt',mainFont,'minimumLocalAnnotationFontPt',localFont);

%% Figure 5: crossover uncertainty by DAG size (bootstrap distributions and all analysis sets).
moderatorNames = ["incomparability","ntld"];
moderatorShort = ["Incomparability","NTLD"];
moderatorAxis = ["Incomparability fraction","NTLD"];
variantNames = ["primary","common_support","joint_success","joint_common_support"];
variantTitles = ["Primary","Common support","Joint success","Joint + common"];
assert(isequal(string(boot.moderatorLabels(:))',moderatorNames) && isequal(string(boot.variantLabels(:))',variantNames), ...
    'Unexpected bootstrap labels.');
binEdges = -0.5:0.025:2.0;
figure5 = figure('Visible','off','Color','w','Units','inches','Position',[0.5 0.5 11 8.5]);
layout = tiledlayout(figure5,2,2,'TileSpacing','compact','Padding','compact');
stageHandles = gobjects(2,1);
for m = 1:2
    ax = nexttile(layout,m);
    hold(ax,'on');
    outsideText = strings(2,1);
    for s = 1:2
        values = boot.bootCrossing(:,s,1,m);
        values = values(isfinite(values));
        row = crossovers(crossovers.model == "primary" & crossovers.moderator == moderatorNames(m) & ...
            crossovers.stages == stageValues(s),:);
        percentiles = prctile(values,[2.5 97.5]);
        assert(max(abs(percentiles - [row.crossover_lower row.crossover_upper])) < 1e-12, ...
            'Bootstrap crossings disagree with p1220 crossover_estimates.csv.');
        counts = histcounts(values,binEdges);
        stageHandles(s) = histogram(ax,'BinEdges',binEdges,'BinCounts',100*counts/boot.bootstrapReplicates, ...
            'FaceColor',stageColors(s,:),'FaceAlpha',0.40,'EdgeColor','none');
        outside = 100*(numel(values)-sum(counts))/boot.bootstrapReplicates;
        outsideText(s) = sprintf('%.1f%% (%d-stage)',outside,stageValues(s));
    end
    yTop = max(ylim(ax));
    for s = 1:2
        row = crossovers(crossovers.model == "primary" & crossovers.moderator == moderatorNames(m) & ...
            crossovers.stages == stageValues(s),:);
        level = yTop*(1.05+0.08*(s-1));
        plot(ax,[row.support_min row.support_max],[level level],'-','Color',[stageColors(s,:) 0.35],'LineWidth',7);
        plot(ax,[row.crossover_lower row.crossover_upper],[level level],'-','Color',stageColors(s,:),'LineWidth',1.6);
        plot(ax,row.crossover,level,'d','MarkerSize',7,'MarkerFaceColor',stageColors(s,:),'MarkerEdgeColor','w');
        xline(ax,row.crossover,'-','Color',stageColors(s,:),'LineWidth',1.2);
    end
    ylim(ax,[0 yTop*1.20]);
    xlim(ax,binEdges([1 end]));
    xlabel(ax,moderatorAxis(m) + " at the zero crossing",'FontSize',11);
    ylabel(ax,'Bootstrap replicates per bin (%)','FontSize',11);
    title(ax,{moderatorShort(m) + " model: bootstrap zero crossings", ...
        "Outside plotted range: " + strjoin(outsideText,", ")},'FontSize',12,'FontWeight','normal');
    styleAxes(ax,ink);
end
for m = 1:2
    ax = nexttile(layout,2+m);
    hold(ax,'on');
    yPositions = zeros(8,1);
    yLabels = strings(8,1);
    for v = 1:4
        for s = 1:2
            row = crossovers(crossovers.model == variantNames(v) & crossovers.moderator == moderatorNames(m) & ...
                crossovers.stages == stageValues(s),:);
            assert(height(row) == 1, 'Missing crossover row.');
            y = (v-1)*3 + s;
            plot(ax,[row.support_min row.support_max],[y y],'-','Color',[gray 0.30],'LineWidth',7);
            plot(ax,[row.crossover_lower row.crossover_upper],[y y],'-','Color',stageColors(s,:),'LineWidth',1.8);
            plot(ax,row.crossover,y,'d','MarkerSize',7,'MarkerFaceColor',stageColors(s,:),'MarkerEdgeColor','w');
            yPositions((v-1)*2+s) = y;
            yLabels((v-1)*2+s) = sprintf('%s, %d-stage (n = %d)',variantTitles(v),stageValues(s),row.n);
        end
    end
    xline(ax,[0 1],':','Color',ink);
    set(ax,'YDir','reverse');
    yticks(ax,yPositions);
    yticklabels(ax,yLabels);
    ylim(ax,[0 12]);
    xlim(ax,[-0.6 2.5]);
    xlabel(ax,moderatorAxis(m) + " at the zero crossing",'FontSize',11);
    title(ax,moderatorShort(m) + ": all analysis sets",'FontSize',12,'FontWeight','normal');
    styleAxes(ax,ink);
end
legendHandles = [stageHandles; ...
    plot(ax,NaN,NaN,'-','Color',[gray 0.35],'LineWidth',7); ...
    plot(ax,NaN,NaN,'-','Color',[0.35 0.35 0.35],'LineWidth',1.7); ...
    plot(ax,NaN,NaN,'d','MarkerSize',7,'MarkerFaceColor',[0.35 0.35 0.35],'MarkerEdgeColor','w')];
legendObject = legend(legendHandles,{'12-stage DAGs','24-stage DAGs','Observed support (thick translucent bar)', ...
    'Bootstrap 95% percentile interval','Point zero crossing'},'NumColumns',3,'FontSize',10,'Box','off');
legendObject.Layout.Tile = 'south';
title(layout,'Uncertainty of the zero crossing by DAG size (12 vs 24 stages), primary n = 30','FontSize',15);
subtitle(layout,{'Top: distribution of the 50,000 stratified bootstrap zero crossings of the primary models (the p1220 draws).', ...
    'Bottom: point crossover and bootstrap 95% interval for all four analysis sets. Dotted lines mark 0 and 1.', ...
    'Crossings are exploratory model estimates, not decision thresholds.'},'FontSize',10);
[mainFont,localFont] = exportLetter(figure5,fullfile(outDir,'figure5_crossover_uncertainty_by_dag_size.png'));
close(figure5);
inventory(end+1) = struct('file','figure5_crossover_uncertainty_by_dag_size.png', ...
    'topic','Crossover uncertainty by DAG size', ...
    'sources','p1220 bootstrap_draws.mat (bootCrossing), crossover_estimates.csv', ...
    'minimumFontPt',mainFont,'minimumLocalAnnotationFontPt',localFont);

%% Transitive reduction: reachability and NTLD must be unchanged for every main DAG.
verificationRows = cell(30,15);
reducedEdges = cell(30,1);
for k = 1:30
    edges = logical(designData.selectedDAGs(k).edges);
    n = size(edges,1);
    assert(n == double(features.N(k)) && nnz(edges) == double(features.edges(k)), ...
        'design.mat DAG %d disagrees with selected_features.csv.', k);
    reduced = transitiveReduction(edges);
    reachOriginal = transitiveEdges(edges);
    reachReduced = transitiveEdges(reduced);
    builtIn = full(adjacency(transreduction(digraph(edges)))) ~= 0;
    minimal = true;
    [from,to] = find(reduced);
    for e = 1:numel(from)
        trial = reduced;
        trial(from(e),to(e)) = false;
        minimal = minimal && ~isequal(transitiveEdges(trial),reachOriginal);
    end
    original = ntldMetrics(edges);
    afterReduction = ntldMetrics(reduced);
    reducedEdges{k} = reduced;
    verificationRows(k,:) = {k,double(features.candidate(k)),stage(k),n,nnz(edges),nnz(reduced), ...
        isequal(reachOriginal,reachReduced),isequal(builtIn,reduced),minimal,~any(reduced & ~edges,'all'), ...
        original.incomparability,afterReduction.incomparability,original.ntld,afterReduction.ntld, ...
        abs(afterReduction.ntld - ntld(k))};
end
verification = cell2table(verificationRows,'VariableNames',{'dag','candidate','stages','vertices', ...
    'edges_original','edges_reduced','reachability_equal','matches_matlab_transreduction','reduction_minimal', ...
    'reduced_subset_of_original','incomparability_original','incomparability_reduced','ntld_original', ...
    'ntld_reduced','abs_difference_to_p1220_ntld'});
assert(all(verification.reachability_equal) && all(verification.matches_matlab_transreduction) && ...
    all(verification.reduction_minimal) && all(verification.reduced_subset_of_original) && ...
    isequal(verification.incomparability_original,verification.incomparability_reduced) && ...
    isequal(verification.ntld_original,verification.ntld_reduced) && ...
    all(verification.abs_difference_to_p1220_ntld <= 1e-12), ...
    'Transitive reduction changed reachability or NTLD, or disagrees with p1220.');
writetable(verification,fullfile(outDir,'transitive_reduction_verification.csv'));

%% Figure 6: representative actual DAGs (lowest, median, highest NTLD per stage) after reduction.
labels = ["lowest","median","highest"];
representative = zeros(6,1);
representativeLabel = strings(6,1);
for s = 1:2
    members = find(stage == stageValues(s));
    [~,sorted] = sort(ntld(members));
    representative((s-1)*3 + (1:3)) = members(sorted([1 8 15]));
    representativeLabel((s-1)*3 + (1:3)) = labels';
end
representativeTable = table(representative,stage(representative),representativeLabel, ...
    ntld(representative),incomparability(representative),verification.edges_original(representative), ...
    verification.edges_reduced(representative),delta(representative),'VariableNames',{'dag','stages', ...
    'ntld_rank_in_stage','ntld','incomparability','edges_original','edges_reduced','raw_delta'});
writetable(representativeTable,fullfile(outDir,'representative_dags.csv'));
figure6 = figure('Visible','off','Color','w','Units','inches','Position',[0.5 0.5 11 8.5]);
layout = tiledlayout(figure6,2,3,'TileSpacing','compact','Padding','compact');
for r = 1:6
    k = representative(r);
    s = 1 + (stage(k) == 24);
    ax = nexttile(layout);
    hold(ax,'on');
    graphPlot = plot(ax,digraph(reducedEdges{k}),'Layout','layered','Direction','down', ...
        'NodeLabel',{},'NodeColor',stageColors(s,:),'MarkerSize',6,'EdgeColor',[0.45 0.45 0.45], ...
        'EdgeAlpha',0.8,'LineWidth',0.9,'ArrowSize',6);
    for v = 1:numel(graphPlot.XData)
        text(ax,graphPlot.XData(v)+0.10,graphPlot.YData(v),sprintf('%d',v),'FontSize',8,'Color',ink, ...
            'HorizontalAlignment','left','VerticalAlignment','bottom','Tag','localAnnotation');
    end
    axis(ax,'off');
    title(ax,{sprintf('DAG %d (%d stages): %s NTLD in stage',k,stage(k),representativeLabel(r)), ...
        sprintf('NTLD %.4f, incomparability %.3f',ntld(k),incomparability(k)), ...
        sprintf('Edges: %d original, %d after reduction',verification.edges_original(k), ...
        verification.edges_reduced(k))},'FontSize',10,'FontWeight','normal','Color',ink,'Interpreter','none');
end
title(layout,'Representative Pilot 2 DAGs after transitive reduction (Hasse diagrams)','FontSize',15);
subtitle(layout,{'Actual experimental DAGs (p0100 design.mat) with the lowest, median and highest NTLD per stage; top row 12 stages, bottom row 24 stages.', ...
    'Arrows point from a stage to a stage that depends on it. Vertex numbers (8 pt) are design indices.', ...
    'For all 30 main DAGs the reduction preserves reachability, matches MATLAB transreduction, is minimal and leaves NTLD unchanged.'}, ...
    'FontSize',10,'Interpreter','none');
[mainFont,localFont] = exportLetter(figure6,fullfile(outDir,'figure6_representative_dags_transitive_reduction.png'));
close(figure6);
inventory(end+1) = struct('file','figure6_representative_dags_transitive_reduction.png', ...
    'topic','Representative actual experimental DAGs with reachability and NTLD verified after transitive reduction', ...
    'sources','p0100 design.mat (selectedDAGs), selected_features.csv; p1220 failure_aware_classification.csv, ntld_values.csv', ...
    'minimumFontPt',mainFont,'minimumLocalAnnotationFontPt',localFont);

%% Inventory and hashes.
assert(all([inventory.minimumFontPt] >= 10), 'A figure has text below 10 pt outside local annotations.');
localSizes = [inventory.minimumLocalAnnotationFontPt];
assert(all(isnan(localSizes) | localSizes >= 8), 'A local annotation is below 8 pt.');
for k = 1:numel(inventory)
    info = imfinfo(fullfile(outDir,inventory(k).file));
    inventory(k).widthPx = info.Width;
    inventory(k).heightPx = info.Height;
end
writeText(fullfile(outDir,'figure_inventory.json'),jsonencode(struct( ...
    'stage','p1221_reproduction_figures','paper','US Letter landscape, 11 x 8.5 in, 240 dpi, Arial', ...
    'fontRule','At least 10 pt except local annotations (Tag localAnnotation), which are at least 8 pt', ...
    'figures',inventory,'reusedFromP1220',{{'figure1_ntld_regression.png (NTLD regression)', ...
    'figure2_ntld_vs_incomparability.png (NTLD versus incomparability)'}}, ...
    'inputs',struct('file',cellstr(inputLabels),'sha256',cellstr(inputHashes)),'matlab',version), ...
    'PrettyPrint',true,'ConvertInfAndNaN',true));
for k = 1:numel(inputPaths)
    assert(string(fileSHA256(char(inputPaths(k)))) == inputHashes(k), 'Input changed during p1221: %s', inputLabels(k));
end
listing = dir(fullfile(outDir,'*'));
listing = listing(~[listing.isdir]);
names = reshape(sort(string({listing.name})),[],1);
hashes = strings(numel(names),1);
for k = 1:numel(names)
    hashes(k) = string(fileSHA256(char(fullfile(outDir,names(k)))));
end
writeText(fullfile(outDir,'output_hashes.sha256'),char(strjoin(hashes+"  "+names,newline)+newline));
fprintf('p1221 completed: %d figures; transitive reduction verified for %d DAGs.\n', numel(inventory), height(verification));

function styleAxes(ax,ink)
% Figure cosmetics only (as in p1220).
set(ax,'FontName','Arial','FontSize',10,'XColor',ink,'YColor',ink,'Box','off','TickDir','out', ...
    'LineWidth',0.8);
grid(ax,'on');
ax.GridAlpha = 0.12;
ax.YAxis(1).Exponent = 0;
ax.YAxis(1).TickLabelFormat = '%g';
end

function [mainFont,localFont] = exportLetter(figureHandle,path)
% Figure cosmetics and logging only: US Letter landscape at 240 dpi; report the smallest font sizes.
set(figureHandle,'PaperUnits','inches','PaperOrientation','landscape','PaperType','usletter', ...
    'PaperPosition',[0 0 11 8.5],'InvertHardcopy','off');
set(findall(figureHandle,'-property','FontName'),'FontName','Arial');
objects = findall(figureHandle,'-property','FontSize');
sizes = NaN(numel(objects),1);
isLocal = false(numel(objects),1);
for k = 1:numel(objects)
    object = objects(k);
    if isprop(object,'Visible') && strcmp(object.Visible,'off')
        continue
    end
    if isprop(object,'String') && isempty(object.String)
        continue
    end
    sizes(k) = object.FontSize;
    isLocal(k) = strcmp(object.Tag,'localAnnotation');
end
mainFont = min(sizes(~isLocal));
localFont = min([sizes(isLocal); NaN]);
print(figureHandle,path,'-dpng','-r240');
end
