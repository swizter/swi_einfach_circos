function edges = swiMatrixToEdges(matrix, varargin)
%SWIMATRIXTOEDGES Convert a square matrix into an edge table.
%
% Name-value options:
%   'Mode'       - 'binary', 'abs_gt', 'gt', 'lt', 'nonzero', or 'topn'
%   'Threshold'  - numeric threshold for gt/lt/abs_gt
%   'TopN'       - number of strongest absolute edges for topn
%   'GroupName'  - edge group name
%   'IncludeDiag' - whether diagonal entries are allowed

p = inputParser;
addParameter(p, 'Mode', 'binary');
addParameter(p, 'Threshold', 0);
addParameter(p, 'TopN', 20);
addParameter(p, 'GroupName', 'edges');
addParameter(p, 'IncludeDiag', false);
parse(p, varargin{:});
opt = p.Results;

if ~ismatrix(matrix) || size(matrix,1) ~= size(matrix,2)
    error('swiMatrixToEdges:MatrixMustBeSquare', 'matrix must be a square numeric matrix.');
end

matrix = double(matrix);
n = size(matrix, 1);
mask = triu(true(n), 1);
if opt.IncludeDiag
    mask = triu(true(n), 0);
end

values = matrix(mask);
[src, tgt] = find(mask);

mode = lower(string(opt.Mode));
switch mode
    case "binary"
        keep = values ~= 0 & ~isnan(values);
    case "abs_gt"
        keep = abs(values) > opt.Threshold;
    case "gt"
        keep = values > opt.Threshold;
    case "lt"
        keep = values < opt.Threshold;
    case "nonzero"
        keep = values ~= 0 & ~isnan(values);
    case "topn"
        valid = ~isnan(values);
        [~, order] = sort(abs(values(valid)), 'descend');
        validIdx = find(valid);
        keep = false(size(values));
        keep(validIdx(order(1:min(opt.TopN, numel(order))))) = true;
    otherwise
        error('swiMatrixToEdges:UnknownMode', 'Unknown edge selection mode: %s', mode);
end

src = src(keep);
tgt = tgt(keep);
values = values(keep);
groupName = repmat(string(opt.GroupName), numel(src), 1);
enabled = true(numel(src), 1);

edges = table(src, tgt, groupName, values, enabled, ...
    'VariableNames', {'Source','Target','GroupName','Weight','Enabled'});

end
