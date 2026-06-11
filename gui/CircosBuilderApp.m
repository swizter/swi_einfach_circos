function CircosBuilderApp()
%CIRCOSBUILDERAPP GUI prototype organized as Nodes + Edge groups.

rootDir = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(rootDir));

nodes = table();
edgeGroups = emptyEdgeGroups();
selectedGroup = 0;

green = [0.13 0.55 0.24];
gray = [0.40 0.40 0.40];

fig = uifigure('Name', 'SWI Einfach Circos', 'Position', [80 80 1400 820]);
main = uigridlayout(fig, [1 3]);
main.ColumnWidth = {470, '1x', 340};
main.RowHeight = {'1x'};

left = uipanel(main, 'Title', 'Workflow');
left.Layout.Column = 1;
leftGrid = uigridlayout(left, [4 1]);
leftGrid.RowHeight = {78, 118, 168, '1x'};
leftGrid.Padding = [12 12 12 12];
leftGrid.RowSpacing = 10;

dependencyPanel = uipanel(leftGrid, 'Title', 'Dependencies');
dependencyGrid = uigridlayout(dependencyPanel, [1 1]);
dependencyGrid.Padding = [10 8 10 8];
uibutton(dependencyGrid, 'Text', 'Check dependencies', 'ButtonPushedFcn', @checkDependencies);

nodePanel = uipanel(leftGrid, 'Title', 'Load nodes');
nodeGrid = uigridlayout(nodePanel, [2 1]);
nodeGrid.RowHeight = {24, 30};
nodeGrid.Padding = [10 8 10 8];
nodeGrid.RowSpacing = 8;
nodeStatus = uilabel(nodeGrid, 'Text', 'Node: not loaded');
nodeStatus.FontWeight = 'bold';
nodeStatus.FontColor = gray;
uibutton(nodeGrid, 'Text', 'Import node table CSV/XLSX', 'ButtonPushedFcn', @importNodes);

edgePanel = uipanel(leftGrid, 'Title', 'Load edges');
edgeGrid = uigridlayout(edgePanel, [4 1]);
edgeGrid.RowHeight = {24, 22, 30, 30};
edgeGrid.Padding = [10 8 10 8];
edgeGrid.RowSpacing = 7;
edgeStatus = uilabel(edgeGrid, 'Text', 'Edge groups: none');
edgeStatus.FontWeight = 'bold';
uilabel(edgeGrid, 'Text', 'New edge group name');
newGroupNameEdit = uieditfield(edgeGrid, 'text', 'Value', 'edge1');
uibutton(edgeGrid, 'Text', 'Add edge group from 1/0 matrix file', 'ButtonPushedFcn', @addGroupFromMatrixFile);

summaryPanel = uipanel(leftGrid, 'Title', 'Edge group summary');
summaryGrid = uigridlayout(summaryPanel, [2 1]);
summaryGrid.RowHeight = {'1x', 30};
summaryGrid.Padding = [10 8 10 8];
summaryGrid.RowSpacing = 8;
groupTable = uitable(summaryGrid, 'Data', edgeGroupSummary(), ...
    'ColumnEditable', [true true true true true false false true], ...
    'CellSelectionCallback', @selectGroupFromTable, ...
    'CellEditCallback', @editGroupSummary);

summaryButtonGrid = uigridlayout(summaryGrid, [1 3]);
summaryButtonGrid.ColumnWidth = {'1x','1x','1x'};
summaryButtonGrid.RowHeight = {28};
summaryButtonGrid.Padding = [0 0 0 0];
summaryButtonGrid.ColumnSpacing = 6;
uibutton(summaryButtonGrid, 'Text', 'Details', 'ButtonPushedFcn', @toggleSelectedExpanded);
uibutton(summaryButtonGrid, 'Text', 'Color', 'ButtonPushedFcn', @setSelectedGroupColor);
uibutton(summaryButtonGrid, 'Text', 'Remove', 'ButtonPushedFcn', @removeSelectedGroup);

