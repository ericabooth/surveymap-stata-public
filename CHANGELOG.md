# surveymap changelog

## 0.8.11 (2026-12-27)

- A gate with more than 30 categories has 30 lanes, the categories named in
  `branch()` first, and an **other** lane with everyone else. The scan prints a
  message.
- Variable and value labels may begin with an apostrophe and hold a closing
  parenthesis.
- An output file may not be the journal that is read, the `verify()` file, or
  the other output of `paths`, in any letter case.
- `surveymap demo` shows the full path in its `use` line.

## 0.8.10 (2026-12-27)

- Weighted percentages keep their precision when the weights are small, and the
  **other** lane of a pruned map has a weighted rate.
- `branch(x = cut())` places a value equal to a break in the band that starts at
  that break, for every storage type.
- The caption of a weighted map names the shares that are unweighted.
- `r(journal)` after `surveymap draw` is the journal that you drew.
- An earlier journal is kept until a scan or a paths page is complete.

## 0.8.9 (2026-12-27)

- Item names of up to 32 characters and gates with fractional codes such as .1
  can be mapped.
- A banded gate keeps declined answers, including the codes in `nonresponse()`,
  in the declined count and in the **no answer** lane.
- `responses()` lists answers only; codes named in `nonresponse()` are in the
  declined row.
- The PNG and SVG map mark an item with `!!` by the same rule as the HTML map:
  declines above 5 percent of the respondents in scope.
- `export` stores the weighted columns as numbers in `.dta` and `.csv` files.
- `export` needs `replace` for an existing workbook, and `format()` must agree
  with the extension in `saving()`.

## 0.8.8 (2026-12-25)

- `layout(vertical)` also draws the PNG and SVG map from top to bottom, one
  column per lane.
- `surveymap band` writes a `.png` when the name in `saving()` has no extension,
  and `nolegend` leaves the legend off.
- The heading of the mermaid `.md` file names the direction of the map.
- `surveymap demo` lists a link that loads the demo survey before the last two
  scans.

## 0.8.7 (2026-12-11)

- `width(#)` sets the pixel width of the PNG that `surveymap draw` and
  `surveymap band` write, from 400 to 8000 (default 2000 for `draw` and 2400
  for `band`).

## 0.8.6 (2026-12-10)

- Messages in the Results window fit an 80-column line.

## 0.8.5 (2026-11-26)

- The boxes of the PNG and SVG map are wider, and the nonresponse flag is
  written below its box.
- The note under the band chart names the journal by its file name.

## 0.8.4 (2026-11-09)

- `out()`, `saving()`, and the journal name accept folder names with spaces and
  a leading `~` for the home folder.
- The last journal is remembered by its full path, so `surveymap draw` finds it
  after a change of folder.
- `verify()` accepts a routing table whose notes contain line breaks.
- A double quote in a label is written to the journal as a single quote.
- `name()` sets the name shown on a PNG or SVG map.
- `export` names the file it wrote in its message and in `r(file)`.
- The help file and README list the stored results in one table.

## 0.8.3 (2026-11-09)

- The files that surveymap names for you (`survey_journal.tsv`,
  `surveymap_map.html` and its `.mmd`, `.md`, `.png`, and `.svg` versions,
  `surveymap_paths.tsv` and `.html`, `surveymap_tracker.xlsx`) are written again
  on every run. A file you name with `out()` or `saving()` needs `replace`.

## 0.8.2 (2026-08-29)

- Documentation update.

## 0.8.1 (2026-08-28)

- After `verify()`, `r(mismatched)` and `r(notmapped)` list the items that
  disagree with the routing table and the items that the map does not show.
- The help file covers `highlight()`, the band options, the 1 to 8 range of
  `responses()`, and the journal class `resp`.

## 0.8.0 (2026-08-28)

- A table under the paths page lists the eight largest flows from one item to
  the next, with counts and shares.
- The page states when half or more of the interviews follow a unique route, and
  when the paths chosen with `highlight(paths #)` cover under 5 percent of the
  respondents in scope.

## 0.7.0 (2026-08-27)

- `highlight()` for `surveymap paths`, and for `surveymap draw` with a paths
  journal: `highlight(paths 3)` keeps the three most common complete paths in
  full color, and `highlight(var = value)` keeps the ribbons into and out of one
  answer block.
- The help file and README work through an example with Stata's `nlsw88` data.

## 0.6.0 (2026-08-27)

- `surveymap paths` draws the answers: each item is a column, each of its
  `top(k)` most common answers is a block, and a ribbon between two blocks counts
  the respondents who gave both answers. A table lists the ten most common
  complete paths.
