function opts = swiDefaultOptions()
%SWIDEFAULTOPTIONS Default options for SWI Einfach Circos.

opts.nodeLength = 1000000;
opts.edgeStart = 20000;
opts.edgeEnd = 800000;
opts.nodePrefix = "hs";
opts.defaultNodeColor = [180 180 180];
opts.defaultEdgeColor = [0 0 255];
opts.defaultEdgeTransparency = 0.3;
opts.edgeRadius = "0.99r";
opts.edgeStrokeColor = "vdgray";
opts.edgeStrokeThickness = "2";
opts.ideogramRadius = "0.80r";
opts.ideogramThickness = "60p";
opts.labelSize = 40;
opts.labelRadius = "1r+10p";
opts.defaultSpacing = "0.0001r";
opts.groupSpacing = "100r";
opts.wrapSpacing = false;
opts.outputFile = "circos_output.png";
opts.circosBin = "";
opts.perlBin = "perl";
opts.runCircos = false;
opts.edgeGroupColors = table(string.empty(0,1), zeros(0,1), zeros(0,1), zeros(0,1), ...
    zeros(0,1), 'VariableNames', {'GroupName','R','G','B','Transparency'});

end