center = uipanel(main, 'Title', 'Summary and details');
center.Layout.Column = 2;
centerGrid = uigridlayout(center, [4 1]);
centerGrid.RowHeight = {24, '0.28x', 24, '0.72x'};
centerGrid.Padding = [12 12 12 12];
uilabel(centerGrid, 'Text', 'Node table');
nodeTable = uitable(centerGrid, 'Data', nodes);
uilabel(centerGrid, 'Text', 'Selected edge group details');
detailTable = uitable(centerGrid, 'Data', emptyEdgeTable(), 'ColumnEditable', true);

right = uipanel(main, 'Title', 'Export');
right.Layout.Column = 3;
rightGrid = uigridlayout(right, [17 1]);
rightGrid.RowHeight = {22, 24, 38, 24, 38, 28, 42, 22, 24, '0.56x', 22, 30, 22, '0.44x', 24, 24, 1};
rightGrid.Padding = [12 12 12 12];
rightGrid.RowSpacing = 8;

exportTitle = uilabel(rightGrid, 'Text', 'Circos export');
exportTitle.FontWeight = 'bold';
uilabel(rightGrid, 'Text', 'Circos bin path');
circosPathEdit = uieditfield(rightGrid, 'text', 'Value', 'C:\Applications\circos\circos-0.69-9\bin\circos');
uilabel(rightGrid, 'Text', 'PNG output path');
outputFileEdit = uieditfield(rightGrid, 'text', 'Value', fullfile(rootDir, 'outputs', 'circos_output.png'));
exportProjectCheck = uicheckbox(rightGrid, 'Text', 'Export project files', 'Value', false);
exportButton = uibutton(rightGrid, 'Text', 'Export PNG file', 'ButtonPushedFcn', @exportPngFile);
exportButton.FontWeight = 'bold';
exportStatus = uilabel(rightGrid, 'Text', 'Export: waiting');
exportStatus.FontWeight = 'bold';
exportStatus.FontColor = gray;
statusTitle = uilabel(rightGrid, 'Text', 'Status');
statusTitle.FontWeight = 'bold';
statusLabel = uilabel(rightGrid, 'Text', 'Ready');
statusLabel.FontColor = gray;
statusLabel.WordWrap = 'on';
guideTitle = uilabel(rightGrid, 'Text', 'Guide');
guideTitle.FontWeight = 'bold';
uibutton(rightGrid, 'Text', 'Load example file', 'ButtonPushedFcn', @loadSample);
nextTitle = uilabel(rightGrid, 'Text', 'Next step');
nextTitle.FontWeight = 'bold';
workflowHint = uilabel(rightGrid, 'Text', 'Start by importing node table, then add edge groups.');
workflowHint.FontColor = gray;
workflowHint.WordWrap = 'on';

