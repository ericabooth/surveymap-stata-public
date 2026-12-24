# Notes on Stata programming from mergemap and surveymap

1. Compound quotes: never expand a macro holding a lone quote char inside
   `"..."'; a stray `" or "' nests/closes and dies "too few quotes" r(132).
   Compare characters with substr(...) == char(96)+char(34) at expression
   level.  Scanner-style placeholder swaps must placeholder backtick, dollar
   AND the apostrophe.
2. -args cond label- splits parenthesized expressions at spaces: callers pass
   `=(expr)' pre-evaluated.
3. `frame F: local x `"`=var[i]'"'` expands =var[i] in the CURRENT frame and
   yields empty; use  frame F: local x = var[i]
4. frget silently skips a DESTINATION name starting with "_" (rc 0, nothing
   created).  Link frames by a generated row id, plain names (sm_row).
5. You cannot -frame drop- the frame you are inside (r(119)); set a flag,
   leave the block, then drop and exit.
6. Mata string literals have NO escapes: "\\" is two backslashes; use
   char(92).  No backticks or dollars inside mata blocks in ados.
7. import delimited varnames(1) silently renames a reserved-word header
   (using -> v9).  No reserved words as journal columns; read by name.
8. Journal fixtures in do-files: write backtick/quote chars with
   file write fh "save " _char(96) "hold" _char(39) _n   (a `=char(96)'
   inside a quoted string is re-scanned by the macro expander and collapses).
9. export excel: first sheet may take -replace-, later sheets need
   -sheetreplace- and NO -replace-.  putexcel set ..., modify + bold for
   header rows, always behind capture.
10. Absolute paths: leading "/" OR leading backslash (UNC \\server\share,
    root-relative \dir) OR drive letter colon.  Both separators when
    splitting basenames: max(strrpos(s,"/"), strrpos(s,char(92))).
11. In batch mode c(mode)=="batch": no auto-open of HTML.  _sm_open shells
    open/winexec cmd /c start/xdg-open on c(os); path travels in a global so
    the SMCL {stata} directive holds no quote, space or colon.
12. syntax [if] validates the expression against the data in memory -- do
    not declare [if] for expressions meant for a journal; parse by hand if
    ever needed.
13. Never build an option list with a leading comma and then append it after
    another comma.
14. tempfile names are session-reused; a mkdir on a tempfile path needs
    retry suffixes.
15. -datasignature-/-cf- across .dta writes: header timestamps differ at
    minute resolution; never byte-compare .dta files.
16. Test assertions on HTML: <title> hover text keeps full phrases; assert
    drawn text with ">text" (inside a <text> element), not bare substrings.
17. Declare version 16 in every program, and test each release on the Stata
    versions it supports.
18. Value labels and variable labels belong to a DATASET, not to a session.
    A gate banded inside frame _smwork has its label only there, so
    `: value label x`, `: label lblname #` and `: variable label x` must all
    run inside the frame or they come back empty (or r(111) for a derived
    column that exists only in the copy).
19. -xtile- creates its own variable and refuses one that already exists;
    do not pre-generate the destination the way -replace- patterns suggest.
20. -confirm number- rejects extended missings (.a to .z).  Accept a
    refusal code with regexm(code, "^\.[a-z]$") OR confirm number, not
    confirm number alone.
21. Mermaid sibling-subgraph order is NOT controllable and NOT portable.
    Whether the layout engine keeps or reverses declaration order depends on
    the graph (a merge target changes it) and on the renderer: mermaid-cli
    11.16.0 and GitHub lay the SAME file out in opposite orders.  Do not
    compensate for one of them; declare lane 1 first, label every lane, and
    say in the docs that the HTML map and the twoway figure are the ones
    whose lane order is guaranteed because we lay them out ourselves.
22. A count is not comparable across respondents that skip logic asked
    different numbers of questions.  Anything respondent-level that counts
    items has to be divided by the items THAT respondent was asked, with
    system-missing (never shown) out of both numerator and denominator.
