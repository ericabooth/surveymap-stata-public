*! version 0.8.11  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! _sm_export -- the journal as a dataset or an Excel tracker.  Count and
*! percentage columns arrive numeric; text columns stay text.  The xlsx form
*! is the point: a three-sheet tracker (items, branch lanes, lane-by-item
*! cells) that field staff can sort and filter, and that can sit inside a
*! datadictionary workbook next to the codebook sheets.
*!
*! Formats: xlsx (default -- the tracker), dta, csv.  The format follows the
*! extension on saving() when format() is not given.  The xlsx sheets:
*!   sm_items     one row per mapped item: variable position varlabel
*!                n_asked n_answered pct_answered n_nonresp n_sysmiss gate
*!                gated_by flags.  The first column is named "variable" to
*!                match datadictionary's Variables-sheet key, so an
*!                Excel-side join is one VLOOKUP.
*!   sm_branches  one row per gate category: gatevar value label n pct pooled
*!   sm_flow      one row per lane x item cell: gatevar value item n_lane
*!                n_answered rate status
*! dta/csv write the whole (pruned) journal, typed.
*!
*! dictionary(dd.xlsx) writes the three sm_ sheets INTO an existing
*! datadictionary workbook via sheetreplace, leaving every other sheet alone;
*! it may not be combined with saving().  Pruning (prune/minn/maxcats/
*! noprune) is applied at read time by _sm_jprune, so the tracker can be cut
*! differently from the scan without a rescan.
*!
*! r(): r(file) r(journal) r(N_items) r(N_branches) r(N_cells) r(format)

