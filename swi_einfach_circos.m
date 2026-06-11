function app = swi_einfach_circos()
%SWI_EINFACH_CIRCOS Start the SWI Einfach Circos GUI.
%
% Run this command from MATLAB after changing to the project folder:
%
%   swi_einfach_circos

rootDir = fileparts(mfilename('fullpath'));
addpath(genpath(rootDir));

CircosBuilderApp();

if nargout > 0
    app = [];
end

end