23. A mermaid subgraph's own `direction` is ignored the moment ANY node in
    it links outside the subgraph.  Every surveymap lane links out twice (up
    to the gate, down to the merge), so a per-lane direction line has no
    effect: the same map with the line present, absent, or set to the opposite
    direction renders byte-identical PNG and SVG on mermaid-cli 11.16.0.
24. Only a mermaid node ID named `end` breaks a flowchart; a quoted LABEL of
    "end" is fine, including immediately before a subgraph's closing `end`.
    The invariant that keeps this safe is that item names reach labels only,
    never IDs (ids are machine-generated n1 / n2v1), and labels are always
    quoted.  Do not relax either half.
25. `n1---o3` with no spaces is lexed as the `---o` circle-edge into a new
    node "3", not as a link to o3.  surveymap emits `-->` with spaces, so it
    is safe; anything that ever emits the bare `---` form must space it.
26. rankSpacing is NOT a free win.  Tightening it from 50 to 35 takes ~12% off
    the printed height, but on a map with lane subgraphs it pulls the fan
    edges down through the lane titles, drawing a line through
    "gate = category - n".  Judge legibility as well as pixel height.
27. Check every citation against its source.  The 59-study meta-analysis of
    nonresponse bias is Groves and Peytcheva (2008); the finding that the
    nonresponse rate explains 11% of the variance in bias is Groves (2006),
    across 235 estimates in 30 studies.
28. -graph export- to PNG can return 198 ("failed to export to the specified
    format") and leave a zero-byte file, for a graph that exports to SVG and
    PDF without complaint.  Observed on macOS console-mode (batch) Stata with
    text-heavy immediate-plot graphs (many text() elements over scatteri,
    pci, pcarrowi), at any item count.  The same twoway command rebuilt at
    the top level of a fresh session usually exports fine, and a graph save'd
    copy of the refused graph stays refused after graph use in a new session,
    so the refusal travels with the serialized graph rather than with the
    session.  The renderer writes the vector file first, traps the PNG, and on
    a Mac builds the PNG from a PDF with sips.  GUI Stata reports
    c(os) = "MacOSX" but the console build reports "Unix", so a Mac test that
    must work in batch mode reads c(machine_type) instead.
29. -import delimited- GUESSES the encoding when none is named, and a
    mostly-ASCII journal with a few UTF-8 labels can read back as latin1,
    exploding every curly quote into mojibake.  Every journal read carries
    encoding("utf-8") explicitly.
30. substr()/strlen() count BYTES.  Truncating label text with them can split
    a multibyte character and leave an invalid byte in the page.  Label cuts
    go through usubstr()/ustrlen()/ustrrpos(); cuts at ASCII delimiters found
    by strpos() are safe because the delimiter is single-byte.
31. No apostrophe in a journal flags string.  The text passes through macro
    quoting in every reader, and a lone quote ends the run there.  A test
    file should print a completion line, so that a run that stops early is
    not read as a pass.
32. Stata resolves an ado under PLUS by its FIRST character: surveymap.ado
    in plus/s/, but _sm_paths.ado in plus/_/.  Helpers copied into plus/s/
    are not used: which surveymap finds the new main file while every _sm_
    helper still loads from plus/_/.  Copy underscore files to plus/_/, and
    check with  which _sm_paths  rather than  ls.
33. Subprograms defined inside surveymap.ado are NOT callable from another
    ado file, even while surveymap is loaded (empirical: program list says
    not found).  A helper .ado that needs _sm_wrow or _sm_wsum carries its
    own copy (_smp_wrow in _sm_paths.ado, _srf_ helpers in
    _sm_renderflow.ado).
34. Never compare data against a MACRO copy of a tabulated value.  -local
    rv = R[1,1]- keeps 16 significant digits; a float code like .1 needs
    17 to round-trip, so -if v == `rv'- matches NOBODY and every .1/.2/.3
    respondent silently pools into "other" with rc 0.  Compare against the
    matrix element directly (v == R[1,1] evaluates exactly, and matrices
    are visible inside frame prefixes); derive display text with
    strofreal(R[1,1], "%12.0g").
