function swiWriteNodeFile(nodes, nodeFile, opts)
%SWIWRITENODEFILE Write Circos karyotype-like node file.

fid = fopen(nodeFile, 'w');
if fid < 0
    error('swiWriteNodeFile:OpenFailed', 'Cannot open node file: %s', nodeFile);
end
cleanup = onCleanup(@() fclose(fid));

for i = 1:height(nodes)
    id = sprintf('%s%d', char(opts.nodePrefix), nodes.Index(i));
    label = char(nodes.Label(i));
    rgb = sprintf('%d,%d,%d', round(nodes.R(i)), round(nodes.G(i)), round(nodes.B(i)));
    fprintf(fid, 'chr - %s %s 0 %d %s\n', id, label, opts.nodeLength, rgb);
end

end

