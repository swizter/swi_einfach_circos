function swiWritePaintConf(nodes, edgeFiles, confFile, opts)
%SWIWRITEPAINTCONF Write a Circos configuration file.

fid = fopen(confFile, 'w');
if fid < 0
    error('swiWritePaintConf:OpenFailed', 'Cannot open conf file: %s', confFile);
end
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, '<<include etc/colors_fonts_patterns.conf>>\n');
fprintf(fid, '<<include etc/housekeeping.conf>>\n');
fprintf(fid, '<image>\n');
fprintf(fid, '<<include etc/image.conf>>\n');
fprintf(fid, '24bit = yes\n');
fprintf(fid, '</image>\n\n');

fprintf(fid, 'karyotype = node_auto.txt\n');
fprintf(fid, 'chromosome_units = %d\n', opts.nodeLength);
fprintf(fid, 'chromosomes_display_default = yes\n\n');

fprintf(fid, '<links>\n');
for i = 1:height(edgeFiles)
    transparency = edgeFiles.Transparency(i);
    if isnan(transparency)
        transparency = 0;
    end
    transparency = max(0, min(1, transparency));
    rgba = sprintf('%d,%d,%d,%.3f', ...
        round(edgeFiles.R(i)), round(edgeFiles.G(i)), round(edgeFiles.B(i)), transparency);
    fprintf(fid, '<link>\n');
    fprintf(fid, 'file = %s\n', edgeFiles.FileName(i));
    fprintf(fid, 'z = 100\n');
    fprintf(fid, 'radius = %s\n', opts.edgeRadius);
    fprintf(fid, 'ribbon = yes\n');
    fprintf(fid, 'flat = yes\n');
    fprintf(fid, 'stroke_color = %s\n', opts.edgeStrokeColor);
    fprintf(fid, 'stroke_thickness = %s\n', opts.edgeStrokeThickness);
    fprintf(fid, 'color = %s\n', rgba);
    fprintf(fid, 'crest = 1\n');
    fprintf(fid, 'bezier_radius = 0r\n');
    fprintf(fid, 'bezier_radius_purity = 0.5\n');
    fprintf(fid, '</link>\n\n');
end
fprintf(fid, '</links>\n\n');

fprintf(fid, '<ideogram>\n');
fprintf(fid, '<spacing>\n');
fprintf(fid, 'default = %s\n', opts.defaultSpacing);
writeGroupSpacing(fid, nodes, opts);
fprintf(fid, '</spacing>\n\n');
fprintf(fid, 'radius = %s\n', opts.ideogramRadius);
fprintf(fid, 'thickness = %s\n', opts.ideogramThickness);
fprintf(fid, 'fill = yes\n');
fprintf(fid, 'stroke_color = black\n');
fprintf(fid, 'stroke_thickness = 1p\n\n');
fprintf(fid, 'show_label = yes\n');
fprintf(fid, 'label_font = default\n');
fprintf(fid, 'label_radius = %s\n', opts.labelRadius);
fprintf(fid, 'label_size = %d\n', opts.labelSize);
fprintf(fid, 'label_parallel = no\n');
fprintf(fid, '</ideogram>\n');

end


function writeGroupSpacing(fid, nodes, opts)
groups = nodes.Group;
for i = 1:(height(nodes)-1)
    if groups(i) ~= groups(i+1)
        fprintf(fid, '<pairwise %s%d %s%d>\n', char(opts.nodePrefix), nodes.Index(i), char(opts.nodePrefix), nodes.Index(i+1));
        fprintf(fid, 'spacing = %s\n', opts.groupSpacing);
        fprintf(fid, '</pairwise>\n');
    end
end
if isfield(opts, 'wrapSpacing') && opts.wrapSpacing && height(nodes) > 1
    fprintf(fid, '<pairwise %s%d %s%d>\n', char(opts.nodePrefix), nodes.Index(1), char(opts.nodePrefix), nodes.Index(end));
    fprintf(fid, 'spacing = %s\n', opts.groupSpacing);
    fprintf(fid, '</pairwise>\n');
end
end
