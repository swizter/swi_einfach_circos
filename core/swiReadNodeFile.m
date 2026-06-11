function nodes = swiReadNodeFile(nodeFile)
%SWIREADNODEFILE Read a Circos node/karyotype file into a node table.

lines = readlines(nodeFile);
rows = {};

for i = 1:numel(lines)
    line = strtrim(lines(i));
    if strlength(line) == 0 || startsWith(line, "#")
        continue
    end

    tok = regexp(char(line), '^chr\s+-\s+hs(\d+)\s+(\S+)\s+\d+\s+\d+\s+(\d+),(\d+),(\d+)', 'tokens', 'once');
    if isempty(tok)
        continue
    end

    rows(end+1, :) = {str2double(tok{1}), string(tok{2}), 0, str2double(tok{3}), str2double(tok{4}), str2double(tok{5})}; %#ok<AGROW>
end

if isempty(rows)
    nodes = table([], string.empty(0,1), string.empty(0,1), [], [], [], ...
        'VariableNames', {'Index','Label','Group','R','G','B'});
    return
end

idx = cell2mat(rows(:, 1));
labels = string(rows(:, 2));
groups = inferNodeGroups(idx);
colors = cell2mat(rows(:, 4:6));

nodes = table(idx, labels, groups, colors(:,1), colors(:,2), colors(:,3), ...
    'VariableNames', {'Index','Label','Group','R','G','B'});
nodes = sortrows(nodes, 'Index');

end

function groups = inferNodeGroups(idx)
groups = strings(numel(idx), 1);
for i = 1:numel(idx)
    value = idx(i);
    if value <= 5
        groups(i) = "DMN";
    elseif value <= 11
        groups(i) = "Executive";
    elseif value <= 14
        groups(i) = "Salience";
    elseif value <= 21
        groups(i) = "Limbic";
    elseif value == 22
        groups(i) = "Thalamus";
    elseif value <= 27
        groups(i) = "Sensorimotor";
    else
        groups(i) = "Other";
    end
end
end
