function P = tw1_setup(milestone)
%TW1_SETUP  Common setup for every SON Team Work 1 script.
%   P = TW1_SETUP(milestone) adds the project folders to the MATLAB path,
%   redirects Simulink build artefacts (generated C code, accelerator mex,
%   slprj) to the project's cache\ folder, and creates results\<milestone>\.
%   Returns a struct with the paths used.
%
%   cache\ is machine-specific and regenerable: it is excluded from git
%   (.gitignore) and can be deleted at any time.
%
%   Example:  P = tw1_setup("M0");

arguments
    milestone (1,1) string = "scratch"
end

P.root    = string(fileparts(mfilename("fullpath")));
P.course  = fullfile(P.root, "reinforcementlearning_course_files");
P.scripts = fullfile(P.root, "scripts");   % milestone scripts (M<k>_*.m, F_*.m)
P.results = fullfile(P.root, "results", milestone);
P.cache   = fullfile(P.root, "cache");

addpath(P.root, P.course, P.scripts);
if ~isfolder(P.results), mkdir(P.results); end
if ~isfolder(P.cache),   mkdir(P.cache);   end
Simulink.fileGenControl("set", "CacheFolder", P.cache, ...
    "CodeGenFolder", P.cache, "createDir", true);
end
