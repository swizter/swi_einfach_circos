function nodes = swiCreateNodeTable(labels, groups, colors)
%SWICREATENODETABLE Create a normalized node table for Circos export.
%
% nodes = swiCreateNodeTable(labels)
% nodes = swiCreateNodeTable(labels, groups)
% nodes = swiCreateNodeTable(labels, groups, colors)

if nargin < 1 || isempty(labels)
    error('swiCreateNodeTable:MissingLabels', 'Node labels are required.');
end

labels = string(labels(:));
n = numel(labels);

if nargin < 2 || isempty(groups)
    groups = repmat("Group1", n, 1);
else
    groups = string(groups(:));
end

if numel(groups) ~= n
    error('swiCreateNodeTable:GroupSizeMismatch', 'groups must have the same length as labels.');
end

if nargin < 3 || isempty(colors)
    base = lines(max(1, numel(unique(groups))));
    [~,~,idx] = unique(groups, 'stable');
    colors = round(base(idx,:) .* 255);
else
    colors = double(colors);
end

if size(colors, 1) == 1
    colors = repmat(colors, n, 1);
end

if size(colors, 1) ~= n || size(colors, 2) ~= 3
    error('swiCreateNodeTable:ColorSizeMismatch', 'colors must be N-by-3 RGB values.');
end

nodes = table((1:n)', labels, groups, colors(:,1), colors(:,2), colors(:,3), ...
    'VariableNames', {'Index','Label','Group','R','G','B'});

end

