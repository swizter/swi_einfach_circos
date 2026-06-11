function result = swiRunCircos(confFile, outputDir, opts)
%SWIRUNCIRCOS Call Perl/Circos if a Circos path is provided.

if ~isfield(opts, 'circosBin') || strlength(string(opts.circosBin)) == 0
    error('swiRunCircos:MissingCircosBin', 'opts.circosBin is required to run Circos.');
end

if ~isfield(opts, 'outputFile') || strlength(string(opts.outputFile)) == 0
    opts.outputFile = "circos_output.png";
end

cmd = sprintf('cd /d "%s" && "%s" "%s" -conf "%s" -outputdir "%s" -outputfile "%s"', ...
    outputDir, opts.perlBin, opts.circosBin, confFile, outputDir, opts.outputFile);

[status, output] = system(cmd);
logFile = fullfile(outputDir, 'circos_run_log.txt');
fid = fopen(logFile, 'w');
if fid >= 0
    cleanup = onCleanup(@() fclose(fid));
    fprintf(fid, 'Command:\n%s\n\nOutput:\n%s\n', cmd, output);
    clear cleanup
end

expectedOutput = fullfile(outputDir, opts.outputFile);
result = struct('status', status, 'output', output, 'command', cmd, ...
    'logFile', logFile, 'expectedOutput', expectedOutput, ...
    'outputExists', isfile(expectedOutput));

if status ~= 0
    warning('swiRunCircos:CircosFailed', 'Circos returned status %d.\n%s', status, output);
end

end
