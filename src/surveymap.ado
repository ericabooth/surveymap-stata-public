*! version 0.8.11  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036
*! surveymap: map how respondents moved through a survey
*!
*! The data in memory are a survey: one row per respondent, one column per
*! item, columns in questionnaire order.  surveymap reads them (it never
*! changes them), works out who was asked each item, who answered, who was
*! routed around it by skip logic, and who declined, and writes a journal.
*! Everything else -- the receipt, the HTML map, the mermaid text, the Excel
*! tracker -- is built from that journal.
*!
*! Routing is read from the responses, not from a questionnaire spec: a
*! category whose respondents almost all have a system missing on a later
*! item, while the other categories answered it, was routed around that item.
*! The receipt says so once, because an item that a category happened not to
*! answer looks the same in the data.
*!
*! Subcommands: (bare) = scan, paths, draw, band, export, receipt, demo, clear.
*! See proto/JOURNAL_SCHEMA.md in the GitHub repository for the 20-column
*! journal contract.

program define surveymap, rclass
    version 16

    * ---- which subcommand ------------------------------------------------
    gettoken sub rest : 0, parse(" ,")
    local sub = strtrim(`"`sub'"')
    if `"`sub'"' == "scan" local 0 `"`rest'"'
    else if inlist(`"`sub'"', "draw", "band", "paths", "export", "receipt", "demo", "clear") {
        * pass the rest of the line through untouched: never rebuild an
        * option list with a leading comma and then append it after another
        if `"`sub'"' == "draw" {
            capture which _sm_draw
            if _rc {
                di as err "surveymap draw needs _sm_draw.ado, which is not installed."
                di as err "    Reinstall the package to get the drawings."
                exit 601
            }
            _sm_draw `macval(rest)'
            return add
            exit
        }
        if `"`sub'"' == "band" {
            capture which _sm_renderband
            if _rc {
                di as err "surveymap band needs _sm_renderband.ado, which is not installed."
                di as err "    Reinstall the package to get the band chart."
                exit 601
            }
            * band, like draw, falls back on the journal the last scan wrote
            local 0 `"`macval(rest)'"'
            gettoken bfile brest : 0, parse(" ,")
            local bfile = strtrim(`"`bfile'"')
            if `"`bfile'"' == "" | substr(`"`bfile'"', 1, 1) == "," {
                local brest `"`macval(rest)'"'
                local bfile `"$SM_LASTJ"'
                if `"`bfile'"' == "" {
                    di as err "surveymap band: no journal given and none remembered"
                    di as err "    run a scan first, or name the journal file"
                    exit 198
                }
            }
            confirm file `"`bfile'"'
            _sm_renderband using `"`bfile'"' `macval(brest)'
            return add
            exit
        }
        if `"`sub'"' == "paths" {
            capture which _sm_paths
            if _rc {
                di as err "surveymap paths needs _sm_paths.ado, which is not installed."
                di as err "    Reinstall the package to get the response-flow view."
                exit 601
            }
            _sm_paths `macval(rest)'
            return add
            exit
        }
        if `"`sub'"' == "export" {
            capture which _sm_export
            if _rc {
                di as err "surveymap export needs _sm_export.ado, which is not installed."
                di as err "    Reinstall the package to get the tracker."
                exit 601
            }
            _sm_export `macval(rest)'
            return add
            exit
        }
        if `"`sub'"' == "receipt" {
            local 0 `"`rest'"'
            syntax anything(name=jfile id="journal file")
            gettoken jfile : jfile
            confirm file `"`jfile'"'
            _sm_receipt using `"`jfile'"'
            _sm_isabs `"`jfile'"'
            local jabs `"`r(path)'"'
            if !r(abs) local jabs `"`c(pwd)'/`jabs'"'
            global SM_LASTJ `"`jabs'"'
            return local journal `"`jfile'"'
            exit
        }
        if `"`sub'"' == "demo" {
            _sm_demo `rest'
            if `"`demojournal'"' != "" {
                return local journal `"`demojournal'"'
            }
            exit
        }
        * clear
        global SM_LASTJ ""
        global SM_LASTOUT ""
        di as txt "surveymap: the remembered journal is forgotten; no file was touched"
        exit
    }

    * ---- scan (the default) ----------------------------------------------
    syntax [varlist(default=none)] [if] [in] [pw] [,                       ///
        BRanch(string asis) out(string) NONresponse(string)                ///
        PROFile(string asis) REFusedcode(string) DKcode(string)             ///
        EXclude(varlist) NOSTRings VERify(string)                          ///
        PRUNE(real 5) MINN(integer 30) MAXCats(integer 6)                  ///
        RESPonses(integer 0)                                               ///
        DETect(numlist min=2 max=2) NOAUTOdetect NORECeipt NOPRUNE replace]
    _sm_isabs `"`macval(out)'"' "" odd
    if r(odd) {
        di as err "surveymap: out() may not contain a backtick or a dollar sign followed by a letter"
        exit 198
    }

    * responses(k) turns the linear map into a path with visible splits: each
    * item box also shows its k most common answers, with their shares among
    * the people the item was put to.  A survey without skip logic otherwise
    * draws as a featureless chain of boxes.
    if `responses' < 0 | `responses' > 8 {
        di as err "responses(): give a whole number from 1 to 8"
        di as err "    responses(3) shows each item's three most common answers"
        exit 198
    }

    * the weight, when one is given, counts respondents the way a weighted
    * estimate would.  Both counts are journaled: the unweighted one describes
    * the people interviewed, the weighted one describes the estimate.
    local wvar ""
    if `"`weight'"' != "" {
        local wvar = subinstr(`"`exp'"', "=", "", .)
        local wvar = strtrim(`"`wvar'"')
        capture confirm numeric variable `wvar'
        if _rc {
            di as err "surveymap: the weight must be one numeric variable"
            di as err "    surveymap [pweight=w1], ..."
            exit 198
        }
        * an abbreviated name is written out, so the item list can leave it out
        unab wvar : `wvar'
    }

    if _N == 0 {
        di as err "surveymap: no data in memory"
        di as err "    load a survey (one row per respondent) and try again,"
        di as err "    or run {stata surveymap demo} to see it work"
        exit 2000
    }
    if `prune' < 0 | `prune' > 100 {
        di as err "prune() is a percentage between 0 and 100"
        exit 198
    }
    if `minn' < 0 {
        di as err "minn() must be 0 or more"
        exit 198
    }
    if `maxcats' < 1 {
        di as err "maxcats() must be 1 or more"
        exit 198
    }
    local dlow  = 2
    local dhigh = 50
    if `"`detect'"' != "" {
        local dlow  : word 1 of `detect'
        local dhigh : word 2 of `detect'
        if `dlow' < 0 | `dlow' > 100 | `dhigh' < 0 | `dhigh' > 100 {
            di as err "detect() takes two percentages between 0 and 100"
            exit 198
        }
        if `dlow' >= `dhigh' {
            di as err "detect(): the first threshold must be below the second"
            di as err "    detect(2 50) reads: routed when a lane answers at most 2%"
            di as err "    while the other lanes answer at least 50%"
            exit 198
        }
    }
    if "`noprune'" != "" {
        * recorded as the default a later draw or export inherits; the
        * journal always holds every category either way
        local prune = 0
        local minn = 0
        local maxcats = 9999
    }
    * the default journal is the package's own scratch: a second scan
    * overwrites it, the way the help's Quick start reads.  A journal you
    * name with out() is yours, and needs replace.
    if `"`out'"' == "" {
        local out "survey_journal.tsv"
        local replace "replace"
    }
    if strlower(substr(`"`out'"', -4, .)) != ".tsv" local out `"`out'.tsv"'
    capture confirm file `"`out'"'
    if !_rc & "`replace'" == "" {
        di as err `"file `out' already exists; specify replace"'
        exit 602
    }
    if `"`verify'"' != "" {
        capture confirm file `"`verify'"'
        if _rc {
            di as err `"surveymap verify: `verify' not found"'
            exit 601
        }
        _sm_isabs `"`out'"' `"`verify'"' `replace'
        if r(same) {
            di as err `"surveymap: `out' is the verify() file; give out() another name"'
            exit 198
        }
    }

    * ---- the items, in dataset column order ------------------------------
    * a varlist selects WHICH items to map, not what order the questionnaire
    * ran in: the model is that columns run left to right
    if `"`varlist'"' == "" unab vlist : _all
    else {
        unab allv : _all
        local vlist ""
        foreach v of local allv {
            local hit : list v in varlist
            if `hit' local vlist `"`vlist' `v'"'
        }
        local vlist = strtrim(`"`vlist'"')
    }
    * a survey file carries columns that are not questions: record ids, the
    * sample frame, interviewer admin, verbatim text.  Mapping them adds
    * columns to the picture without adding structure to it.
    if `"`exclude'"' != "" {
        local keepv ""
        foreach v of local vlist {
            local hit : list v in exclude
            if !`hit' local keepv `"`keepv' `v'"'
        }
        local vlist = strtrim(`"`keepv'"')
    }
    if "`nostrings'" != "" {
        local keepv ""
        foreach v of local vlist {
            capture confirm numeric variable `v'
            if !_rc local keepv `"`keepv' `v'"'
        }
        local vlist = strtrim(`"`keepv'"')
    }
    * the weight is a property of the respondent, not an answer
    if `"`wvar'"' != "" {
        local keepv ""
        foreach v of local vlist {
            if "`v'" != "`wvar'" local keepv `"`keepv' `v'"'
        }
        local vlist = strtrim(`"`keepv'"')
    }

    local K : word count `vlist'
    if `K' == 0 {
        di as err "surveymap: no items to map"
        if `"`exclude'"' != "" | "`nostrings'" != "" {
            di as err "    exclude() and nostrings left nothing to map"
        }
        exit 198
    }

    * pathway 2 of the syntax: an if/in restriction traces one subgroup
    * through the whole questionnaire.  The expression is journaled so every
    * rendering can say whose path it shows.
    local scopetxt = strtrim(`"`if' `in'"')

    marksample touse, novarlist
    quietly count if `touse'
    local N = r(N)
    if `N' == 0 {
        di as err "surveymap: no observations in scope"
        exit 2000
    }

    * ---- nonresponse codes -----------------------------------------------
    * extended missings (.a to .z) always count as nonresponse; nonresponse()
    * adds coded values a survey writes in the answer itself, like 98 and 99
    local nrcodes ""
    if `"`nonresponse'"' != "" {
        capture numlist `"`nonresponse'"'
        if _rc {
            di as err `"nonresponse(): could not read "`nonresponse'""'
            di as err "    give the coded values, for example nonresponse(98 99)"
            exit 198
        }
        local nrcodes `"`r(numlist)'"'
    }

    * ---- gates -----------------------------------------------------------
    local ngdecl = 0
    local declared ""
    local skipgates ""
    if `"`branch'"' != "" {
        * plain quotes, not compound: a compound-quoted value inside an
        * -asis- option nests and dies "too few quotes" r(132).  A branch
        * spec never contains a quote character, and _sm_branch strips the
        * pair it receives.
        _sm_branch , spec("`branch'")
        local ngdecl = `s(n)'
        local declared `"`s(gates)'"'
        local skipgates `"`s(skipped)'"'
        forvalues i = 1/`ngdecl' {
            local gv`i' `"`s(gate`i')'"'
            local gk`i' `"`s(vals`i')'"'
            local gr`i' `"`s(rule`i')'"'
            local gp`i' `"`s(parm`i')'"'
        }
        * a declared gate that is not among the mapped items cannot be drawn
        forvalues i = 1/`ngdecl' {
            local hit : list gv`i' in vlist
            if !`hit' {
                di as err "branch(`gv`i''): that variable is not among the items"
                di as err "    being mapped; add it to the varlist, or drop it from branch()"
                exit 198
            }
        }
    }

    * ---- work in a frame copy: the user's data are never touched ---------
    tempvar tflag
    quietly gen byte `tflag' = `touse'
    tempname smwork
    frame put `vlist' `tflag' `wvar', into(`smwork')
    frame `smwork' {
        quietly keep if `tflag'
        quietly drop `tflag'
    }

    * the weighted scope total, which every item row reports as w_asked
    local WTOT "."
    if "`wvar'" != "" {
        frame `smwork' {
            _sm_wsum "`wvar'" "1"
            local WTOT "`s(o)'"
        }
    }

    * A value such as .1 stored as float is not the .1 a macro holds, so an
    * item with fractional codes is held as double at its displayed value in
    * the working copy; every comparison with a code or a break then finds
    * its respondents.  The journal reports the type the item has in your data.
    local types ""
    frame `smwork' {
        foreach v of local vlist {
            local ty : type `v'
            local types "`types' `ty'"
            if !inlist("`ty'", "float", "double") continue
            quietly count if `v' != int(`v') & !missing(`v')
            if r(N) == 0 continue
            tempvar dv
            quietly gen double `dv' = `v'
            quietly replace `dv' = real(strofreal(`v', "%16.0g")) if !missing(`v')
            quietly replace `dv' = real(strofreal(`v', "%9.0g")) ///
                if !missing(`v') & float(real(strofreal(`v', "%9.0g"))) == `v'
            * recast would read a backtick in the variable label as a macro
            mata: _sm_vl = st_varlabel("`v'")
            quietly recast double `v'
            mata: st_varlabel("`v'", _sm_vl)
            mata: mata drop _sm_vl
            quietly replace `v' = `dv'
            quietly drop `dv'
        }
    }

    * ---- a derived condition, built in the frame copy only --------------
    * profile() splits the map by something the respondent DID rather than by
    * an answer they gave, so an analyst can ask what the path looks like for
    * the people who left a lot of items blank.  The count runs over the
    * items each respondent was actually ASKED: an item a skip routed around
    * is not in the denominator, because counting it would make a
    * well-behaved respondent on a long branch look like a bad one.
    local profnote ""
    if `"`profile'"' != "" {
        _sm_profile , spec("`profile'")
        local prule   `"`s(rule)'"'
        local pkind   `"`s(kind)'"'
        local pband   `"`s(band)'"'
        local pparm   `"`s(parm)'"'
        local pvname  `"`s(vname)'"'
        local pvlab   `"`s(vlab)'"'
        local pdeflt  `"`s(deflt)'"'
        local pcaveat `"`s(caveat)'"'

        * refused and dontknow need the survey's own codes named, because no
        * two survey houses agree on them and guessing would be a fabrication
        if inlist("`prule'", "refused", "dontknow") {
            local pcode `"`refusedcode'"'
            local pcname "refusedcode"
            if "`prule'" == "dontknow" {
                local pcode `"`dkcode'"'
                local pcname "dkcode"
            }
            if `"`pcode'"' == "" {
                di as err "profile(`prule'): say which code the survey uses"
                di as err "    `pcname'() takes an extended missing or a number,"
                di as err "    for example `pcname'(.b) or `pcname'(99)"
                exit 198
            }
            * an extended missing is the usual way a survey stores a
            * refusal, and -confirm number- does not accept one, so the two
            * forms are checked separately
            local pcok = 0
            if regexm(`"`pcode'"', "^\.[a-z]$") local pcok = 1
            else {
                capture confirm number `pcode'
                if !_rc local pcok = 1
            }
            if !`pcok' {
                di as err `"`pcname': "`pcode'" is not a value"'
                di as err "    give an extended missing such as .b, or a code such as 99"
                exit 198
            }
        }

        frame `smwork' {
            capture confirm variable `pvname'
            if !_rc {
                di as err "profile(): `pvname' is already a column in the data"
                di as err "    rename it, so the derived condition has a name of its own"
                exit 198
            }
            * Three tallies, walked once over the items.  A system missing
            * means the item was never put in front of this respondent, so it
            * is in neither the numerator nor the denominator; every other
            * kind of blank means the respondent saw the question and did not
            * answer it.
            tempvar pnum pden ppos
            quietly gen int `pnum' = 0
            quietly gen int `pden' = 0
            quietly gen int `ppos' = 0
            local ppo = 0
            local plastnum = 0
            foreach v of local vlist {
                local ++ppo
                capture confirm numeric variable `v'
                if _rc continue
                local plastnum = `ppo'
                local nrexp "0"
                foreach c of local nrcodes {
                    local nrexp `"`nrexp' | `v' == `c'"'
                }
                * asked: the item was shown at all
                quietly replace `pden' = `pden' + 1 if `v' != .
                * answered: a real value that is not a nonresponse code
                quietly replace `ppos' = `ppo' if !missing(`v') & !(`nrexp')
                if "`prule'" == "declined" {
                    quietly replace `pnum' = `pnum' + 1 ///
                        if (missing(`v') & `v' != .) | (!missing(`v') & (`nrexp'))
                }
                else if "`prule'" == "answered" | "`prule'" == "asked" {
                    quietly replace `pnum' = `pnum' + 1 if !missing(`v') & !(`nrexp')
                }
                else if inlist("`prule'", "refused", "dontknow") {
                    quietly replace `pnum' = `pnum' + 1 if `v' == `pcode'
                }
            }
            if "`pkind'" == "share" {
                * a respondent the routing never asked anything has no share:
                * they get their own lane rather than a made-up zero
                quietly gen double `pvname' = 100 * `pnum' / `pden' if `pden' > 0
            }
            else if "`prule'" == "asked"    quietly gen int `pvname' = `pden'
            else if "`prule'" == "breakoff" {
                quietly gen int `pvname' = `ppos' if `ppos' > 0
            }
            else quietly gen int `pvname' = `pnum'
            label variable `pvname' `"`pvlab'"'
        }

        * the condition is the first thing the map splits on, because it is a
        * property of the whole interview rather than of one question
        local vlist `"`pvname' `vlist'"'
        local K = `K' + 1
        forvalues i = `ngdecl'(-1)1 {
            local j = `i' + 1
            local gv`j' `"`gv`i''"'
            local gk`j' `"`gk`i''"'
            local gr`j' `"`gr`i''"'
            local gp`j' `"`gp`i''"'
        }
        local gv1 `"`pvname'"'
        local gk1 ""
        local gr1 `"`pband'"'
        if "`pkind'" != "share" local pcount_`: list posof "`pvname'" in vlist' = 1
        if "`pkind'" == "share" local pshare_`: list posof "`pvname'" in vlist' = 1
        * Where a respondent stopped only has one boundary that is not a
        * judgement call: did they reach the last item or not.  Quartiles of
        * a stopping position put most of a finished survey in one band and
        * say nothing.
        if "`prule'" == "breakoff" & `pdeflt' == 1 {
            local pband "cut"
            local pparm = `plastnum'
            local gr1 "cut"
            local gp1 = `plastnum'
            local pstop_`: list posof "`pvname'" in vlist' = 1
        }
        local gp1 `"`pparm'"'
        local ++ngdecl
        local declared `"`pvname' `declared'"'
        local profnote `"`pvname' is derived: `pvlab' -- `pcaveat'"'
        if `pdeflt' == 1 & "`pkind'" == "share" {
            local profnote `"`profnote'; the default splits at zero only, because any other threshold is a decision about what counts as a lot; set your own with profile(`prule' = cut(10 25))"'
        }
        else if `pdeflt' == 1 {
            local profnote `"`profnote'; bands are the default `pband'(`pparm'), set your own with profile(`prule' = cut(...))"'
        }
        * A lane defined by something the respondent did is not a population
        * subgroup, so a weighted percentage inside it describes the weighted
        * sample and not a population quantity.
        if "`wvar'" != "" {
            local profnote `"`profnote'; this lane is defined by behaviour in the survey, so a weighted figure inside it describes the weighted sample, not a population subgroup"'
        }
    }

    * ---- band any continuous gate, in the frame copy only ---------------
    * A cut point is a decision, so the user names it; there is no default.
    * Nobody is dropped: values below the first break form the first band and
    * values at or above the last form the top one, which is the deliberate
    * opposite of -egen cut, at()- and is what keeps lanes a partition.
    local bandnote ""
    forvalues i = 1/`ngdecl' {
        if `"`gr`i''"' == "" continue
        local g `"`gv`i''"'
        local lblname "_smband`i'"
        frame `smwork' {
            tempvar bd
            capture label drop `lblname'
            * a code named in nonresponse() is not a value of the item, so it
            * goes in no band; the derived profile() variable has no codes
            if "`g'" != "`pvname'" {
                foreach c of local nrcodes {
                    quietly replace `g' = .z if `g' == `c'
                }
            }
            quietly count if `g' != int(`g') & !missing(`g')
            local whole = (r(N) == 0)
            if `"`gr`i''"' == "cut" {
                quietly gen byte `bd' = .
                local br `"`gp`i''"'
                local nb : word count `br'
                local b1 : word 1 of `br'
                quietly replace `bd' = 1 if `g' < `b1' & !missing(`g')
                local b1lab "under `b1'"
                if "`pcount_`: list posof "`g'" in vlist''" == "1" {
                    local b1lab = cond(`b1' == 1, "none", "fewer than `b1'")
                }
                if "`pshare_`: list posof "`g'" in vlist''" == "1" {
                    * the default share split sits just above zero, so the
                    * two lanes are "did this at all" and "did not"
                    local b1lab = cond(`b1' <= 0.001, "none", ///
                        "under " + string(`b1', "%9.0g") + "%")
                }
                if "`pstop_`: list posof "`g'" in vlist''" == "1" local b1lab "stopped before the end"
                label define `lblname' 1 `"`b1lab'"', modify
                forvalues j = 2/`nb' {
                    local lo : word `=`j'-1' of `br'
                    local hi : word `j' of `br'
                    quietly replace `bd' = `j' if `g' >= `lo' & `g' < `hi'
                    local top = `hi' - 1
                    local isint = (`whole' & `hi' == int(`hi') & `lo' == int(`lo'))
                    local txt = cond(`isint', "`lo' to `top'", "`lo' to under `hi'")
                    if "`pshare_`: list posof "`g'" in vlist''" == "1" {
                        local txt = string(`lo', "%9.0g") + " to under " + ///
                            string(`hi', "%9.0g") + "%"
                    }
                    label define `lblname' `j' `"`txt'"', modify
                }
                local bk : word `nb' of `br'
                quietly replace `bd' = `=`nb'+1' if `g' >= `bk' & !missing(`g')
                local bklab "`bk' and over"
                if "`pshare_`: list posof "`g'" in vlist''" == "1" {
                    local bklab = cond(`bk' <= 0.001, "at least one", ///
                        string(`bk', "%9.0g") + "% and over")
                }
                if "`pstop_`: list posof "`g'" in vlist''" == "1" local bklab "reached the last item"
                label define `lblname' `=`nb'+1' `"`bklab'"', modify
                local bandnote `"`bandnote'`=cond(`"`bandnote'"' == "", "", "; ")'`g' banded at `br'"'
                if "`pshare_`: list posof "`g'" in vlist''" == "1" & `nb' == 1 & `bk' <= 0.001 {
                    local bandnote `"`bandnote'`=cond(`"`bandnote'"' == "", "", "")' (split at zero only)"'
                }
            }
            else {
                local nq `"`gp`i''"'
                capture confirm variable `bd'
                if !_rc quietly drop `bd'
                quietly xtile `bd' = `g' if !missing(`g'), nquantiles(`nq')
                forvalues j = 1/`nq' {
                    quietly summarize `g' if `bd' == `j', meanonly
                    if r(N) > 0 {
                        local lo = r(min)
                        local hi = r(max)
                        if !`whole' {
                            local lo = strtrim(string(`lo', "%9.0g"))
                            local hi = strtrim(string(`hi', "%9.0g"))
                        }
                        * a count can pile up on one value, and "12 to 12" is
                        * a band label that makes a reader look twice
                        local qlab = cond(`lo' == `hi', "`lo'", "`lo' to `hi'")
                        if "`pshare_`: list posof "`g'" in vlist''" == "1" {
                            local qlab = string(`lo', "%9.1f") + " to " + ///
                                string(`hi', "%9.1f") + "%"
                            if `lo' == `hi' local qlab = string(`lo', "%9.1f") + "%"
                        }
                        label define `lblname' `j' `"`qlab'"', modify
                    }
                    else label define `lblname' `j' "band `j' (empty)", modify
                }
                local bandnote `"`bandnote'`=cond(`"`bandnote'"' == "", "", "; ")'`g' cut into `nq' equal-sized bands"'
            }
            * the banded values stand in for the item inside this copy only
            * a declined answer keeps its own code; only the values are banded
            quietly replace `bd' = `g' if missing(`g')
            quietly replace `g' = `bd'
            label values `g' `lblname'
        }
        * from here on the item holds band numbers, never coded nonresponse
        local isband_`: list posof "`g'" in vlist' = 1
        * the keep list, if any, refers to band numbers
        local str_`: list posof "`g'" in vlist' = 0
    }

    * ---- per item: answered / nonresponse / system missing ---------------
    local pos = 0
    foreach v of local vlist {
        local ++pos
        local p_`: list posof "`v'" in vlist' = `pos'
        local item`pos' `"`v'"'
        frame `smwork' {
            local isstr = 0
            capture confirm numeric variable `v'
            if _rc local isstr = 1
            local ty : type `v'
            if `isstr' {
                * a blank string cannot say whether it was never shown or was
                * left empty; it is counted as not shown, and the help says so
                quietly count if trim(`v') != ""
                local ans = r(N)
                local nr  = 0
                local sys = `N' - `ans'
                _sm_wsum "`wvar'" `"trim(`v') != """'
                local wans "`s(o)'"
            }
            else {
                local nrexp "0"
                if "`isband_`pos''" != "1" {
                    foreach c of local nrcodes {
                        local nrexp `"`nrexp' | `v' == `c'"'
                    }
                }
                quietly count if !missing(`v') & !(`nrexp')
                local ans = r(N)
                quietly count if (missing(`v') & `v' != .) | (!missing(`v') & (`nrexp'))
                local nr = r(N)
                quietly count if `v' == .
                local sys = r(N)
                _sm_wsum "`wvar'" `"!missing(`v') & !(`nrexp')"'
                local wans "`s(o)'"
            }
        }
        local a_`: list posof "`v'" in vlist' = `ans'
        local wa_`: list posof "`v'" in vlist' "`wans'"
        local r_`: list posof "`v'" in vlist' = `nr'
        local s_`: list posof "`v'" in vlist' = `sys'
        local t_`: list posof "`v'" in vlist' `"`ty'"'
        if "`v'" != "`pvname'" {
            local t_`: list posof "`v'" in vlist' : word `=`pos' - ("`pvname'" != "")' of `types'
        }
        local str_`: list posof "`v'" in vlist' = `isstr'
        frame `smwork': local vlb : variable label `v'
        * a backtick or a dollar sign in a label would be read as a macro
        mata: st_local("vlb", subinstr(subinstr(subinstr(st_local("vlb"), char(96), char(39)), char(34), char(39)), char(36), char(7)))
        * Stata cannot read a quoted text that opens with an apostrophe and has a
        * closing parenthesis later, so there the apostrophe is a curly one
        mata: st_local("vlb", substr(st_local("vlb"), 1, 1) == char(39) & strpos(st_local("vlb"), ")") ? uchar(8217) + substr(st_local("vlb"), 2, .) : st_local("vlb"))
        local lab_`: list posof "`v'" in vlist' `"`vlb'"'
        if `"`lab_`: list posof "`v'" in vlist''"' == "" local lab_`: list posof "`v'" in vlist' `"`v'"'
    }

    * ---- conservation --------------------------------------------------
    * every respondent in scope lands in exactly one of the three states at
    * every item, so the three counts must add to the scope.  Checked rather
    * than assumed: a silent arithmetic slip here would draw a map that looks
    * right and is not.
    local nbal = 0
    local balbad ""
    foreach v of local vlist {
        local vsum = `a_`: list posof "`v'" in vlist'' + `r_`: list posof "`v'" in vlist'' + `s_`: list posof "`v'" in vlist''
        if `vsum' != `N' {
            local ++nbal
            if `nbal' <= 3 {
                local balbad `"`balbad'`=cond(`"`balbad'"' == "", "", "; ")'`v' `vsum' vs `N'"'
            }
        }
    }

    * ---- gate candidates for detection ------------------------------------
    * numeric, more than one and not too many distinct answers, and a
    * position before the item it might route around
    local cands ""
    if "`noautodetect'" == "" {
        local cap3 = `maxcats' * 3
        foreach v of local vlist {
            if `str_`: list posof "`v'" in vlist'' continue
            frame `smwork' {
                quietly levelsof `v' if !missing(`v'), local(lv)
            }
            local nlv : word count `lv'
            if `nlv' >= 2 & `nlv' <= `cap3' local cands `"`cands' `v'"'
        }
        local cands = strtrim(`"`cands'"')
    }
    * declared gates are always candidates for the gated_by column, so the
    * receipt can say who was routed around an item even when the gate was
    * named rather than found
    foreach g of local declared {
        local hit : list g in cands
        if !`hit' & !`str_`: list posof "`g'" in vlist'' local cands `"`cands' `g'"'
    }
    local cands = strtrim(`"`cands'"')

    * ---- detect routing ---------------------------------------------------
    * category v of gate g routes around item i when the lane answers at most
    * dlow% while the rest of g's answered categories answer at least dhigh%
    foreach v of local vlist {
        local gb_`: list posof "`v'" in vlist' ""
        local reach_`: list posof "`v'" in vlist' ""
    }
    foreach g of local cands {
        local routed_`: list posof "`g'" in vlist' = 0
        frame `smwork' {
            quietly levelsof `g' if !missing(`g'), local(gvals_`: list posof "`g'" in vlist')
        }
        foreach v of local vlist {
            if `p_`: list posof "`v'" in vlist'' <= `p_`: list posof "`g'" in vlist'' continue
            if "`v'" == "`g'" continue
            local hits ""
            foreach c of local gvals_`: list posof "`g'" in vlist' {
                frame `smwork' {
                    quietly count if `g' == `c'
                    local nlane = r(N)
                    if `nlane' == 0 continue
                    if `str_`: list posof "`v'" in vlist'' quietly count if `g' == `c' & trim(`v') != ""
                    else quietly count if `g' == `c' & !missing(`v')
                    local ain = r(N)
                    quietly count if `g' != `c' & !missing(`g')
                    local nout = r(N)
                    if `str_`: list posof "`v'" in vlist'' quietly count if `g' != `c' & !missing(`g') & trim(`v') != ""
                    else quietly count if `g' != `c' & !missing(`g') & !missing(`v')
                    local aout = r(N)
                }
                if `nlane' == 0 | `nout' == 0 continue
                local rin  = 100 * `ain'  / `nlane'
                local rout = 100 * `aout' / `nout'
                if `rin' <= `dlow' & `rout' >= `dhigh' {
                    local hits `"`hits' `c'"'
                    local routed_`: list posof "`g'" in vlist' = `routed_`: list posof "`g'" in vlist'' + `nlane'
                }
            }
            if `"`hits'"' != "" {
                local hits = strtrim(`"`hits'"')
                local one `"`g'==`hits'"'
                local gb_`: list posof "`v'" in vlist' `"`gb_`: list posof "`v'" in vlist''`=cond(`"`gb_`: list posof "`v'" in vlist''"' == "", "", "; ")'`one'"'
                local reach_`: list posof "`g'" in vlist' = `p_`: list posof "`v'" in vlist''
            }
        }
    }

    * ---- which gates get drawn --------------------------------------------
    local drawn ""
    local autonote ""
    if `ngdecl' > 0 {
        forvalues i = 1/`ngdecl' {
            local drawn `"`drawn' `gv`i''"'
        }
        local drawn = strtrim(`"`drawn'"')
    }
    else if "`noautodetect'" == "" {
        * the two gates that route around the most respondents
        local best1 ""
        local best2 ""
        local n1 = 0
        local n2 = 0
        foreach g of local cands {
            if `routed_`: list posof "`g'" in vlist'' > `n1' {
                local best2 `"`best1'"'
                local n2 = `n1'
                local best1 `"`g'"'
                local n1 = `routed_`: list posof "`g'" in vlist''
            }
            else if `routed_`: list posof "`g'" in vlist'' > `n2' {
                local best2 `"`g'"'
                local n2 = `routed_`: list posof "`g'" in vlist''
            }
        }
        * keep them in questionnaire order
        foreach v of local vlist {
            if "`v'" == "`best1'" | "`v'" == "`best2'" {
                if `routed_`: list posof "`v'" in vlist'' > 0 local drawn `"`drawn' `v'"'
            }
        }
        local drawn = strtrim(`"`drawn'"')
        if `"`drawn'"' != "" {
            local autonote `"gates found in the data: `drawn'; name your own with branch()"'
        }
    }
    local NG : word count `drawn'

    * ---- segments ----------------------------------------------------------
    * A gate's lanes cover the items it routes around, so declaring a gate
    * shows you what that gate decides wherever those items sit.  An item
    * routed by two gates belongs to the nearer one, which keeps lanes from
    * nesting: every item is in at most one gate's segment.  A gate that
    * routes nothing (party on a survey with no party filter) still earns
    * lanes: it takes the run of unclaimed items up to the next gate, which
    * is how you read answer rates by party across the rest of the survey.
    * drawn is put in questionnaire order first, so "the next gate" means
    * the next one to the right.
    local ordered ""
    foreach v of local vlist {
        local hit : list v in drawn
        if `hit' local ordered `"`ordered' `v'"'
    }
    local drawn = strtrim(`"`ordered'"')

    foreach v of local vlist {
        local owner_`: list posof "`v'" in vlist' ""
        local opos_`: list posof "`v'" in vlist' = 0
    }
    foreach v of local vlist {
        if `"`gb_`: list posof "`v'" in vlist''"' == "" continue
        local rest `"`gb_`: list posof "`v'" in vlist''"'
        while `"`rest'"' != "" {
            local q = strpos(`"`rest'"', "; ")
            if `q' {
                local one = substr(`"`rest'"', 1, `q' - 1)
                local rest = substr(`"`rest'"', `q' + 2, .)
            }
            else {
                local one `"`rest'"'
                local rest ""
            }
            local e = strpos(`"`one'"', "==")
            if !`e' continue
            local gname = strtrim(substr(`"`one'"', 1, `e' - 1))
            local hit : list gname in drawn
            if `hit' & `p_`: list posof "`gname'" in vlist'' > `opos_`: list posof "`v'" in vlist'' {
                local owner_`: list posof "`v'" in vlist' `"`gname'"'
                local opos_`: list posof "`v'" in vlist' = `p_`: list posof "`gname'" in vlist''
            }
        }
    }
    local gi = 0
    foreach g of local drawn {
        local ++gi
        local gname`gi' `"`g'"'
        local seg`gi' ""
        foreach v of local vlist {
            if `"`owner_`: list posof "`v'" in vlist''"' == "`g'" local seg`gi' `"`seg`gi'' `v'"'
        }
        local seg`gi' = strtrim(`"`seg`gi''"')
    }
    * a gate that routes nothing takes the unclaimed run up to the next gate
    local gi = 0
    foreach g of local drawn {
        local ++gi
        if `"`seg`gi''"' != "" continue
        local nxt = `K'
        local seen = 0
        foreach h of local drawn {
            if `p_`: list posof "`h'" in vlist'' > `p_`: list posof "`g'" in vlist'' & !`seen' {
                local nxt = `p_`: list posof "`h'" in vlist'' - 1
                local seen = 1
            }
        }
        forvalues p = `=`p_`: list posof "`g'" in vlist'' + 1'/`nxt' {
            local it `"`item`p''"'
            if `"`it'"' == "" continue
            if "`it'" == "`g'" continue
            if `"`owner_`: list posof "`it'" in vlist''"' != "" continue
            local seg`gi' `"`seg`gi'' `it'"'
        }
        local seg`gi' = strtrim(`"`seg`gi''"')
    }

    * ---- write the journal -------------------------------------------------
    * written under a temporary name and copied into place when complete, so
    * a scan that stops early leaves the earlier journal as it was
    tempname JH
    tempfile jtmp
    quietly file open `JH' using `"`jtmp'"', write text replace
    file write `JH' "seq" _tab "class" _tab "var" _tab "position" _tab      ///
        "vallabel" _tab "value" _tab "gatevar" _tab "n_asked" _tab          ///
        "n_answered" _tab "n_nonresp" _tab "n_sysmiss" _tab                 ///
        "pct_answered" _tab "rate" _tab "status" _tab "gate" _tab           ///
        "gated_by" _tab "pooled" _tab "type" _tab "severity" _tab "flags"   ///
        _tab "w_asked" _tab "w_answered" _tab "pct_answered_w" _n

    local seq = 0
    * survey row: the scan's settings travel with the journal, so a later
    * draw can say what the defaults were
    local ++seq
    local nrtxt = cond(`"`nrcodes'"' == "", "none", `"`nrcodes'"')
    local sflags "prune=`prune' minn=`minn' maxcats=`maxcats' dlow=`dlow' dhigh=`dhigh' nonresp=`nrtxt'"
    if `"`autonote'"' != "" local sflags `"`sflags'; `autonote'"'
    if `"`bandnote'"' != "" local sflags `"`sflags'; `bandnote'"'
    if `"`profnote'"' != "" local sflags `"`sflags'; `profnote'"'
    if `"`scopetxt'"' != "" local sflags `"`sflags'; scope: `scopetxt'"'
    if `responses' > 0 {
        * no apostrophe in a flags string: the journal text passes through
        * macro quoting in every reader, and a lone quote breaks it there
        local sflags `"`sflags'; responses=`responses' (top answers per item, shares of those shown)"'
    }
    if `"`skipgates'"' != "" local sflags `"`sflags'; skipped `skipgates'"'
    if `nbal' == 0 {
        local sflags `"`sflags'; balance ok: answered + declined + not shown = `N' at every item"'
    }
    else {
        local itemw "items"
        if `nbal' == 1 local itemw "item"
        local sflags `"`sflags'; !! balance failed at `nbal' `itemw': `balbad'"'
    }
    _sm_wrow `JH' `seq' survey "." `K' "." "." "." `N' "." "." "." "." "." ///
        "." "." "." "." "." note `"`sflags'"' `"`WTOT'"' "." "."

    * item rows
    foreach v of local vlist {
        local ++seq
        local pct = string(100 * `a_`: list posof "`v'" in vlist'' / `N', "%9.1f")
        local isg = 0
        local hit : list v in drawn
        if `hit' local isg = 1
        local st = cond(`"`gb_`: list posof "`v'" in vlist''"' == "", "open", "gated")
        local sev "note"
        local fl "."
        if `a_`: list posof "`v'" in vlist'' == 0 {
            local sev "warn"
            local fl "!! nobody answered this item"
        }
        else if `s_`: list posof "`v'" in vlist'' == `N' {
            local sev "warn"
            local fl "!! nobody was shown this item"
        }
        if "`v'" == "`pvname'" {
            local fl `"derived: `pvlab', counted over the items each respondent was asked"'
        }
        local gbv = cond(`"`gb_`: list posof "`v'" in vlist''"' == "", ".", `"`gb_`: list posof "`v'" in vlist''"')
        local pctw "."
        if "`wvar'" != "" & "`WTOT'" != "." & "`WTOT'" != "0" {
            local pctw = string(100 * real("`wa_`: list posof "`v'" in vlist''") / real("`WTOT'"), "%9.1f")
        }
        _sm_wrow `JH' `seq' item `"`v'"' `p_`: list posof "`v'" in vlist'' `"`lab_`: list posof "`v'" in vlist''"' "." "."     ///
            `N' `a_`: list posof "`v'" in vlist'' `r_`: list posof "`v'" in vlist'' `s_`: list posof "`v'" in vlist'' `"`pct'"' "." `"`st'"' `isg'      ///
            `"`gbv'"' "." `"`t_`: list posof "`v'" in vlist''"' `"`sev'"' `"`fl'"'                    ///
            `"`WTOT'"' `"`wa_`: list posof "`v'" in vlist''"' `"`pctw'"'
    }

    * response rows: each item's answer distribution, for the path view.
    * The denominator is the people the item was put to (answered plus
    * declined), so an item's response shares, its pooled remainder and its
    * declined share add to 100 within the box.  ALL values are journaled with
    * a pooled marker, the same convention as gate categories, up to a hard
    * cap of 30 distinct values: an item with more than 30 (age in years) is
    * skipped with a note, because it needs banding, not a longer list.
    if `responses' > 0 {
        foreach v of local vlist {
            if `str_`: list posof "`v'" in vlist'' continue
            local shown = `a_`: list posof "`v'" in vlist'' + `r_`: list posof "`v'" in vlist''
            if `shown' == 0 continue
            * a nonresponse code is counted as declined, so it is not an answer
            local nrexp "0"
            if "`isband_`: list posof "`v'" in vlist''" != "1" {
                foreach c of local nrcodes {
                    local nrexp `"`nrexp' | `v' == `c'"'
                }
            }
            if `a_`: list posof "`v'" in vlist'' == 0 continue
            tempname RF RR
            capture frame `smwork': tab `v' if !missing(`v') & !(`nrexp'), matcell(`RF') matrow(`RR')
            if _rc | r(r) > 30 {
                local ++seq
                _sm_wrow `JH' `seq' note `"`v'"' `p_`: list posof "`v'" in vlist'' "." "." `"`v'"' "."  ///
                    "." "." "." "." "." "." "." "." "." "." note              ///
                    `"responses: `v' has more than 30 distinct answers; band it with branch(`v' = cut(...)) or leave it to the count line"'
                continue
            }
            local nr = r(r)
            * rank the values by count so the top responses(k) stay unpooled
            forvalues i = 1/`nr' {
                local rn`i' = `RF'[`i', 1]
            }
            forvalues i = 1/`nr' {
                local rk`i' = 1
                forvalues j = 1/`nr' {
                    if `rn`j'' > `rn`i'' | (`rn`j'' == `rn`i'' & `j' < `i') {
                        local rk`i' = `rk`i'' + 1
                    }
                }
            }
            frame `smwork': local rvl : value label `v'
            forvalues i = 1/`nr' {
                * value comparisons and text go through the matrix element,
                * never a macro copy: a macro keeps 16 digits and a float
                * code like .1 needs 17 to round-trip
                local vtxt = strofreal(`RR'[`i', 1], "%12.0g")
                local dec ""
                if `"`rvl'"' != "" & `RR'[`i', 1] == int(`RR'[`i', 1]) ///
                    & abs(`RR'[`i', 1]) < 2147483620 {
                    local iv = int(`RR'[`i', 1])
                    frame `smwork': capture local dec : label `rvl' `iv', strict
                }
                mata: st_local("dec", subinstr(subinstr(subinstr(st_local("dec"), char(96), char(39)), char(34), char(39)), char(36), char(7)))
                * Stata cannot read a quoted text that opens with an apostrophe and has a
                * closing parenthesis later, so there the apostrophe is a curly one
                mata: st_local("dec", substr(st_local("dec"), 1, 1) == char(39) & strpos(st_local("dec"), ")") ? uchar(8217) + substr(st_local("dec"), 2, .) : st_local("dec"))
                if `"`dec'"' == "" local dec "`vtxt'"
                local pooled "."
                if `rk`i'' > `responses' local pooled "1"
                local pct = string(100 * `rn`i'' / `shown', "%9.1f")
                frame `smwork' {
                    _sm_wsum "`wvar'" `"`v' == `RR'[`i', 1]"'
                    local wrn "`s(o)'"
                }
                local ++seq
                _sm_wrow `JH' `seq' resp `"`v'"' `p_`: list posof "`v'" in vlist'' `"`dec'"'          ///
                    `"`vtxt'"' `"`v'"' `rn`i'' "." "." "." `"`pct'"' "."   ///
                    "." "." "." `"`pooled'"' "." note "." `"`wrn'"' "." "."
            }
        }
    }

    * category and cell rows, gate by gate
    foreach g of local drawn {
        * which categories are lanes: the declared keep list, or all of them
        local keep ""
        forvalues i = 1/`ngdecl' {
            if "`gv`i''" == "`g'" local keep `"`gk`i''"'
        }
        local cats `"`gvals_`: list posof "`g'" in vlist''"'
        * a hard cap so a mis-declared gate cannot write thousands of rows
        local ncats : word count `cats'
        local capped = 0
        if `ncats' > 30 {
            local capped = 1
            * the 30 lanes are the categories branch() names, then the first
            * of the rest; everyone else goes in the other lane
            local pick : list cats & keep
            foreach c of local cats {
                local pick : list pick | c
            }
            local cats2 ""
            forvalues kk = 1/30 {
                local cats2 `"`cats2' `: word `kk' of `pick''"'
            }
            local cats : list cats & cats2
            local ocond "!missing(`g')"
            foreach c of local cats {
                local ocond `"`ocond' & `g' != `c'"'
            }
            di as txt "surveymap: `g' has `ncats' categories; 30 are mapped, and the rest are in the other lane"
        }
        local lanevals ""
        foreach c of local cats {
            if `"`keep'"' != "" {
                local hit : list c in keep
                if !`hit' continue
            }
            local lanevals `"`lanevals' `c'"'
        }
        local lanevals = strtrim(`"`lanevals'"')
        * categories the user did not keep still get a row, marked so a
        * reader can fold them; the journal keeps every category
        local allrows `"`cats'"'

        frame `smwork': local vlbl : value label `g'
        foreach c of local allrows {
            local dec ""
            frame `smwork' {
                quietly count if `g' == `c'
                local nc = r(N)
                _sm_wsum "`wvar'" "`g' == `c'"
                local wnc "`s(o)'"
                * a value label belongs to a dataset, so a banded gate's
                * labels can only be read where the banding happened
                if `"`vlbl'"' != "" local dec : label `vlbl' `c', strict
            }
            mata: st_local("dec", subinstr(subinstr(subinstr(st_local("dec"), char(96), char(39)), char(34), char(39)), char(36), char(7)))
            * Stata cannot read a quoted text that opens with an apostrophe and has a
            * closing parenthesis later, so there the apostrophe is a curly one
            mata: st_local("dec", substr(st_local("dec"), 1, 1) == char(39) & strpos(st_local("dec"), ")") ? uchar(8217) + substr(st_local("dec"), 2, .) : st_local("dec"))
            local ctext "`c'"
            if `"`dec'"' != "" & `"`dec'"' != "`c'" local ctext `"`dec'"'
            local ++seq
            local pooled "."
            local hit : list c in lanevals
            if !`hit' local pooled "1"
            local pct = string(100 * `nc' / `N', "%9.1f")
            _sm_wrow `JH' `seq' cat `"`g'"' `p_`: list posof "`g'" in vlist'' `"`ctext'"' `"`c'"'    ///
                `"`g'"' `nc' "." "." "." `"`pct'"' "." "." "." "."         ///
                `"`pooled'"' "." note "." `"`wnc'"' "." "."
        }
        * one row for everyone past the thirtieth category
        if `capped' {
            frame `smwork' {
                quietly count if `ocond'
                local nc = r(N)
                _sm_wsum "`wvar'" "`ocond'"
                local wnc "`s(o)'"
            }
            local ++seq
            local pct = string(100 * `nc' / `N', "%9.1f")
            _sm_wrow `JH' `seq' cat `"`g'"' `p_`: list posof "`g'" in vlist'' "other (pooled)" "other" ///
                `"`g'"' `nc' "." "." "." `"`pct'"' "." "." "." "."         ///
                "1" "." note "." `"`wnc'"' "." "."
        }
        * one row for the respondents who left the gate blank
        frame `smwork' {
            quietly count if missing(`g')
            local nblank = r(N)
            _sm_wsum "`wvar'" "missing(`g')"
            local wnblank "`s(o)'"
        }
        if `nblank' > 0 {
            local ++seq
            local pct = string(100 * `nblank' / `N', "%9.1f")
            _sm_wrow `JH' `seq' cat `"`g'"' `p_`: list posof "`g'" in vlist'' "no answer" "noanswer" ///
                `"`g'"' `nblank' "." "." "." `"`pct'"' "." "." "." "."     ///
                "." "." note "." `"`wnblank'"' "." "."
        }
        if `capped' {
            local ++seq
            _sm_wrow `JH' `seq' note `"`g'"' `p_`: list posof "`g'" in vlist'' "." "." `"`g'"' "."  ///
                "." "." "." "." "." "." "." "." "." "." warn               ///
                `"!! `g' has `ncats' categories; 30 are mapped, and the rest are in the other lane"'
        }

        * cell rows: each lane against each item in the gate's segment
        * cells for EVERY category, not only the lanes this scan kept: the
        * journal holds the whole picture and the reader folds it, so a draw
        * can change prune() or ask for noprune without a rescan
        local segl `"`allrows'"'
        if `capped' local segl `"`segl' other"'
        if `nblank' > 0 local segl `"`segl' noanswer"'
        local gidx = 0
        local gj = 0
        foreach h of local drawn {
            local ++gj
            if "`h'" == "`g'" local gidx = `gj'
        }
        foreach it of local seg`gidx' {
            local p = `p_`: list posof "`it'" in vlist''
            foreach c of local segl {
                frame `smwork' {
                    if "`c'" == "noanswer" local cond "missing(`g')"
                    else if "`c'" == "other" local cond "`ocond'"
                    else local cond "`g' == `c'"
                    quietly count if `cond'
                    local nlane = r(N)
                    if `nlane' == 0 continue
                    _sm_wsum "`wvar'" "`cond'"
                    local wlane "`s(o)'"
                    local nrexp "0"
                    if !`str_`p'' & "`isband_`p''" != "1" {
                        foreach z of local nrcodes {
                            local nrexp `"`nrexp' | `it' == `z'"'
                        }
                    }
                    if `str_`: list posof "`it'" in vlist'' {
                        quietly count if `cond' & trim(`it') != ""
                        local ain = r(N)
                        local nrin = 0
                        local sysin = `nlane' - `ain'
                        _sm_wsum "`wvar'" `"`cond' & trim(`it') != """'
                        local wain "`s(o)'"
                    }
                    else {
                        quietly count if `cond' & !missing(`it') & !(`nrexp')
                        local ain = r(N)
                        quietly count if `cond' & ((missing(`it') & `it' != .) | (!missing(`it') & (`nrexp')))
                        local nrin = r(N)
                        quietly count if `cond' & `it' == .
                        local sysin = r(N)
                        _sm_wsum "`wvar'" `"`cond' & !missing(`it') & !(`nrexp')"'
                        local wain "`s(o)'"
                    }
                }
                if `nlane' == 0 continue
                local rt = 100 * `ain' / `nlane'
                local stt = cond(`rt' <= 5, "skipped", cond(`rt' >= 80, "answered", "partial"))
                local ++seq
                local rtw "."
                if "`wvar'" != "" & real("`wlane'") > 0 & real("`wlane'") < . {
                    local rtw = string(100 * real("`wain'") / real("`wlane'"), "%9.1f")
                }
                _sm_wrow `JH' `seq' cell `"`it'"' `p' "." `"`c'"' `"`g'"' ///
                    `nlane' `ain' `nrin' `sysin' "."                       ///
                    `"`=string(`rt', "%9.1f")'"' `"`stt'"' "." "." "." "." ///
                    note "." `"`wlane'"' `"`wain'"' `"`rtw'"'
            }
        }
    }
    file close `JH'
    frame drop `smwork'
    quietly copy `"`jtmp'"' `"`out'"', replace

    * remembered as an absolute path, so a cd cannot point it elsewhere
    _sm_isabs `"`out'"'
    local jabs `"`r(path)'"'
    if !r(abs) local jabs `"`c(pwd)'/`jabs'"'
    global SM_LASTJ `"`jabs'"'
    di as txt "surveymap: " as res "`K'" as txt " items, " as res "`N'"    ///
        as txt " respondents, journal " as res `"`out'"'
    if `"`skipgates'"' != "" {
        di as txt "surveymap: gates skipped -- `skipgates'"
    }

    if "`noreceipt'" == "" {
        _sm_receipt using `"`out'"'
    }

    local nbad = 0
    local vmis ""
    local vabs ""
    if `"`verify'"' != "" {
        _sm_verify using `"`out'"', declared(`"`verify'"')
        local nbad = `r(n_mismatch)'
        local vmis `"`r(mismatched)'"'
        local vabs `"`r(notmapped)'"'
    }

    return local journal `"`out'"'
    return local gates   `"`drawn'"'
    return scalar N        = `N'
    return scalar K_items  = `K'
    return scalar N_unbalanced = `nbal'
    return scalar N_gates  = `NG'
    if `"`verify'"' != "" {
        return scalar N_mismatch = `nbad'
        return local mismatched `"`vmis'"'
        return local notmapped  `"`vabs'"'
    }
end


* ------------------------------------------------------------ weighted sum
* Sum of the weight over the rows the condition selects, as text, or "." when
* no weight was given.  Called inside the working frame.
program define _sm_wsum, sclass
    args wvar cond
    sreturn clear
    sreturn local o "."
    if `"`wvar'"' == "" exit
    quietly summarize `wvar' if `cond', meanonly
    if r(N) == 0 {
        sreturn local o "0"
        exit
    }
    * four decimals, or every digit when four would lose part of a small sum
    local o = strtrim(string(r(sum), "%20.4f"))
    if abs(real("`o'") - r(sum)) > 1e-5 * abs(r(sum)) {
        local o = strtrim(string(r(sum), "%20.0g"))
    }
    sreturn local o "`o'"
end


* ---------------------------------------------------------------- one row
* Writes one journal line.  Every field is sanitized: a tab or a newline
* inside a variable label would otherwise split the row and every reader
* would see a different number of columns.
program define _sm_wrow
    args JH seq class var position vallabel value gatevar n_asked         ///
        n_answered n_nonresp n_sysmiss pct_answered rate status gate      ///
        gated_by pooled type severity flags w_asked w_answered pct_answered_w
    foreach f in class var vallabel value gatevar status gated_by pooled  ///
        type severity flags {
        local `f' = subinstr(`"``f''"', char(9), " ", .)
        local `f' = subinstr(`"``f''"', char(10), " ", .)
        local `f' = subinstr(`"``f''"', char(13), " ", .)
        * a double quote would be bound by a CSV-style reader and swallow
        * the rest of the row; the renderers show one as ' anyway
        local `f' = subinstr(`"``f''"', char(34), char(39), .)
        local `f' = strtrim(`"``f''"')
        if `"``f''"' == "" local `f' "."
    }
    foreach f in seq position n_asked n_answered n_nonresp n_sysmiss      ///
        pct_answered rate gate w_asked w_answered pct_answered_w {
        local `f' = strtrim(`"``f''"')
        if `"``f''"' == "" local `f' "."
    }
    * a dollar sign in a label travels as char(7) and is put back here, so
    * the text after it is never read as the name of a global
    foreach f in vallabel gated_by {
        local `f' = subinstr(`"``f''"', char(7), char(36), .)
    }
    file write `JH' `"`seq'"' _tab `"`class'"' _tab `"`var'"' _tab        ///
        `"`position'"' _tab `"`macval(vallabel)'"' _tab `"`value'"' _tab           ///
        `"`gatevar'"' _tab `"`n_asked'"' _tab `"`n_answered'"' _tab        ///
        `"`n_nonresp'"' _tab `"`n_sysmiss'"' _tab `"`pct_answered'"' _tab  ///
        `"`rate'"' _tab `"`status'"' _tab `"`gate'"' _tab `"`macval(gated_by)'"'   ///
        _tab `"`pooled'"' _tab `"`type'"' _tab `"`severity'"' _tab         ///
        `"`flags'"' _tab `"`w_asked'"' _tab `"`w_answered'"' _tab           ///
        `"`pct_answered_w'"' _n
end


* ----------------------------------------------------------------- verify
* Compare the routing surveymap found against routing somebody declared.
*
* A survey project usually keeps a hand-written table of its skip logic, one
* row per gated question with the number of people who should have answered.
* That table and this journal are two independent accounts of the same thing,
* so disagreement is worth knowing about: a declared gate the data does not
* show is the stronger signal, because it means the instrument and the file
* disagree.
*
* The declared file is a CSV with a header naming at least varname and
* expected_n.  study, gate_expr and note are used when present and ignored
* when absent, so a table written for another purpose usually just works.
*
* returns r(n_checked) r(n_match) r(n_mismatch) r(n_missing)
program define _sm_verify, rclass
    version 16
    syntax using/, DECLARED(string)
    capture confirm file `"`declared'"'
    if _rc {
        di as err `"surveymap verify: `declared' not found"'
        exit 601
    }

    tempname smvj smvd
    frame create `smvj'
    local lastseq = 0
    frame `smvj' {
        quietly import delimited using `"`using'"', delimiter(tab)        ///
            varnames(1) stringcols(_all) encoding("utf-8") bindquote(nobind) clear
        * the journal is append-only, so a verdict row continues the numbering
        quietly gen double _sq = real(seq)
        quietly summarize _sq, meanonly
        local lastseq = r(max)
        quietly drop _sq
        quietly keep if class == "item"
    }
    frame create `smvd'
    local bad = 0
    frame `smvd' {
        * bindquote(strict): a quoted note may hold a line break, and the
        * default reading would split that row in two
        quietly import delimited using `"`declared'"', varnames(1) encoding("utf-8")        ///
            stringcols(_all) bindquote(strict) clear
        foreach need in varname expected_n {
            capture confirm variable `need'
            if _rc local bad = 1
        }
    }
    if `bad' {
        frame drop `smvj'
        frame drop `smvd'
        di as err `"surveymap verify: `declared' needs varname and expected_n columns"'
        di as err "    a study column is used when present and ignored when absent"
        exit 459
    }

    local nchk = 0
    local nmat = 0
    local nmis = 0
    local nabs = 0
    di as txt _n "{hline 78}"
    di as txt "surveymap verify: declared routing against what the answers show"
    di as txt "{hline 78}"
    di as txt "  item" _col(20) "declared" _col(34) "answered" _col(46) "verdict"
    di as txt "{hline 78}"
    * the frames are dropped whatever happens in the loop
    capture noisily {
    frame `smvd' {
        local ND = _N
        forvalues i = 1/`ND' {
            * read through Mata, so a stray quote in the table cannot break
            * the macro; a variable name never holds one
            mata: st_local("vn", strtrim(subinstr(st_sdata(`i', "varname"), char(34), "")))
            mata: st_local("ex", strtrim(subinstr(st_sdata(`i', "expected_n"), char(34), "")))
            local ge = ""
            capture confirm variable gate_expr
            if !_rc mata: st_local("ge", st_sdata(`i', "gate_expr"))
            local ++nchk
            local got ""
            local gb ""
            frame `smvj' {
                quietly count if var == "`vn'"
                if r(N) > 0 {
                    quietly levelsof n_answered if var == "`vn'", local(g) clean
                    local got "`g'"
                    quietly levelsof gated_by if var == "`vn'", local(g2) clean
                    local gb "`g2'"
                }
            }
            if "`got'" == "" {
                local ++nabs
                di as txt "  " %-16s abbrev("`vn'", 16) _col(20) %8s "`ex'" _col(34) ///
                    %8s "-" _col(46) as err "not in the journal"
                local vabs `"`vabs' `vn'"'
                continue
            }
            if real("`got'") == real("`ex'") {
                local ++nmat
                di as txt "  " %-16s abbrev("`vn'", 16) _col(20) %8s "`ex'" _col(34) ///
                    %8s "`got'" _col(46) as txt "match"
            }
            else {
                local ++nmis
                di as txt "  " %-16s abbrev("`vn'", 16) _col(20) %8s "`ex'" _col(34) ///
                    %8s "`got'" _col(46) as err "MISMATCH"
                if "`gb'" == "." | "`gb'" == "" {
                    di as err "        the data shows no routing on this item"
                }
                else di as txt "        the data shows: `gb'"
                local vmis `"`vmis' `vn'"'
                local mex_`nmis' `"`ex'"'
                local mgt_`nmis' `"`got'"'
            }
        }
    }
    }
    local vrc = _rc
    capture frame drop `smvj'
    capture frame drop `smvd'
    if `vrc' exit `vrc'

    * write the verdict back, as note rows: the schema is append-only and
    * read by name, so adding rows cannot disturb a reader that ignores them
    if `nmis' > 0 | `nabs' > 0 {
        tempname VH
        quietly file open `VH' using `"`using'"', write text append
        local sq = `lastseq'
        local im = 0
        foreach vn of local vmis {
            local ++sq
            local ++im
            _sm_wrow `VH' `sq' note `"`vn'"' "." "." "." "." "." "." "." ///
                "." "." "." "." "." "." "." "." warn                     ///
                `"verify=mismatch; declared `mex_`im'' answered, the data shows `mgt_`im''"' ///
                "." "." "."
        }
        foreach vn of local vabs {
            local ++sq
            _sm_wrow `VH' `sq' note `"`vn'"' "." "." "." "." "." "." "." ///
                "." "." "." "." "." "." "." "." warn                     ///
                `"verify=notmapped; declared, but this item is not in the map"' ///
                "." "." "."
        }
        file close `VH'
    }

    di as txt "{hline 78}"
    di as txt "  `nchk' declared, " as res "`nmat' match" as txt ", " ///
        as res "`nmis' disagree" as txt ", " as res "`nabs' not mapped"
    if `nmis' > 0 | `nabs' > 0 {
        di as txt "  A declared gate the data does not show is the one to chase:"
        di as txt "  it means the instrument and the file disagree about who was asked."
    }
    di as txt "{hline 78}"
    return scalar n_checked  = `nchk'
    return scalar n_match    = `nmat'
    return scalar n_mismatch = `nmis'
    return scalar n_missing  = `nabs'
    return local  mismatched `"`=strtrim(`"`vmis'"')'"'
    return local  notmapped  `"`=strtrim(`"`vabs'"')'"'
end


* ---------------------------------------------------------------- receipt
* One aligned table: a row per item, in questionnaire order, with what each
* item cost in answers and who was routed around it.
program define _sm_receipt
    version 16
    syntax using/
    tempname smrc
    frame create `smrc'
    local notv2 = 0
    frame `smrc' {
        quietly import delimited using `"`using'"', delimiter(tab)        ///
            varnames(1) stringcols(_all) bindquote(nobind) encoding("utf-8") clear
        capture confirm variable gated_by
        if _rc local notv2 = 1
    }
    if `notv2' {
        frame drop `smrc'
        di as err `"surveymap: `using' is not a surveymap journal"'
        di as err `"          rebuild it with: surveymap, out(`using')"'
        exit 459
    }

    local jname = substr(`"`using'"', ///
        max(strrpos(`"`using'"', "/"), strrpos(`"`using'"', char(92))) + 1, .)

    frame `smrc' {
        quietly levelsof n_asked if class == "survey", local(NN) clean
        quietly levelsof flags   if class == "survey", local(sf) clean
        quietly count if class == "item"
        local K = r(N)
        quietly count if class == "cat"
        local NC = r(N)
        quietly levelsof gatevar if class == "cat", local(gl) clean
        local NG : word count `gl'
        quietly count if class == "item" & gated_by != "."
        local NR = r(N)
        quietly count if class == "item" & severity == "warn"
        local NW = r(N)
        local haswt = 0
        capture confirm variable pct_answered_w
        if !_rc {
            quietly count if class == "item" & pct_answered_w != "."
            local haswt = (r(N) > 0)
        }
    }

    * one short of the line width: a rule exactly as wide as the line wraps
    local ls = c(linesize) - 1
    if `ls' < 79 local ls 79
    if `ls' > 119 local ls 119
    local wlab = `ls' - cond(`haswt', 69, 62)
    if `wlab' < 14 local wlab 14

    di as txt ""
    di as txt "{hline `ls'}"
    * the counts move to a line of their own when a long journal name or a
    * large survey would push the header past the rule and wrap it
    local rgs = cond(`NG' == 1, "", "s")
    if strlen(`"surveymap receipt: `jname'   (`K' items, `NN' respondents, `NG' gate`rgs')"') <= `ls' {
        di as txt "surveymap receipt: " as res "`jname'" as txt "   (`K' items, " ///
            as res "`NN'" as txt " respondents, `NG' gate`rgs')"
    }
    else {
        di as txt "surveymap receipt: " as res "`jname'"
        di as txt "   (`K' items, " as res "`NN'" as txt " respondents, `NG' gate`rgs')"
    }
    di as txt "{hline `ls'}"
    * the routing column starts later when a weighted share sits before it
    local gcol = cond(`haswt', 65, 58)
    if `haswt' {
        di as txt "   #  item" _col(20) "answered" _col(34) "declined" ///
            _col(46) "not shown" _col(58) "wtd%" _col(`gcol') "routed around by"
    }
    else {
        di as txt "   #  item" _col(20) "answered" _col(34) "declined" ///
            _col(46) "not shown" _col(`gcol') "routed around by"
    }
    di as txt "{hline `ls'}"

    frame `smrc' {
        forvalues i = 1/`=_N' {
            if class[`i'] != "item" continue
            local vn  = var[`i']
            local pos = position[`i']
            local a   = n_answered[`i']
            local r   = n_nonresp[`i']
            local s   = n_sysmiss[`i']
            local p   = pct_answered[`i']
            local gb  = gated_by[`i']
            local sv  = severity[`i']
            local pw  = ""
            if `haswt' {
                local pw = pct_answered_w[`i']
                if "`pw'" == "." local pw ""
            }
            if "`gb'" == "." local gb ""
            local af = trim(string(real("`a'"), "%20.0fc"))
            local rf = trim(string(real("`r'"), "%20.0fc"))
            local sf2 = trim(string(real("`s'"), "%20.0fc"))
            if strlen("`vn'") > 15 local vn = substr("`vn'", 1, 14) + "~"
            local gbs "`gb'"
            if strlen("`gbs'") > `wlab' local gbs = substr("`gbs'", 1, `wlab' - 1) + "~"
            if `haswt' {
                di as txt %4s "`pos'" "  " as res %-15s "`vn'" as txt ///
                    _col(20) %8s "`af'" as txt " (" %4s "`p'" "%)" ///
                    _col(34) %8s "`rf'" _col(46) %8s "`sf2'" ///
                    _col(58) %5s "`pw'" _col(`gcol') as res %-1s "`gbs'"
            }
            else {
                di as txt %4s "`pos'" "  " as res %-15s "`vn'" as txt ///
                    _col(20) %8s "`af'" as txt " (" %4s "`p'" "%)" ///
                    _col(34) %8s "`rf'" _col(46) %8s "`sf2'" ///
                    _col(`gcol') as res %-1s "`gbs'"
            }
            if "`sv'" == "warn" {
                local fl = flags[`i']
                if "`fl'" != "." di as err "        `fl'"
            }
        }
    }
    di as txt "{hline `ls'}"
    di as txt "answered = a real answer."
    di as txt "declined = don't know, refused, or a nonresponse code."
    di as txt "not shown = system missing, which is what skip logic produces."
    * the audit, so a reader checks the arithmetic instead of trusting it
    local sfl ""
    capture frame `smrc': local sfl = flags[1]
    if strpos(`"`sfl'"', "!! balance failed") {
        local bpos = strpos(`"`sfl'"', "!! balance failed")
        local btxt = substr(`"`sfl'"', `bpos', .)
        local bend = strpos(`"`btxt'"', "; skipped")
        if `bend' local btxt = substr(`"`btxt'"', 1, `bend' - 1)
        di as err "`btxt'"
        di as err "    the three counts do not add to the sample at every item, so this"
        di as err "    map is not a partition; report it as a bug"
    }
    else if strpos(`"`sfl'"', "balance ok") {
        di as txt "balance: answered + declined + not shown = the sample, at every item."
    }
    if `haswt' {
        di as txt "wtd% = the same answered share, weighted; the count beside it is unweighted."
    }
    if `NR' > 0 {
        di as txt "Routing is read from the responses, not from a questionnaire " ///
            "spec: an item that"
        di as txt "everyone in a category happened to skip looks the same in the data."
    }
    if `NG' > 0 {
        di as txt "`NG' gate" cond(`NG' == 1, "", "s") " drawn with `NC' " cond(`NC' == 1, "category", "categories") ".  " ///
            `"{stata surveymap draw:Draw the map} to see the lanes."'
    }
    else {
        di as txt `"No branching drawn.  Name a gate with branch(), for example "' ///
            "branch(party)."
    }
    frame drop `smrc'
end


* ------------------------------------------------------------------- demo
* Writes a small survey, scans it, and shows the whole loop.  A folder the
* demo wrote before is refreshed in place; a folder holding anything else is
* left alone unless replace.
program define _sm_demo
    version 16
    syntax [anything(name=dname)] [, FOLDer(string asis) replace]
    local d `"`folder'"'
    if `"`d'"' == "" local d `"`dname'"'
    if `"`d'"' == "" local d "surveymap_demo"
    * a quoted folder name (one with a space must be quoted) keeps its
    * quotes through anything and string asis; take them off
    if inlist(substr(`"`d'"', 1, 1), char(34), char(96)) gettoken d : d

    local exists = 0
    capture confirm file `"`d'/demo_survey.dta"'
    if !_rc local exists = 1
    * a demo_survey.dta that the demo did not write needs replace
    if `exists' & "`replace'" == "" {
        tempname DF
        frame create `DF'
        capture frame `DF': quietly use `"`d'/demo_survey.dta"' in 1, clear
        frame `DF': local dlab : data label
        frame drop `DF'
        if `"`dlab'"' != "surveymap demo survey" local exists = 0
    }
    mata: st_local("dirthere", strofreal(direxists(st_local("d"))))
    if "`dirthere'" == "1" & !`exists' & "`replace'" == "" {
        di as err `"surveymap demo: the folder `d' already exists"'
        di as err "    and does not contain the demo survey;"
        di as err "    name another folder, or specify replace"
        exit 602
    }
    capture mkdir `"`d'"'

    preserve
    * the demo draws random numbers; the session's own sequence is put back
    local rngst `"`c(rngstate)'"'
    quietly {
        clear
        set seed 20260823
        set obs 600
        capture label drop smd_yn
        capture label drop smd_party
        capture label drop smd_why
        capture label drop smd_miss
        label define smd_yn 1 "Yes" 0 "No" .a "Don't know" .b "Refused"
        label define smd_party 1 "Democrat" 2 "Republican" 3 "Independent" ///
            .a "Don't know" .b "Refused"
        label define smd_miss .a "Don't know" .b "Refused"
        label define smd_why 1 "Too busy" 2 "Not registered" 3 "Other reason" ///
            .a "Don't know"
        gen long resp_id = _n
        label variable resp_id "Respondent id"
        tempvar u
        gen double `u' = runiform()
        gen byte consent = `u' >= .04
        label variable consent "Consented to be interviewed"
        label values consent smd_yn
        replace `u' = runiform()
        gen int age = .
        replace age = 18 + floor(`u' * 72) if consent == 1
        replace `u' = runiform()
        replace age = .b if consent == 1 & `u' < .03
        label variable age "Age in years"
        label values age smd_miss
        replace `u' = runiform()
        gen byte party = .
        replace party = 1 if consent == 1 & `u' < .40
        replace party = 2 if consent == 1 & `u' >= .40 & `u' < .75
        replace party = 3 if consent == 1 & `u' >= .75
        replace `u' = runiform()
        replace party = .a if consent == 1 & `u' < .05
        label variable party "Party identification"
        label values party smd_party
        replace `u' = runiform()
        gen byte voted = .
        replace voted = `u' < (.42 + .006 * age) if consent == 1 & !missing(age)
        replace voted = `u' < .64 if consent == 1 & missing(age)
        label variable voted "Voted in the last election"
        label values voted smd_yn
        replace `u' = runiform()
        gen byte whyskip = .
        replace whyskip = 1 + floor(`u' * 3) if voted == 0
        label variable whyskip "Main reason for not voting"
        label values whyskip smd_why
        replace `u' = runiform()
        gen byte approve = .
        replace approve = 1 + floor(`u' * 4) if consent == 1
        replace `u' = runiform()
        replace approve = .a if consent == 1 & `u' < .07
        label variable approve "Approval of the governor"
        replace `u' = runiform()
        gen byte income = .
        replace income = 1 + floor(`u' * 6) if consent == 1
        replace `u' = runiform()
        replace income = .b if consent == 1 & `u' < .20
        label variable income "Household income bracket"
        drop `u'
        compress
        label data "surveymap demo survey"
        set rngstate `rngst'
        save `"`d'/demo_survey.dta"', replace
    }

    di as txt ""
    di as txt "{hline 78}"
    di as txt "surveymap demo: a 600-person survey in " as res `"`d'"'
    di as txt "{hline 78}"
    di as txt "The survey has a consent question, an age question, a party question,"
    di as txt "and a voting question that routes voters around the"
    di as txt "reason-for-not-voting item."
    di as txt ""
    di as txt "This is what was run:"
    di as txt `"    use "`d'/demo_survey.dta", clear"'
    di as txt `"    surveymap, branch(party) out("`d'/demo_journal.tsv") replace"'
    di as txt ""

    surveymap, branch(party) out(`"`d'/demo_journal.tsv"') replace
    restore

    di as txt ""
    di as txt "Next:"
    di as txt `"    {stata surveymap draw:surveymap draw}"' ///
        as txt "                     the flow map, in your browser"
    di as txt `"    {stata surveymap draw, export(mermaid) saving(demo_map) replace:surveymap draw, export(mermaid) ...}"' ///
        as txt "  text for a README"
    di as txt `"    {stata surveymap export, saving("`d'/demo_tracker.xlsx") replace:surveymap export, saving(...xlsx)}"' ///
        as txt "   the Excel tracker"
    di as txt `"    {stata surveymap draw, layout(vertical) saving(demo_tall.html) replace:surveymap draw, layout(vertical) ...}"' ///
        as txt "    the same map down a page"
    di as txt ""
    di as txt "Two more gates to try on this survey (load it first):"
    di as txt `"    {stata use "`d'/demo_survey.dta", clear:use "`d'/demo_survey.dta", clear}"' ///
        as txt "   the demo survey"
    di as txt `"    {stata surveymap, branch(age = cut(30 50 65)) out("`d'/demo_age.tsv") replace:surveymap, branch(age = cut(30 50 65))}"' ///
        as txt "   band a continuous item"
    di as txt `"    {stata surveymap, profile(declined) out("`d'/demo_prof.tsv") replace:surveymap, profile(declined)}"' ///
        as txt "               split by who left items blank"
    di as txt ""
    c_local demojournal `"`d'/demo_journal.tsv"'
end