- New journal classes `pnode`, `pflow`, and `ppath`.
- `surveymap draw` recognizes a paths journal and writes its HTML page.

## 0.5.0 (2026-08-27)

- `responses(k)` adds each item's k most common answers to its box.
- An `if` or `in` restriction is recorded in the journal and printed at the top
  of the page.
- Every HTML map has a section on how to read it, written with the survey's own
  item names.
- New journal class `resp`.

## 0.4.6 (2026-08-24)

- The item wording is drawn inside the boxes of the HTML, PNG, and SVG maps.

## 0.4.5 (2026-08-24)

- The help file states the base of every percentage, documents every
  `surveymap band` option, and adds examples for `profile()`, `band`,
  `layout(vertical)`, and `branch(x = cut())`.
- On a Mac, the PNG is built from a PDF when Stata does not write it directly.

## 0.4.4 (2026-08-24)

- `surveymap band` draws one column per item, split into answered, declined, and
  not shown, and fits any number of items on one page. `r(devmax)` returns the
  largest gap between the three counts and the sample.

## 0.4.3 (2026-08-24)

- Mermaid edges are drawn as straight lines.
- The references in the help file and README were revised.

## 0.4.2 (2026-08-24)

- `verify()` writes its result to the journal, and every map marks an item that
  disagrees with the routing table with `!?`.

## 0.4.1 (2026-08-24)

- The scan checks that answered, declined, and not shown add to the sample at
  every item, and returns `r(N_unbalanced)`.
- The HTML page has a table of the same counts under the figure, and the figure
  has a title and description for screen readers.

## 0.4.0 (2026-08-24)

- `layout(vertical)` draws the HTML and mermaid maps from top to bottom.
- `branch()` groups a continuous item with `cut()` or `q()`.
- `profile()` splits the map by what respondents did: `declined`, `refused`,
  `dontknow`, `asked`, `answered`, or `breakoff`. `refusedcode()` and `dkcode()`
  name the survey's own codes.

## 0.3.0 (2026-08-24)

- `export(png)` and `export(svg)` draw the map with Stata's graph engine. Maps
  with more than `maxnodes()` columns (default 14) use the HTML page.
- `gallery/runall.do` rebuilds the example gallery.

## 0.2.0 (2026-08-23)

- `pweight`s: the journal has unweighted and weighted counts (`w_asked`,
  `w_answered`, `pct_answered_w`), and the map shows unweighted counts with
  weighted percentages.
- `exclude(varlist)` and `nostrings` choose which variables are mapped.
- `verify(filename)` compares the map with a table of the questionnaire's skip
  logic and returns `r(N_mismatch)`.
- Journal schema 2, with 23 columns. New columns follow `flags`, so programs that
  read schema 1 still work.

## 0.1.0 (2026-08-23)

First release.

### The command

- `surveymap` scans the survey in memory and writes a journal: for every item,
  who was in scope, who gave an answer, who declined (extended missing values and
  any `nonresponse()` codes), and who was not shown the item. The three groups
  are counted apart.
- Routing is read from the answers: a category is recorded as routing people
  around a later item when that group answered it at most 2 percent of the time
  and the other groups answered it at least 50 percent of the time. `detect(# #)`
  sets both thresholds, and `noautodetect` turns this off.
- `branch()` names the gates to split the flow by, as `branch(party)`,
  `branch(party = 1 3 4)`, `branch(party = 1/3 5)`, or several gates separated by
  commas. The lanes add to the sample: the categories kept, one `other`, and one
  `no answer`.
- An item routed by two gates belongs to the nearer one.
- `prune()`, `minn()`, and `maxcats()` fold small categories into `other` when a
  map is drawn. The journal keeps every category, so a map can be drawn again at
  other settings without a new scan.

### The outputs

- A summary in the Results window, with one line per item.
- `surveymap draw`: one HTML file that needs no internet connection and no
  JavaScript. `embed` writes a fragment for a report page, and
  `export(mermaid)` writes text that GitHub and Quarto render.
- `surveymap export`: an Excel workbook with the sheets `sm_items`,
  `sm_branches`, and `sm_flow`, or a `.dta` or `.csv` file.
- `surveymap demo` writes a small survey, scans it, and draws its map.

### With datadictionary

- `datadictionary, flow()` reads a surveymap journal and adds `pct_answered_sm`
  and `skipped_by_sm` to its Variables sheet and its saved dataset.
- `surveymap export, dictionary()` adds the three `sm_` sheets to an existing
  datadictionary workbook and leaves its other sheets as they are.
