function tw1_run_logged(scriptName, logFile)
%TW1_RUN_LOGGED  Run a script and save everything it prints to a log file.
%   TW1_RUN_LOGGED(scriptName, logFile) runs the script in the base
%   workspace inside evalc, so the complete command-window output is
%   captured (diary does not work when MATLAB is driven through the MCP
%   server). The log gets a header (date, MATLAB version, script) and a
%   footer (wall-clock time, status). If the script errors, the full error
%   report is logged and the error is rethrown afterwards.
%
%   Example:
%       tw1_run_logged("M0_baseline", "results\M0\M0_baseline_log.txt")

arguments
    scriptName (1,1) string
    logFile    (1,1) string
end

% milestone scripts live in scripts/ and call tw1_setup (project root): make both visible
projRoot = fileparts(mfilename("fullpath"));
addpath(projRoot, fullfile(projRoot, "scripts"));
scriptPath = string(which(scriptName));
if scriptPath == ""
    error("tw1_run_logged:notFound", "Script %s not found on the path.", scriptName);
end

started = datetime("now");
t0 = tic;
inner = "try, run('" + scriptPath + "'); tw1LogFailed__ = false; " + ...
        "catch tw1LogErr__, tw1LogFailed__ = true; " + ...
        "disp(getReport(tw1LogErr__, 'extended', 'hyperlinks', 'off')); end";
evalin("base", "tw1LogOut__ = evalc(""" + inner + """);");
out    = string(evalin("base", "tw1LogOut__"));
failed = evalin("base", "tw1LogFailed__");
evalin("base", "clear tw1LogOut__ tw1LogFailed__ tw1LogErr__");
elapsed = toc(t0);

% remove MATLAB hyperlink markup so the log is plain text
out = regexprep(out, "<a [^>]*>(.*?)</a>", "$1");

status = "OK";
if failed, status = "FAILED"; end
header = sprintf("=== %s | started %s | MATLAB %s ===\n", scriptName, ...
    string(started, "yyyy-MM-dd HH:mm:ss"), version);
footer = sprintf("\n=== finished | wall clock %.1f s | status %s ===\n", elapsed, status);
txt = header + out + footer;

logDir = fileparts(logFile);
if logDir ~= "" && ~isfolder(logDir), mkdir(logDir); end
fid = fopen(logFile, "w", "n", "UTF-8");
fprintf(fid, "%s", txt);
fclose(fid);
fprintf("%s", txt);

if failed
    error("tw1_run_logged:scriptFailed", "%s failed; see %s", scriptName, logFile);
end
end
