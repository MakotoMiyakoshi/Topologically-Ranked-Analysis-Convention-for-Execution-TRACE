function order = runTraceProject(codeDir, options)
% Run every numbered script of a TRACE project once, in order parsed from the filenames.
%
%   order = runTraceProject(codeDir)            % full reconstruction (Rulebook E2)
%   order = runTraceProject(codeDir,'DryRun',true)
%   order = runTraceProject(codeDir,'From',P)   % rank-based rerun: every stage with rank >= P (E6)
%
% Generic runner (Rulebook D5, E3): it contains no p-number and no ranked directory name. It parses
% P and X from each basename, runs stages by ascending P and, within a stage, the primary script
% before its extensions by ascending X. Each script runs in a fresh `matlab -batch` session started
% in codeDir (E1); the run stops at the first failure.
arguments
    codeDir (1,1) string {mustBeFolder}
    options.DryRun (1,1) logical = false
    options.From (1,1) double = -Inf
    options.Matlab (1,1) string = string(fullfile(matlabroot,'bin','matlab'))
end
listing = dir(fullfile(codeDir,'*.m'));
names = string({listing(~[listing.isdir]).name})';
tokens = regexp(cellstr(names),'^p(\d+)(zz\d+|)_[A-Za-z0-9_]+\.m$','tokens','once');
tokens = reshape(tokens,[],1);
numbered = ~cellfun(@isempty,tokens);
assert(all(numbered), 'code/ contains a file that is not a primary or extension script: %s', ...
    strjoin(names(~numbered),', '));
P = cellfun(@(t) str2double(t{1}),tokens);
widths = cellfun(@(t) strlength(t{1}),tokens);
assert(numel(unique(widths)) <= 1, 'Rank width differs across scripts (Rulebook N1).');
X = cellfun(@(t) xValue(t),tokens);
isPrimary = isnan(X);
primaryRanks = P(isPrimary);
assert(numel(unique(primaryRanks)) == numel(primaryRanks), 'A rank has more than one primary script (N3).');
assert(all(ismember(P,primaryRanks)), 'An extension has no primary script (N3).');
sortKey = [P, ~isPrimary, X];
sortKey(isnan(sortKey)) = -1;
[~,index] = sortrows(sortKey,[1 2 3]);
order = names(index);
order = order(P(index) >= options.From);
for k = 1:numel(order)
    [~,scriptName] = fileparts(order(k));
    fprintf('[%d/%d] %s\n', k, numel(order), scriptName);
    if options.DryRun
        continue
    end
    command = sprintf('cd /d "%s" && "%s" -batch "%s"', codeDir, options.Matlab, scriptName);
    if ~ispc
        command = sprintf('cd "%s" && "%s" -batch "%s"', codeDir, options.Matlab, scriptName);
    end
    status = system(command);
    assert(status == 0, '%s failed with exit status %d; later scripts were not run.', scriptName, status);
end
end

function x = xValue(token)
% Extension number, or NaN for a primary script.
% The extension group is an explicit alternation: MATLAB regexp does not return a capture that is
% nested in an optional non-capturing group.
if numel(token) < 2 || strlength(token{2}) == 0
    x = NaN;
else
    x = str2double(extractAfter(token{2},2));
end
end
