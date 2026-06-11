function edgeFiles = swiWriteEdgeFiles(edges, outputDir, opts)
%SWIWRITEEDGEFILES Write one Circos edge file per edge group.

groups = unique(edges.GroupName, 'stable');
edgeFiles = table('Size', [numel(groups), 6], ...
    'VariableTypes', {'string','string','double','double','double','double'}, ...
    'VariableNames', {'GroupName','FileName','R','G','B','Transparency'});
edgeFiles.B = zeros(numel(groups), 1);
edgeFiles.Transparency = repmat(opts.defaultEdgeTransparency, numel(groups), 1);

palette = round(lines(max(1, numel(groups))) .* 255);

for g = 1:numel(groups)
    groupName = groups(g);
    safeName = regexprep(char(groupName), '[^A-Za-z0-9_]+', '_');
    if isempty(safeName)
        safeName = sprintf('group_%d', g);
    end
    fileName = sprintf('edge_%s.txt', safeName);
    filePath = fullfile(outputDir, fileName);
    idx = edges.GroupName == groupName;
    thisEdges = edges(idx, :);

    fid = fopen(filePath, 'w');
    if fid < 0
        error('swiWriteEdgeFiles:OpenFailed', 'Cannot open edge file: %s', filePath);
    end
    cleanup = onCleanup(@() fclose(fid));

    for i = 1:height(thisEdges)
        fprintf(fid, '%s%d %d %d %s%d %d %d\n', ...
            char(opts.nodePrefix), thisEdges.Source(i), opts.edgeStart, opts.edgeEnd, ...
            char(opts.nodePrefix), thisEdges.Target(i), opts.edgeStart, opts.edgeEnd);
    end

    clear cleanup
    edgeFiles.GroupName(g) = groupName;
    edgeFiles.FileName(g) = string(fileName);
    rgb = palette(g, :);
    if isfield(opts, 'edgeGroupColors') && ~isempty(opts.edgeGroupColors)
        colorTable = opts.edgeGroupColors;
        colorTable.GroupName = string(colorTable.GroupName);
        colorIdx = find(colorTable.GroupName == groupName, 1);
        if ~isempty(colorIdx)
            rgb = [colorTable.R(colorIdx), colorTable.G(colorIdx), colorTable.B(colorIdx)];
            if ismember('Transparency', colorTable.Properties.VariableNames)
                edgeFiles.Transparency(g) = colorTable.Transparency(colorIdx);
            elseif ismember('Alpha', colorTable.Properties.VariableNames)
                edgeFiles.Transparency(g) = colorTable.Alpha(colorIdx);
            end
        end
    end

    edgeFiles.R(g) = rgb(1);
    edgeFiles.G(g) = rgb(2);
    edgeFiles.B(g) = rgb(3);
end

end
