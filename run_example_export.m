function files = run_example_export(userOpts)
%RUN_EXAMPLE_EXPORT Generate a small multi-group Circos project.
%
% files = run_example_export()
% files = run_example_export(opts)

if nargin < 1
    userOpts = struct();
end

rootDir = fileparts(mfilename('fullpath'));
addpath(genpath(rootDir));

opts = swiDefaultOptions();
names = fieldnames(userOpts);
for i = 1:numel(names)
    opts.(names{i}) = userOpts.(names{i});
end

osasDir = fullfile(rootDir, 'examples', 'osas_style');
nodes = swiReadNodeFile(fullfile(osasDir, 'node.txt'));

enhanceEdges = swiReadEdgeFile(fullfile(osasDir, 'edge_enhance.txt'), 'enhance');
reduceEdges = swiReadEdgeFile(fullfile(osasDir, 'edge_reduce.txt'), 'reduce');
alterEdges = swiReadEdgeFile(fullfile(osasDir, 'edge_alternation_or_contradict.txt'), 'alternation_or_contradict');
edges = [enhanceEdges; reduceEdges; alterEdges];

opts.edgeGroupColors = table(["enhance";"reduce";"alternation_or_contradict"], ...
    [255;0;230], [0;0;230], [0;255;230], [0.3;0.3;0.6], ...
    'VariableNames', {'GroupName','R','G','B','Transparency'});

outDir = fullfile(rootDir, 'examples', 'example_export');
files = swiWriteCircosProject(nodes, edges, outDir, opts);

writetable(nodes, fullfile(outDir, 'nodes_table.csv'));
writetable(edges, fullfile(outDir, 'edges_table.csv'));
save(fullfile(outDir, 'example_edges.mat'), 'enhanceEdges', 'reduceEdges', 'alterEdges');

fprintf('Example Circos project exported to:\n%s\n', outDir);
fprintf('Configuration file:\n%s\n', files.confFile);

end