refreshAll();

    function loadSample(~, ~)
        osasDir = fullfile(rootDir, 'examples', 'osas_style');
        nodes = swiReadNodeFile(fullfile(osasDir, 'node.txt'));

        enhanceEdges = swiReadEdgeFile(fullfile(osasDir, 'edge_enhance.txt'), 'enhance');
        reduceEdges = swiReadEdgeFile(fullfile(osasDir, 'edge_reduce.txt'), 'reduce');
        alterEdges = swiReadEdgeFile(fullfile(osasDir, 'edge_alternation_or_contradict.txt'), 'alternation_or_contradict');

        edgeGroups = emptyEdgeGroups();
        edgeGroups = appendEdgeGroupFromEdges(edgeGroups, "enhance", enhanceEdges, "examples/osas_style/edge_enhance.txt", [255 0 0], 0.3);
        edgeGroups = appendEdgeGroupFromEdges(edgeGroups, "reduce", reduceEdges, "examples/osas_style/edge_reduce.txt", [0 0 255], 0.3);
        edgeGroups = appendEdgeGroupFromEdges(edgeGroups, "alternation_or_contradict", alterEdges, "examples/osas_style/edge_alternation_or_contradict.txt", [230 230 230], 0.6);
        selectedGroup = 1;
        statusLabel.Text = 'Loaded OSAS example node table and three edge groups.';
        refreshAll();
    end

    function importNodes(~, ~)
        [file, path] = uigetfile({'*.csv;*.xlsx;*.xls','Node table (*.csv, *.xlsx)'});
        if isequal(file, 0)
            return
        end
        loaded = readtable(fullfile(path, file));
        required = {'Index','Label','Group','R','G','B'};
        if ~all(ismember(required, loaded.Properties.VariableNames))
            uialert(fig, 'Node table must contain Index, Label, Group, R, G, B.', 'Invalid node table');
            return
        end
        nodes = loaded;
        statusLabel.Text = "Loaded node table: " + file;
        refreshAll();
    end

    function addGroupFromMatrixFile(~, ~)
        [file, path] = uigetfile({'*.mat;*.csv;*.xlsx;*.xls','Binary matrix file (*.mat, *.csv, *.xlsx)'});
        if isequal(file, 0)
            return
        end
        full = fullfile(path, file);
        [matrix, sourceName] = readMatrixFromFile(full);
        if isempty(matrix)
            return
        end
        addGroupFromMatrix(matrix, sourceName);
    end

    function addGroupFromMatrix(matrix, sourceName)
        matrix = normalizeBinaryMatrix(matrix);
        if isempty(matrix)
            return
        end
        if ~isempty(nodes) && height(nodes) ~= size(matrix, 1)
            uialert(fig, 'The node table length must match the matrix size.', 'Size mismatch');
            return
        end
        groupName = string(strtrim(newGroupNameEdit.Value));
        if strlength(groupName) == 0
            groupName = "edge" + string(numel(edgeGroups) + 1);
        end
        palette = round(lines(max(1, numel(edgeGroups) + 1)) .* 255);
        rgb = palette(min(numel(edgeGroups) + 1, size(palette,1)), :);
        edgeGroups = appendEdgeGroup(edgeGroups, groupName, matrix, sourceName, rgb, 0.3);
        selectedGroup = numel(edgeGroups);
        newGroupNameEdit.Value = "edge" + string(numel(edgeGroups) + 1);
        statusLabel.Text = sprintf('Added edge group "%s" from %s.', groupName, sourceName);
        refreshAll();
    end

    function removeSelectedGroup(~, ~)
        if selectedGroup < 1 || selectedGroup > numel(edgeGroups)
            return
        end
        edgeGroups(selectedGroup) = [];
        selectedGroup = min(selectedGroup, numel(edgeGroups));
        statusLabel.Text = 'Selected edge group removed.';
        refreshAll();
    end

    function selectGroupFromTable(~, event)
        if isempty(event.Indices)
            return
        end
        selectedGroup = event.Indices(1);
        refreshDetails();
    end

    function editGroupSummary(src, event)
        if isempty(event.Indices)
            return
        end
        row = event.Indices(1);
        col = event.Indices(2);
        if row < 1 || row > numel(edgeGroups)
            return
        end
        data = src.Data;
        switch col
            case 1
                edgeGroups(row).Name = string(data.Name(row));
                edgeGroups(row).Edges.GroupName(:) = edgeGroups(row).Name;
            case 2
                edgeGroups(row).R = data.R(row);
            case 3
                edgeGroups(row).G = data.G(row);
            case 4
                edgeGroups(row).B = data.B(row);
            case 5
                edgeGroups(row).Transparency = data.Transparency(row);
            case 8
                edgeGroups(row).Expanded = logical(data.Expanded(row));
        end
        selectedGroup = row;
        refreshAll();
    end

    function toggleSelectedExpanded(~, ~)
        if selectedGroup < 1 || selectedGroup > numel(edgeGroups)
            return
        end
        edgeGroups(selectedGroup).Expanded = ~edgeGroups(selectedGroup).Expanded;
        refreshAll();
    end

    function setSelectedGroupColor(~, ~)
        syncEdgeGroupsFromSummaryTable();
        selectedCells = [];
        if isprop(groupTable, 'Selection')
            selectedCells = groupTable.Selection;
        end
        if ~isempty(selectedCells)
            selectedGroup = selectedCells(1, 1);
        end
        if selectedGroup < 1 || selectedGroup > numel(edgeGroups)
            uialert(fig, 'Select one edge group row first.', 'No group selected');
            return
        end
        current = [edgeGroups(selectedGroup).R, edgeGroups(selectedGroup).G, edgeGroups(selectedGroup).B] ./ 255;
        c = uisetcolor(current, 'Choose edge group color');
        if numel(c) == 3
            edgeGroups(selectedGroup).R = round(c(1) * 255);
            edgeGroups(selectedGroup).G = round(c(2) * 255);
            edgeGroups(selectedGroup).B = round(c(3) * 255);
            statusLabel.Text = 'Selected edge group color updated.';
            refreshAll();
        end
    end

    function syncEdgeGroupsFromSummaryTable()
        data = groupTable.Data;
        if isempty(data) || numel(edgeGroups) == 0
            return
        end
        n = min(height(data), numel(edgeGroups));
        for ii = 1:n
            edgeGroups(ii).Name = string(data.Name(ii));
            edgeGroups(ii).R = data.R(ii);
            edgeGroups(ii).G = data.G(ii);
            edgeGroups(ii).B = data.B(ii);
            edgeGroups(ii).Transparency = data.Transparency(ii);
            edgeGroups(ii).Expanded = logical(data.Expanded(ii));
            edgeGroups(ii).Edges.GroupName(:) = edgeGroups(ii).Name;
        end
    end

    function checkDependencies(~, ~)
        installDoc = fullfile(rootDir, 'docs', 'CIRCOS_INSTALL_CN.txt');
        [perlStatus, perlOut] = system('perl -v');
        circosPath = strtrim(circosPathEdit.Value);
        circosPathOk = isfile(circosPath);

        if perlStatus == 0 && circosPathOk
            msg = sprintf('Perl: OK\nCircos path: OK\n\nCircos appears ready.\n\nPath:\n%s', circosPath);
            statusLabel.Text = 'Dependencies ready: Perl OK, Circos path OK.';
            uialert(fig, msg, 'Circos ready', 'Icon', 'success');
        else
            parts = strings(0, 1);
            if perlStatus ~= 0
                parts(end+1) = "Perl: NOT READY";
            else
                parts(end+1) = "Perl: OK";
            end
            if ~circosPathOk
                parts(end+1) = "Circos path: NOT FOUND";
            else
                parts(end+1) = "Circos path: OK";
            end
            msg = sprintf('Circos not ready.\n\n%s\n\nPlease check:\n%s', strjoin(parts, newline), installDoc);
            if strlength(string(perlOut)) > 0
                msg = sprintf('%s\n\nPerl output:\n%s', msg, perlOut);
            end
            statusLabel.Text = 'Circos not ready. Check docs/CIRCOS_INSTALL_CN.txt.';
            uialert(fig, msg, 'Circos not ready', 'Icon', 'warning');
        end
    end

    function exportPngFile(~, ~)
        if isempty(nodes)
            uialert(fig, 'Please load node definitions first.', 'No nodes');
            return
        end
        allEdges = collectAllEdges();
        if isempty(allEdges)
            uialert(fig, 'Please add at least one edge group.', 'No edges');
            return
        end
        pngPath = normalizePngPath(outputFileEdit.Value);
        [pngDir, pngBase, pngExt] = fileparts(pngPath);
        if ~exist(pngDir, 'dir')
            mkdir(pngDir);
        end

        bufferDir = fullfile(rootDir, 'buffer');
        if ~exist(bufferDir, 'dir')
            mkdir(bufferDir);
        end
        bufferPng = fullfile(bufferDir, [pngBase pngExt]);
        if isfile(bufferPng)
            delete(bufferPng);
        end

        opts = swiDefaultOptions();
        opts.edgeGroupColors = edgeColorTable();
        opts.circosBin = circosPathEdit.Value;
        opts.outputFile = [pngBase pngExt];
        opts.runCircos = true;
        statusLabel.Text = 'Running Circos from MATLAB command line...';
        drawnow;

        files = swiWriteCircosProject(nodes, allEdges, bufferDir, opts);
        exportStatus.Text = 'Export: Done';
        exportStatus.FontColor = green;

        if isfield(files, 'run') && files.run.outputExists
            if ~strcmpi(files.run.expectedOutput, pngPath)
                copyfile(files.run.expectedOutput, pngPath);
            end

            if exportProjectCheck.Value
                projectDir = uigetdir(fullfile(rootDir, 'exports'), 'Choose project export folder');
                if ~isequal(projectDir, 0)
                    copyProjectFiles(bufferDir, projectDir);
                end
            end

            statusLabel.Text = "Circos PNG exported: " + string(pngPath);
            uialert(fig, sprintf('Circos PNG exported:\n%s', pngPath), 'Circos export complete', 'Icon', 'success');
        else
            logFile = fullfile(bufferDir, 'circos_run_log.txt');
            if isfield(files, 'run')
                logFile = files.run.logFile;
            end
            statusLabel.Text = "Circos export failed or PNG was not found. See log: " + string(logFile);
            uialert(fig, sprintf('Circos export failed or PNG was not found.\n\nCheck log:\n%s', logFile), 'Circos export warning', 'Icon', 'warning');
        end
    end

    function pngPath = normalizePngPath(rawPath)
        pngPath = char(strtrim(string(rawPath)));
        if isempty(pngPath)
            pngPath = fullfile(rootDir, 'outputs', 'circos_output.png');
        end
        [p, n, e] = fileparts(pngPath);
        if isempty(e)
            e = '.png';
        end
        if isempty(p)
            p = fullfile(rootDir, 'outputs');
        end
        pngPath = fullfile(p, [n e]);
    end

    function copyProjectFiles(sourceDir, targetDir)
        if ~exist(targetDir, 'dir')
            mkdir(targetDir);
        end
        filesToCopy = dir(fullfile(sourceDir, '*'));
        for ii = 1:numel(filesToCopy)
            if filesToCopy(ii).isdir
                continue
            end
            copyfile(fullfile(sourceDir, filesToCopy(ii).name), fullfile(targetDir, filesToCopy(ii).name));
        end
    end

    function [matrix, sourceName] = readMatrixFromFile(full)
        matrix = [];
        [~, name, ext] = fileparts(full);
        sourceName = string([name ext]);
        switch lower(ext)
            case '.mat'
                s = load(full);
                vars = fieldnames(s);
                choices = vars(cellfun(@(v) isnumeric(s.(v)) && ismatrix(s.(v)) && size(s.(v),1) == size(s.(v),2), vars));
                if isempty(choices)
                    uialert(fig, 'No square numeric matrix found in MAT file.', 'Import failed');
                    return
                end
                if numel(choices) == 1
                    chosen = choices{1};
                else
                    idx = listdlg('PromptString', 'Choose matrix variable', 'SelectionMode', 'single', 'ListString', choices);
                    if isempty(idx)
                        return
                    end
                    chosen = choices{idx};
                end
                matrix = s.(chosen);
                sourceName = string(chosen) + " in " + string([name ext]);
            otherwise
                matrix = readmatrix(full);
        end
    end

    function matrix = normalizeBinaryMatrix(matrix)
        if ~ismatrix(matrix) || size(matrix, 1) ~= size(matrix, 2)
            uialert(fig, 'The connectivity matrix must be square, such as 16 x 16 or 160 x 160.', 'Invalid matrix');
            matrix = [];
            return
        end
        matrix(isnan(matrix)) = 0;
        if any(~ismember(unique(matrix(:)), [0; 1; false; true]))
            statusLabel.Text = 'Connectivity contained values beyond 0/1; nonzero entries were treated as 1.';
        end
        matrix = matrix ~= 0;
    end

    function summary = edgeGroupSummary()
        if isempty(edgeGroups)
            summary = table(string.empty(0,1), zeros(0,1), zeros(0,1), zeros(0,1), zeros(0,1), string.empty(0,1), zeros(0,1), false(0,1), ...
                'VariableNames', {'Name','R','G','B','Transparency','Connectivity','EdgeCount','Expanded'});
            return
        end
        n = numel(edgeGroups);
        summary = table('Size', [n 8], ...
            'VariableTypes', {'string','double','double','double','double','string','double','logical'}, ...
            'VariableNames', {'Name','R','G','B','Transparency','Connectivity','EdgeCount','Expanded'});
        for i = 1:n
            summary.Name(i) = edgeGroups(i).Name;
            summary.R(i) = edgeGroups(i).R;
            summary.G(i) = edgeGroups(i).G;
            summary.B(i) = edgeGroups(i).B;
            summary.Transparency(i) = edgeGroups(i).Transparency;
            summary.Connectivity(i) = edgeGroups(i).Connectivity;
            summary.EdgeCount(i) = height(edgeGroups(i).Edges);
            summary.Expanded(i) = edgeGroups(i).Expanded;
        end
    end

    function colors = edgeColorTable()
        summary = edgeGroupSummary();
        colors = summary(:, {'Name','R','G','B','Transparency'});
        colors.Properties.VariableNames{1} = 'GroupName';
    end

    function allEdges = collectAllEdges()
        allEdges = emptyEdgeTable();
        for i = 1:numel(edgeGroups)
            thisEdges = edgeGroups(i).Edges;
            thisEdges.GroupName(:) = edgeGroups(i).Name;
            allEdges = [allEdges; thisEdges]; %#ok<AGROW>
        end
    end

    function refreshAll(~, ~)
        nodeTable.Data = nodes;
        groupTable.Data = edgeGroupSummary();
        refreshDetails();
        refreshStatus();
    end

    function refreshDetails()
        if selectedGroup >= 1 && selectedGroup <= numel(edgeGroups) && edgeGroups(selectedGroup).Expanded
            detailTable.Data = edgeGroups(selectedGroup).Edges;
        else
            detailTable.Data = emptyEdgeTable();
        end
    end

    function refreshStatus()
        if isempty(nodes)
            nodeStatus.Text = 'Node: not loaded';
            nodeStatus.FontColor = gray;
        else
            nodeStatus.Text = sprintf('Node: Done (%d nodes)', height(nodes));
            nodeStatus.FontColor = green;
        end

        if isempty(edgeGroups)
            edgeStatus.Text = 'Edge groups: none';
            edgeStatus.FontColor = gray;
        else
            totalEdges = height(collectAllEdges());
            edgeStatus.Text = sprintf('Edge groups: Done (%d groups, %d edges)', numel(edgeGroups), totalEdges);
            edgeStatus.FontColor = green;
        end

        if isempty(nodes)
            workflowHint.Text = 'Next: import node definitions.';
        elseif isempty(edgeGroups)
            workflowHint.Text = 'Next: add one or more edge groups from 1/0 connectivity matrices.';
        else
            workflowHint.Text = 'Next: edit group colors, expand a group to inspect raw edges, then export.';
        end
    end

