function edges = swiReadEdgeFile(edgeFile, groupName)
%SWIREADEDGEFILE Read a Circos edge file into an edge table.

if nargin < 2 || strlength(string(groupName)) == 0
    [~, groupName] = fileparts(edgeFile);
end

lines = readlines(edgeFile);
source = [];
target = [];

for i = 1:numel(lines)
    line = strtrim(lines(i));
    if strlength(line) == 0 || startsWith(line, "#")
        continue
    end

    tok = regexp(char(line), '^hs(-?\d+)\s+\d+\s+\d+\s+hs(-?\d+)\s+\d+\s+\d+', 'tokens', 'once');
    if isempty(tok)
        continue
    end

    source(end+1, 1) = str2double(tok{1}); %#ok<AGROW>
    target(end+1, 1) = str2double(tok{2}); %#ok<AGROW>
end

edges = table(source, target, repmat(string(groupName), numel(source), 1), ones(numel(source), 1), true(numel(source), 1), ...
    'VariableNames', {'Source','Target','GroupName','Weight','Enabled'});

end
