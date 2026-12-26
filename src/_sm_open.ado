*! version 0.8.11  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _sm_open -- open a file surveymap just wrote, using the operating system's
*! own handler.  Called from the click-to-run link that -surveymap draw- prints
*! after writing an HTML page.
*!
*! The link is a {stata ...} link that runs a Stata command, and the command
*! opens the file with a shell call, so the operating system picks the
*! application that shows it on macOS, Windows, and Linux.

program define _sm_open
    version 16
    gettoken f 0 : 0, parse(",")
    local f = subinstr(`"`f'"', `"""', "", .)
    local f = strtrim(`"`f'"')
    if `"`f'"' == "" local f `"$SM_LASTOUT"'
    if `"`f'"' == "" {
        di as err "surveymap: nothing to open yet"
        exit 198
    }
    capture confirm file `"`f'"'
    if _rc {
        di as err `"surveymap: `f' not found"'
        exit 601
    }
    * absolute path, so the handler resolves it whatever the working directory.
    _sm_isabs `"`f'"'
    local f `"`r(path)'"'
    if !r(abs) local f `"`c(pwd)'/`f'"'
    local q = char(34)
    if "`c(os)'" == "MacOSX" {
        shell open `q'`f'`q'
    }
    else if "`c(os)'" == "Windows" {
        winexec cmd /c start "" `q'`f'`q'
    }
    else {
        shell xdg-open `q'`f'`q' &
    }
end