program define _sm_export, rclass
    version 16
    syntax [anything(name=jspec)] [, Format(string) SAVing(string) replace ///
        DICTionary(string) PRUNE(real -1) MINN(integer -1)                 ///
        MAXCats(integer -1) NOPRUNE]

    _sm_isabs `"`macval(saving)'"' "" odd
    if r(odd) {
        di as err "surveymap export: saving() may not contain a backtick or a dollar sign followed by a letter"
        exit 198
    }
    if `"`saving'"' != "" & `"`dictionary'"' != "" {
        di as err "surveymap export: saving() and dictionary() may not be combined;"
        di as err "    dictionary() names the workbook the sheets are written into"
        exit 198
    }

    * ---- format: explicit, else the saving() extension, else xlsx --------
    local format = strlower("`format'")
    if inlist("`format'", "excel", "xls") local format "xlsx"
    local lo = strlower(`"`saving'"')
    local sext ""
    foreach e in dta csv xlsx {
        if substr(`"`lo'"', -strlen(".`e'"), .) == ".`e'" local sext "`e'"
    }
    if "`format'" != "" & "`sext'" != "" & "`sext'" != "`format'" {
        di as err "surveymap export: saving() names a .`sext' file, but format() asks for `format'"
        exit 198
    }
    if "`format'" == "" {
        if substr(`"`lo'"', -4, .) == ".dta"       local format "dta"
        else if substr(`"`lo'"', -4, .) == ".csv"  local format "csv"
        else if substr(`"`lo'"', -5, .) == ".xlsx" local format "xlsx"
        else if substr(`"`lo'"', -4, .) == ".xls"  local format "xlsx"
        else local format "xlsx"
    }
    if !inlist("`format'", "dta", "csv", "xlsx") {
        di as err "surveymap export: format() must be dta, csv, or xlsx"
        exit 198
    }
    if `"`dictionary'"' != "" & "`format'" != "xlsx" {
        di as err "surveymap export: dictionary() writes xlsx sheets,"
        di as err "    so format(`format') may not be combined with it"
        exit 198
    }

    * ---- which journal: explicit, else the last scan's, else the default -
    gettoken w1 rest : jspec
    if `"`w1'"' == "using" local jspec `"`rest'"'
    gettoken jfile : jspec
    if `"`jfile'"' == "" local jfile `"$SM_LASTJ"'
    if `"`jfile'"' == "" {
        capture confirm file "survey_journal.tsv"
        if !_rc local jfile "survey_journal.tsv"
    }
    if `"`jfile'"' == "" {
        di as err "surveymap: no journal to export."
        di as err "    Scan something first (surveymap [varlist]), or name a"
        di as err "    journal file on the command line."
        exit 601
    }
    capture confirm file `"`jfile'"'
    if _rc {
        di as err `"surveymap: journal `jfile' not found"'
        exit 601
    }

    * ---- output file ------------------------------------------------------
    if `"`dictionary'"' != "" {
        if strlower(substr(`"`dictionary'"', -5, .)) != ".xlsx" ///
            & strlower(substr(`"`dictionary'"', -4, .)) != ".xls" {
            local dictionary `"`dictionary'.xlsx"'
        }
        capture confirm file `"`dictionary'"'
        if _rc {
            di as err `"surveymap export: dictionary(`dictionary') not found;"'
            di as err "    run datadictionary, excel(...) first, or export without dictionary()"
            exit 601
        }
        local outfile `"`dictionary'"'
    }
    else {
        if `"`saving'"' == "" {
            local saving = cond("`format'" == "xlsx", ///
                "surveymap_tracker.xlsx", "surveymap_journal.`format'")
            * a default name is overwritten; a name you give needs replace
            local replace "replace"
        }
        if "`format'" == "xlsx" ///
            & strlower(substr(`"`saving'"', -5, .)) != ".xlsx" ///
            & strlower(substr(`"`saving'"', -4, .)) != ".xls" {
            local saving `"`saving'.xlsx"'
        }
        * save and export delimited add .dta or .csv to a name with no
        * extension; add it here so the message and r(file) name the file
        if inlist("`format'", "dta", "csv") {
            local base `"`saving'"'
            local p = max(strrpos(`"`base'"', "/"), strrpos(`"`base'"', char(92)))
            if `p' local base = substr(`"`base'"', `p' + 1, .)
            if strpos(`"`base'"', ".") == 0 local saving `"`saving'.`format'"'
        }
        * the journal is the input: never write the export over it
        _sm_isabs `"`saving'"' `"`jfile'"' `replace'
        if r(same) {
            di as err `"surveymap export: `saving' is the journal; give saving() another name"'
            exit 602
        }
        local outfile `"`saving'"'
        capture confirm file `"`outfile'"'
        if !_rc & "`replace'" == "" {
            di as err `"surveymap export: file `outfile' already exists; specify replace"'
            exit 602
        }
    }

    * ---- read-time prune, then load; the journal itself is never edited ---
    _sm_jprune using `"`jfile'"', prune(`prune') minn(`minn') ///
        maxcats(`maxcats') `noprune'
    local src `"`s(jfile)'"'

    tempname smexp smexpi smexpb smexpf
    frame create `smexp'
    local bad = 0
    frame `smexp' {
        quietly import delimited `"`src'"', delimiter(tab) varnames(1) encoding("utf-8") ///
            stringcols(_all) bindquote(nobind) clear
        capture confirm variable class
        if _rc local bad = 1
        capture confirm variable gatevar
        if _rc local bad = 1
    }
    if `bad' {
        frame drop `smexp'
        di as err `"surveymap: `jfile' is not a surveymap journal"'
        exit 459
    }

    frame `smexp' {
        quietly count if class == "item"
        local nitems = r(N)
        quietly count if class == "cat"
        local nbranch = r(N)
        quietly count if class == "cell"
        local ncell = r(N)
        quietly count
        local N = r(N)

        if "`format'" != "xlsx" {
            * numbers as numbers; "." was the journal's missing all along
            foreach v in seq position n_asked n_answered n_nonresp ///
                n_sysmiss pct_answered rate gate pooled       ///
                w_asked w_answered pct_answered_w {
                capture confirm variable `v'
                if !_rc quietly destring `v', replace force
            }
            if "`format'" == "dta" quietly save `"`outfile'"', `replace'
            else quietly export delimited using `"`outfile'"', `replace'
        }
    }

    if "`format'" == "xlsx" {
        * Stata 19 writes the first sheet of a workbook whose path holds a
        * non-ASCII character but cannot reopen it for the next one (r(603);
        * plain export excel fails the same way).  Such a workbook is built
        * under an ASCII temporary name and copied into place at the end.
        local xfinal `"`outfile'"'
        if ustrlen(`"`outfile'"') != strlen(`"`outfile'"') {
            tempfile xtmp
            local outfile `"`xtmp'.xlsx"'
            if `"`dictionary'"' != "" copy `"`xfinal'"' `"`outfile'"'
        }
        * first sheet may take -replace-; later sheets need -sheetreplace-
        * and no -replace-.  Into a datadictionary workbook every sheet is
        * -sheetreplace-, so its own sheets survive.
        local sh1opt `"`replace'"'
        if `"`dictionary'"' != "" local sh1opt "sheetreplace"

        * ---- sm_items: the tracker rows, keyed "variable" -----------------
        frame copy `smexp' `smexpi'
        frame `smexpi' {
            quietly keep if class == "item"
            rename var variable
            rename vallabel varlabel
            foreach v in position n_asked n_answered pct_answered ///
                n_nonresp n_sysmiss gate {
                quietly destring `v', replace force
            }
            foreach v in varlabel gated_by flags {
                quietly replace `v' = "" if `v' == "."
            }
            quietly keep variable position varlabel n_asked n_answered ///
                pct_answered n_nonresp n_sysmiss gate gated_by flags
            order variable position varlabel n_asked n_answered ///
                pct_answered n_nonresp n_sysmiss gate gated_by flags
            quietly export excel using `"`outfile'"', sheet("sm_items") ///
                firstrow(variables) `sh1opt'
        }
        frame drop `smexpi'

        * ---- sm_branches: one row per gate category ------------------------
        frame copy `smexp' `smexpb'
        frame `smexpb' {
            quietly keep if class == "cat"
            rename vallabel label
            rename n_asked n
            rename pct_answered pct
            foreach v in n pct pooled {
                quietly destring `v', replace force
            }
            quietly replace label = "" if label == "."
            quietly keep gatevar value label n pct pooled
            order gatevar value label n pct pooled
            if _N > 0 {
                quietly export excel using `"`outfile'"', ///
                    sheet("sm_branches") firstrow(variables) sheetreplace
            }
            else {
                * no gates journaled: a header-only sheet keeps the
                * three-sheet contract (putexcel creates a missing sheet)
                capture putexcel set `"`outfile'"', sheet("sm_branches") modify open
                capture putexcel A1 = "gatevar" B1 = "value" C1 = "label" ///
                    D1 = "n" E1 = "pct" F1 = "pooled"
                capture putexcel save
            }
        }
        frame drop `smexpb'

        * ---- sm_flow: one row per lane x item cell -------------------------
        frame copy `smexp' `smexpf'
        frame `smexpf' {
            quietly keep if class == "cell"
            rename var item
            rename n_asked n_lane
            foreach v in n_lane n_answered rate {
                quietly destring `v', replace force
            }
            quietly replace status = "" if status == "."
            quietly keep gatevar value item n_lane n_answered rate status
            order gatevar value item n_lane n_answered rate status
            if _N > 0 {
                quietly export excel using `"`outfile'"', sheet("sm_flow") ///
                    firstrow(variables) sheetreplace
            }
            else {
                capture putexcel set `"`outfile'"', sheet("sm_flow") modify open
                capture putexcel A1 = "gatevar" B1 = "value" C1 = "item" ///
                    D1 = "n_lane" E1 = "n_answered" F1 = "rate" G1 = "status"
                capture putexcel save
            }
        }
        frame drop `smexpf'

        * a bold header row on each sheet, so it reads as a table; no harm
        * done if this Stata cannot style cells
        * each sheet's own header width: sm_items 11 columns, sm_branches
        * 6, sm_flow 7 (styling empty cells makes import excel read them
        * back as extra variables)
        foreach sh in sm_items sm_branches sm_flow {
            local hc = cond("`sh'" == "sm_items", "K", cond("`sh'" == "sm_branches", "F", "G"))
            capture putexcel set `"`outfile'"', sheet("`sh'") modify
            if !_rc {
                capture putexcel A1:`hc'1, bold
                capture putexcel clear
            }
        }
        if `"`xfinal'"' != `"`outfile'"' {
            copy `"`outfile'"' `"`xfinal'"', replace
            capture erase `"`outfile'"'
            local outfile `"`xfinal'"'
        }
    }
    frame drop `smexp'

    * the journal is often an absolute path, so it gets a line of its own
    di as txt "surveymap export: `nitems' items"
    di as txt "               from " as res `"`jfile'"'
    di as txt "               to " as res `"`outfile'"'
    if "`format'" == "xlsx" {
        di as txt "               sheets: sm_items (`nitems'), sm_branches (`nbranch'), sm_flow (`ncell')"
        if `"`dictionary'"' != "" ///
            di as txt "               inside the datadictionary workbook; its own sheets untouched"
    }
    else di as txt "               `N' journal rows, typed"

    return local file    `"`outfile'"'
    return local journal `"`jfile'"'
    return local format  "`format'"
    return scalar N_items    = `nitems'
    return scalar N_branches = `nbranch'
    return scalar N_cells    = `ncell'
end