end

function groups = emptyEdgeGroups()
groups = struct('Name', {}, 'R', {}, 'G', {}, 'B', {}, 'Transparency', {}, 'Connectivity', {}, 'Edges', {}, 'Expanded', {});
end

function groups = appendEdgeGroup(groups, groupName, matrix, connectivityName, rgb, transparency)
edges = swiMatrixToEdges(matrix, 'Mode', 'binary', 'GroupName', groupName);
groups = appendEdgeGroupFromEdges(groups, groupName, edges, connectivityName, rgb, transparency);
end

function groups = appendEdgeGroupFromEdges(groups, groupName, edges, connectivityName, rgb, transparency)
edges.GroupName(:) = string(groupName);
newGroup = struct();
newGroup.Name = string(groupName);
newGroup.R = rgb(1);
newGroup.G = rgb(2);
newGroup.B = rgb(3);
newGroup.Transparency = transparency;
newGroup.Connectivity = string(connectivityName);
newGroup.Edges = edges;
newGroup.Expanded = false;
groups(end+1) = newGroup;
end

function edges = emptyEdgeTable()
edges = table(zeros(0,1), zeros(0,1), string.empty(0,1), zeros(0,1), false(0,1), ...
    'VariableNames', {'Source','Target','GroupName','Weight','Enabled'});
end
