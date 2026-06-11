function files = swiWriteCircosProject(nodes, edges, outputDir, opts)
%SWIWRITECIRCOSPROJECT Export node, edge, and paint.conf files.

if nargin < 4 || isempty(opts)
    opts = swiDefaultOptions();
end

if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

nodes = swiNormalizeNodeTable(nodes);
edges = swiNormalizeEdgeTable(edges);
edges = edges(edges.Enabled, :);

nodeFile = fullfile(outputDir, 'node_auto.txt');
confFile = fullfile(outputDir, 'paint_auto.conf');

swiWriteNodeFile(nodes, nodeFile, opts);
edgeFiles = swiWriteEdgeFiles(edges, outputDir, opts);
swiWritePaintConf(nodes, edgeFiles, confFile, opts);

files = struct();
files.outputDir = outputDir;
files.nodeFile = nodeFile;
files.edgeFiles = edgeFiles;
files.confFile = confFile;

if isfield(opts, 'runCircos') && opts.runCircos
    files.run = swiRunCircos(confFile, outputDir, opts);
end

end

function nodes = swiNormalizeNodeTable(nodes)
required = ["Index","Label","Group","R","G","B"];
for k = 1:numel(required)
    if ~ismember(required(k), string(nodes.Properties.VariableNames))
        error('swiWriteCircosProject:MissingNodeColumn', 'Node table missing column: %s', required(k));
    end
end
nodes = sortrows(nodes, 'Index');
nodes.Label = string(nodes.Label);
nodes.Group = string(nodes.Group);
end

function edges = swiNormalizeEdgeTable(edges)
required = ["Source","Target","GroupName","Weight","Enabled"];
for k = 1:numel(required)
    if ~ismember(required(k), string(edges.Properties.VariableNames))
        error('swiWriteCircosProject:MissingEdgeColumn', 'Edge table missing column: %s', required(k));
    end
end
edges.GroupName = string(edges.GroupName);
end
