{smcl}
{* *! version 0.8.11  27dec2026  Eric A. Booth, Sr Researcher, Texas 2036}{...}
{vieweralsosee "datadictionary" "help datadictionary"}{...}
{vieweralsosee "mergemap" "help mergemap"}{...}
{vieweralsosee "tabulate" "help tabulate"}{...}
{vieweralsosee "misstable" "help misstable"}{...}
{viewerjumpto "Quick start" "surveymap##quickstart"}{...}
{viewerjumpto "Installation" "surveymap##install"}{...}
{viewerjumpto "Syntax" "surveymap##syntax"}{...}
{viewerjumpto "Description" "surveymap##description"}{...}
{viewerjumpto "Showing the paths people took" "surveymap##start"}{...}
{viewerjumpto "The paths subcommand" "surveymap##paths"}{...}
{viewerjumpto "Reading the receipt" "surveymap##receipt"}{...}
{viewerjumpto "Using it on a real survey file" "surveymap##realfile"}{...}
{viewerjumpto "Weights" "surveymap##weights"}{...}
{viewerjumpto "Checking the map against a questionnaire" "surveymap##verify"}{...}
{viewerjumpto "Branching" "surveymap##branch"}{...}
{viewerjumpto "Splitting by what the respondent did" "surveymap##profile"}{...}
{viewerjumpto "How routing is found" "surveymap##detect"}{...}
{viewerjumpto "Pruning noisy branches" "surveymap##prune"}{...}
{viewerjumpto "Drawing the map" "surveymap##draw"}{...}
{viewerjumpto "The band chart" "surveymap##band"}{...}
{viewerjumpto "The Excel tracker" "surveymap##export"}{...}
{viewerjumpto "Working with datadictionary" "surveymap##dd"}{...}
{viewerjumpto "Options" "surveymap##options"}{...}
{viewerjumpto "Examples" "surveymap##examples"}{...}
{viewerjumpto "Limitations" "surveymap##limits"}{...}
{viewerjumpto "Stored results" "surveymap##results"}{...}
{viewerjumpto "Related commands" "surveymap##related"}{...}
{viewerjumpto "Author" "surveymap##author"}{...}

{title:Title}

{phang}
{bf:surveymap} {hline 2} Map how respondents moved through a survey


{marker quickstart}{...}
{title:Quick start}

{pstd}
Try it on a small survey that the command writes for you:{p_end}

{phang2}{stata "surveymap demo":. surveymap demo}{p_end}

{pstd}
Your own data need one row per respondent and the columns in the order the
questions were asked. Then type:{p_end}

{phang2}{cmd:. surveymap}{p_end}
{phang2}{cmd:. surveymap draw}{p_end}

{pstd}
Split the flow by the question that routes the rest of the interview:{p_end}

{phang2}{cmd:. surveymap, branch(party)}{p_end}
{phang2}{cmd:. surveymap draw}{p_end}

{pstd}
Save the counts as an Excel workbook:{p_end}

{phang2}{cmd:. surveymap export, saving(flow.xlsx) replace}{p_end}


{marker install}{...}
{title:Installation}

{phang2}{cmd:. ssc install surveymap}{p_end}

{pstd}
The development version installs from the GitHub repository:{p_end}

{phang2}{cmd:. net install surveymap, from("https://raw.githubusercontent.com/ericabooth/surveymap-stata-public/main/") replace}{p_end}

{pstd}
{cmd:surveymap} needs Stata 16 or later and installs nothing else. The HTML map
opens in any browser with no internet connection.{p_end}


{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmd:surveymap} [{cmd:scan}] [{varlist}] {ifin} {weight} [{cmd:,}
{opt br:anch(spec)} {opt prof:ile(spec)} {opt ref:usedcode(value)}
{opt dk:code(value)} {opt out(filename)} {opt non:response(numlist)}
{opt ex:clude(varlist)} {opt nostrings} {opt ver:ify(filename)}
{opt prune(#)} {opt minn(#)} {opt maxc:ats(#)} {opt resp:onses(#)}
{opt det:ect(# #)} {opt noautodetect} {opt noreceipt} {opt noprune} {opt replace}]

{pstd}
{cmd:pweight}s are allowed; see {help surveymap##weights:Weights}.{p_end}

{p 8 17 2}
{cmd:surveymap paths} {varlist} {ifin} {weight} [{cmd:,} {opt top(#)}
{opt out(filename)} {opt sav:ing(filename)} {opt titl:e(text)}
{opt high:light(spec)} {opt nodr:aw} {opt noop:en} {opt replace}]

{p 8 17 2}
{cmd:surveymap draw} [{it:journalfile}] [{cmd:,} {opt exp:ort(html|mermaid|png|svg)}
{opt lay:out(horizontal|vertical)} {opt sav:ing(filename)} {opt prune(#)}
{opt minn(#)} {opt maxc:ats(#)} {opt noprune} {opt name(text)} {opt embed}
{opt maxn:odes(#)} {opt wid:th(#)} {opt high:light(spec)} {opt noop:en} {opt replace}]

{p 8 17 2}
{cmd:surveymap band} [{it:journalfile}] [{cmd:,} {opt sav:ing(filename)}
{opt ti:tle(text)} {opt sub:title(text)} {opt not:e(text)} {opt names(spec)} {opt nn:ames(#)}
{opt area} {opt bar} {opt areamin(#)} {opt xsi:ze(#)} {opt ysi:ze(#)} {opt sc:ale(#)}
{opt wid:th(#)} {opt noleg:end} {opt name(text)} {opt replace}]

{p 8 17 2}
{cmd:surveymap export} [{it:journalfile}] [{cmd:,} {opt sav:ing(filename)}
{opt f:ormat(xlsx|dta|csv)} {opt dict:ionary(filename)} {opt prune(#)}
{opt minn(#)} {opt maxc:ats(#)} {opt noprune} {opt replace}]

{p 8 17 2}
{cmd:surveymap receipt} {it:journalfile}

{p 8 17 2}
{cmd:surveymap demo} [{it:foldername}] [{cmd:,} {opt fold:er(path)} {opt replace}]

{p 8 17 2}
{cmd:surveymap clear}

{synoptset 26 tabbed}{...}
{synopthdr:subcommand}
{synoptline}
{synopt :{opt demo}}write a small survey, scan it, and show the output{p_end}
{synopt :{opt scan}}read the data and write the journal {it:(the default)}{p_end}
{synopt :{opt paths}}the response braid: one column of answers per item, with ribbons between them{p_end}
{synopt :{opt draw}}draw the flow map: a browser page, mermaid text, or a PNG or SVG figure{p_end}
{synopt :{opt band}}the band chart: one column per item, for a long instrument{p_end}
{synopt :{opt export}}the tracker: {cmd:.xlsx}, {cmd:.dta}, or {cmd:.csv}{p_end}
{synopt :{opt receipt}}reprint the receipt from a saved journal{p_end}
{synopt :{opt clear}}empty {cmd:$SM_LASTJ}, the remembered journal path; the next {cmd:draw} then needs a filename unless {cmd:survey_journal.tsv} is in the working directory; no file on disk is touched{p_end}
{synoptline}
{p2colreset}{...}


{marker description}{...}
{title:Description}

{pstd}
{cmd:surveymap} maps how respondents moved through a survey. It reads the
survey in memory, with one row per respondent, one column per item, and the
columns in the order the questions were asked. For each item it counts who was
in scope, who gave a real answer, who declined, and who was never shown it. It
also finds the earlier answers that routed people past the later questions.
Your data are read and not changed.{p_end}

{pstd}
A single "percent missing" figure does not say why an item is blank, so each
item has three counts:{p_end}

{synoptset 26 tabbed}{...}
{synopt :{bf:answered}}a real answer{p_end}
{synopt :{bf:declined}}an extended missing ({cmd:.a} to {cmd:.z}: don't know, refused) or any code you list in {opt nonresponse()}{p_end}
{synopt :{bf:not shown}}system missing ({cmd:.}), which is what skip logic produces{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
The counts tell you what to do about the blanks. If they are {bf:declined},
people saw the question and would not answer it, so look at the wording. If
they are {bf:not shown}, the instrument never put the question in front of
those people, so there is nothing to fix and no reason to report a low response
rate on that item.{p_end}

{pstd}
The scan writes one file, a tab-separated journal with a line per event. The
receipt, the map, the mermaid text and the Excel tracker are all made from that
journal, so you can redraw a map without reading the data again.{p_end}


{marker start}{...}
{title:Showing the paths people took}

{pstd}
A survey with little skip logic draws as a single line of boxes, which shows
who was asked what and nothing else. The commands and options below add the
paths that people took through it, and you can combine them freely.{p_end}

{pstd}
{cmd:surveymap paths} draws a response braid, which follows the answers instead
of the routing. Each item in the list becomes a column, and its {opt top(#)}
most common answers are blocks in that column. A ribbon between two blocks
shows the respondents who gave both answers on consecutive items. The remaining
answers are pooled into {bf:other answers}, and {bf:no answer recorded}
contains everyone with nothing on the item, including anyone the routing
steered past it. Every respondent in scope is in exactly one block of each
column, so each column adds back to the sample. A table under the figure lists
the ten most common complete paths from end to end. See
{help surveymap##paths:The paths subcommand}.{p_end}

{phang2}{cmd:. surveymap paths d3a q1 q2 q3, top(3) out(flows.tsv) saving(flows.html)}{p_end}

{pstd}
{opt responses(#)} adds each item's {it:#} most common answers to its box on
the routing map, drawn as share bars. The remaining answers are pooled into
{bf:other answers}, and the declined share has its own row. The denominator is
the people the item was put to (answered plus declined), so the rows inside a
box account for everyone who saw the question. Items with more than 30 distinct
values (for example, age in years) are skipped with a note. Band them with
{cmd:branch(age = cut(...))} instead. String items are skipped.{p_end}

{phang2}{cmd:. surveymap, responses(3)}{p_end}

{pstd}
An {cmd:if} or {cmd:in} restriction follows only the respondents it selects
through the questionnaire. It works on the paths view and on the scan. The
journal records the expression, and the map opens with
{bf:scope: only respondents where ...}, so a reader can see whose path it
shows.{p_end}

{phang2}{cmd:. surveymap paths q1 q2 q3 if inlist(party, 2, 3) & age > 40}{p_end}

{pstd}
{opt profile()} splits the routing map by what respondents did rather than what
they answered: the share of asked items they declined, refused, or answered
don't know, and where they stopped. See
{help surveymap##profile:Splitting by what the respondent did}.{p_end}

{phang2}{cmd:. surveymap, profile(declined)}{p_end}

{pstd}
Response rows are drawn on the spine (the map's main left-to-right line of
boxes) and in the mermaid nodes. A gate is a question that splits the map into
lanes. The boxes inside a gate's lanes do not have response rows and show only
their answer rates (answered as a share of the lane). Every HTML page also has
a section called {bf:How to read this map, step by step}, which uses the names
of the survey's own items and gates.{p_end}


{marker paths}{...}
{title:The paths subcommand}

{pstd}
{cmd:surveymap paths} {varlist} {ifin} [{cmd:[pweight=}{it:w}{cmd:]}]
[{cmd:,} {opt top(#)} {opt out(filename)} {opt sav:ing(filename)}
{opt titl:e(text)} {opt high:light(spec)} {opt nodr:aw} {opt noop:en}
{opt replace}]{p_end}

{pstd}
Give two to twelve numeric items in the order the questionnaire asks them. Each
item is cut into {opt top(#)} named answers (ranked by count, default 3, at
most 6), a pooled {bf:other answers} block, and {bf:no answer recorded}. The
command writes a journal ({opt out()}, default {cmd:surveymap_paths.tsv}) and
draws the HTML page ({opt saving()}, default {cmd:surveymap_paths.html}) in one
step. With {opt nodraw} it writes the journal only. {cmd:surveymap draw}
redraws a paths journal later without rescanning, as HTML only. The two default
files are overwritten on every run, but a journal or page you name needs
{opt replace}.{p_end}

{pstd}
An item with more than 30 distinct answers is refused with a message. Band it
first ({cmd:egen} {it:newvar} {cmd:= cut(}{it:var}{cmd:), at(...)}) and map the
banded variable. String items are also refused, so {cmd:encode} them first.
With a {cmd:pweight}, the journal has the weighted counts as well. The drawing
reports unweighted counts, because a route through a questionnaire describes
the fieldwork and not the population.{p_end}

{pstd}
The page prints its counts and shares as visible text, so a reader does not
need to hover over anything. A table of the largest flows under the figure
lists the eight biggest item-to-item movements with their counts and shares.
When half or more of the interviews follow a unique complete route, the
complete-paths table adds a note that says so and directs the reader to the
ribbons. When {opt highlight(paths #)} picks paths that together cover less
than five percent of the scope, the caption says that too, and the run prints a
note suggesting {cmd:highlight(}{it:var}{cmd: = }{it:value}{cmd:)} instead.{p_end}

{pstd}
{opt highlight(spec)} keeps the flows you want a reader to see first and fades
the other ribbons. The blocks keep their colour, so the columns stay readable.
{cmd:highlight(paths 3)} keeps the three most common complete paths, prints
them in bold in the table, and gives their combined share in the caption. The
number can be any whole number from 1 to 10.
{cmd:highlight(}{it:var}{cmd: = }{it:value}{cmd:)} keeps the ribbons into and
out of one answer block, named by its value. For the two grey blocks, type
{cmd:other} or {cmd:noanswer} as the value. The option also works on
{cmd:surveymap draw} with a paths journal, so you can redraw the same journal
with different highlights without rescanning.{p_end}

{pstd}
Stored results: {cmd:r(N)} respondents in scope, {cmd:r(K_items)} items, {cmd:r(n_sequences)} distinct complete answer sequences, {cmd:r(n_unique)} interviews on unique complete routes, {cmd:r(journal)} and {cmd:r(output)} the files written.{p_end}


{marker receipt}{...}
{title:Reading the receipt}

{pstd}
The receipt prints after a scan, one line per item in questionnaire order:{p_end}

{cmd}{...}
       #  item         answered      declined    not shown   routed around by
       7  q5_voted        1,133 (94.4%)      28      39  q1_consent==0
       8  q6_whovote        578 (48.2%)      22     600  q4_reg==0; q5_vo~
       9  q7_whynot         507 (42.2%)      26     667  q5_voted==1
      15  q13_income        941 (78.4%)     220      39  q1_consent==0
{txt}{...}

{pstd}
{cmd:q6_whovote} and {cmd:q13_income} both look poorly answered, but for
opposite reasons. {cmd:q6_whovote} was never shown to 600 people, because it
asks who you voted for and only people who had just said they voted see it. The
instrument was working correctly. {cmd:q13_income} was shown to almost
everyone, and 220 of them refused, which is a wording problem. The last column
helps you tell the two apart, because it gives the answer that routed people
away.{p_end}

{pstd}
The percentages in the receipt are out of the whole sample. The receipt and the
journal's {cmd:pct_answered} both divide by the respondents in scope, 1,200 in
this example, so {cmd:q6_whovote} shows 48.2 percent of all 1,200. Of the 600
people who were shown it, 578 answered, which is 96.3 percent. Both numbers are
correct, but they use different denominators, so say which one you mean. The
journal has no column for the second, so compute it yourself:{p_end}

{phang2}{cmd:. // answered as a share of those the item was shown to}{p_end}
{phang2}{cmd:. import delimited using survey_journal.tsv, delimiter(tab) clear}{p_end}
{phang2}{cmd:. generate double shown = n_asked - n_sysmiss}{p_end}
{phang2}{cmd:. generate double pct_of_shown = 100 * n_answered / shown}{p_end}

{pstd}
Reporting the first figure as though it were the second is the usual way that a
filtered item gets written up as a response-rate problem. NCES Statistical
Standard 1-3-5 and the AAPOR {it:Standard Definitions} (10th ed., 2023) both
put the item base at respondents minus valid skips, which is the base
{cmd:pct_of_shown} uses.{p_end}

{pstd}
The scan also checks its own counts. A respondent in scope is counted in
exactly one of answered, declined or not shown at each item, so those three
counts must add to the sample on every row. The result is printed at the foot
of the receipt, because you cannot see from a map that its arithmetic is wrong.
{cmd:r(N_unbalanced)} is the number of items that failed. In a do-file, assert
that it is zero:{p_end}

{phang2}{cmd:. surveymap, out(journal.tsv) replace}{p_end}
{phang2}{cmd:. assert r(N_unbalanced) == 0}{p_end}

{pstd}
The result is also recorded in the journal, so someone who opens the file
months later can see that the check was run. Any value other than zero means
that the three counts do not add to the sample. In that case do not use the
map's counts, and please write to eric.a.booth@gmail.com.{p_end}


{marker realfile}{...}
{title:Using it on a real survey file}

{pstd}
A delivered survey file is wider than the questionnaire. Besides the answers,
it has record identifiers, sample-frame columns from a voter or panel list,
interviewer administration, vendor recodes, and verbatim text. If you map all
of it, the map is hard to read, and the routing detector can flag a column that
was never a question as branching. Restrict the scan to the instrument in one
of these ways.{p_end}

{synoptset 26 tabbed}{...}
{synopt :{opt ex:clude(varlist)}}drop columns that are not questions{p_end}
{synopt :{opt nostrings}}drop every string column; on a delivered file these are the verbatims{p_end}
{synopt :{it:varlist}}or name the items you want to map{p_end}
{synoptline}
{p2colreset}{...}

{phang2}{cmd:. surveymap, exclude(respid weight_final interviewer) nostrings}{p_end}

{pstd}
A blank does not always come from skip logic. An item can be blank for three
different reasons, and only one of them is routing.{p_end}

{phang2}
The respondent was not asked because of an earlier answer. This is skip logic,
and it is what the map is for.{p_end}

{phang2}
The column comes from the sample frame, and the respondent was never matched to
the frame. In one real file every voter-file column was blank for all 363 panel
respondents, because nobody matches a panel case to the voter file. No skip
routed those people anywhere and the columns do not apply to them, so put the
whole block in {opt exclude()}. If you leave it in, the detector flags the
frame as a filter.{p_end}

{phang2}
The item is on a split ballot, so by design it was asked of a random half of
the sample. Its blanks are missing completely at random by construction, and
the two versions are two different questions, not one question with gaps.{p_end}

{pstd}
The detector works only from the answers, so a frame column or a split ballot
can satisfy its test without being a filter. Read a detected gate as a claim to
check. {help surveymap##detect:How routing is found} describes the test, and
{help surveymap##verify:Checking the map against a questionnaire} describes how
to check it.{p_end}


{marker weights}{...}
{title:Weights}

{pstd}
{cmd:pweight}s are allowed. Give one whenever the numbers you are going to
publish are weighted:{p_end}

{phang2}{cmd:. surveymap [pweight=wtfinal], exclude(respid) nostrings}{p_end}

{pstd}
A weighted scan keeps both counts. Use the unweighted count to describe the
fieldwork and who was asked what, because it counts the people who were
interviewed. Use the weighted count to describe an estimate, because a
published percentage is based on it. A weighted scan adds {cmd:w_asked},
{cmd:w_answered} and {cmd:pct_answered_w} to the journal and a {cmd:wtd%}
column to the receipt. The unweighted columns keep their meaning.{p_end}

{pstd}
A respondent whose weight is zero is out of scope, as in a weighted estimate,
so the respondent count on the receipt is the positive-weight base and not the
number of interviews. Check it against the count you expect before you read
anything else. {cmd:surveymap} leaves the weight variable out of the item list,
because a weight is not an answer, so you do not need to name it in
{opt exclude()}.{p_end}

{pstd}
A weighted map shows unweighted counts and weighted answer rates, which is how
survey results are usually reported. The count describes the people
interviewed, and the weighted percentage describes the estimate. The share of
the sample printed on each lane, and the shares of each answer that
{opt responses()} adds, are unweighted. The caption says which is which, so a
reader can tell whether a map was weighted.{p_end}

{pstd}
Without a weight, the three weighted columns contain {cmd:.}, so a reader can
tell "not weighted" from "weighted to zero".{p_end}


{marker verify}{...}
{title:Checking the map against a questionnaire}

{pstd}
Most survey projects already keep a table of the skip logic, with one row per
gated question and the number of people who should have answered it. That table
and this map are independent accounts of the same routing, so you can check one
against the other:{p_end}

{phang2}{cmd:. surveymap, verify(skiplogic.csv)}{p_end}

{pstd}
The file is a CSV whose header names at least {cmd:varname} and
{cmd:expected_n}. {cmd:study}, {cmd:gate_expr} and {cmd:note} are read when
present and skipped when absent, so a table written for another purpose will
often work unchanged. {cmd:surveymap} compares each declared item with what the
answers show and returns the number of disagreements in {cmd:r(N_mismatch)},
which you can use to stop a run:{p_end}

{phang2}{cmd:. surveymap, verify(skiplogic.csv) out(journal.tsv) replace}{p_end}
{phang2}{cmd:. assert r(N_mismatch) == 0}{p_end}

{pstd}
A disagreement can go in either direction, and the two call for different work.
If the map routes an item that the table does not mention, you have either an
undocumented filter or a small-cell correlation that happened to satisfy the
test. Open the questionnaire and decide which, then either add the row or write
down why it is spurious.{p_end}

{pstd}
If the table declares a gate that the answer counts do not reproduce, follow
that one up first. The questionnaire and the file disagree about who was asked,
so you cannot trust the denominator of any estimate on that item until you have
found out which of the two is wrong.{p_end}

{pstd}
{opt verify()} also adds its results to the journal as {cmd:note} rows. When an
item disagrees, the HTML map and the mermaid text mark it with {cmd:!?}, on the
spine and in each lane that draws it, and the HTML page shows the declared and
observed counts on hover. Somebody who reads the map and not the receipt can
then see the problem. The {cmd:png}/{cmd:svg} figure does not show the mark.
Because the marks come from the journal, a map you draw months later from a
stored journal still shows the check that was run at scan time. To use the item
names in code, take them from {cmd:r(mismatched)} and {cmd:r(notmapped)}.{p_end}

{pstd}
The marks {cmd:!?} and {cmd:!!} have different meanings. {cmd:!?} means the
questionnaire and the file disagree about who was asked. {cmd:!!} means the
declines on an item come to more than 5 percent of the respondents in scope. A
journal written without {opt verify()} has no {cmd:!?} marks, and neither does
a map drawn from it.{p_end}

{pstd}
You can also work in the other direction on a new delivery, when you have the
file before anybody has written the skip-logic table. Scan first and use the
{cmd:gated_by} column as your draft of that table, then check the draft against
the questionnaire. The draft describes what respondents saw, which can differ
from what the instrument was supposed to do.{p_end}


{marker branch}{...}
{title:Branching}

{pstd}
{opt branch()} names the questions whose answers split the flow, such as the
party question on a political survey, the screener on a panel, or the treatment
arm on a trial. Each category becomes a lane, and every later item the gate
routes is drawn once per lane with that lane's own numbers.{p_end}

{synoptset 34 tabbed}{...}
{synopt :{cmd:branch(party)}}every category of {cmd:party} is a lane{p_end}
{synopt :{cmd:branch(party = 1 3 4)}}only these; the rest pool into {bf:other}{p_end}
{synopt :{cmd:branch(party = 1/3 5)}}{help numlist:numlists} expand{p_end}
{synopt :{cmd:branch(party = 1 3, voted = 1)}}two gates, comma separated{p_end}
{synopt :{cmd:branch(party, voted)}}two gates, every category of each{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
To name several gates, separate them with commas in one {opt branch()}, because
{helpb syntax} cannot repeat an option.{p_end}

{pstd}
The lanes always partition the sample. A gate has one lane for each category
you kept, one {bf:other} lane for the rest, and one {bf:no answer} lane for the
people who left the gate blank. It has at most 30 lanes of its own. If there
are more categories, {cmd:surveymap} prints a message and puts the respondents
in the further ones in the {bf:other} lane. The lane counts sum to the number
of respondents in scope, so you can check that nobody was lost and nobody was
counted twice. The package's regression tests check this on every gate.{p_end}

{pstd}
The gate must be a numeric variable. A string would produce one lane per
distinct answer, which is a listing of the answers, so {cmd:surveymap} names
the string gate in a message, skips it, and continues with the others.{p_end}

{pstd}
Without {opt branch()}, {cmd:surveymap} draws the two questions that route the
most respondents. The map heads each block with its question, and
{cmd:r(gates)} stores the names. Use {opt noautodetect} when you want only the
gates you asked for, for example in a figure for publication, where the drawn
gates should not change when the data change.{p_end}

{pstd}
To use a continuous item as a gate, say where to cut it. Age in years, for
example, has too many values to give each one a lane. {cmd:surveymap} bands a
copy of the item inside a frame, so your data do not change and the variable
keeps its original values.{p_end}

{synoptset 30 tabbed}{...}
{synopt :{cmd:branch(age = cut(25 35 45 65))}}age bands cut at 25, 35, 45, 65{p_end}
{synopt :{cmd:branch(hhinc = q(4))}}quartile bands{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
There is no default cut. Where to divide age is a decision about the population
you are describing, and a break chosen by software becomes a stated fact in a
figure somebody else will reuse. You make the choice, and the journal records
the breaks, so a later reader can see whose judgement they were.{p_end}

{pstd}
Everyone below the first break is in the first lane, and everyone at or above
the last break is in the top one, so nobody falls outside the bands. This
differs from {helpb egen} {cmd:cut, at()}, which returns both tails as missing.
Lanes that dropped the tails would no longer add up to the sample. The labels
come from the breaks, so {cmd:cut(25 35 45 65)} gives you {bf:under 25},
{bf:25 to 34}, {bf:35 to 44}, {bf:45 to 64} and {bf:65 and over}, and a
{cmd:q()} band is labelled with the range it covers. An item with fractional
values is labelled {bf:25 to under 35} instead.{p_end}

{pstd}
A declined answer is not banded. Extended missings, and the codes you list in
{opt nonresponse()}, count as declined on the banded item too, and those
respondents are in the {bf:no answer} lane.{p_end}


{marker profile}{...}
{title:Splitting by what the respondent did}

{pstd}
{opt branch()} splits the map by an answer, so one lane shows the Republicans
and another the Democrats. {opt profile()} splits it by something the
respondent did while answering, so one lane shows the people who left items
blank and another the people who did not. Use it when you want to know whether
item nonresponse is concentrated in one kind of respondent or spread evenly
across the sample, and where along the instrument it happens.{p_end}

{synoptset 30 tabbed}{...}
{synopt :{cmd:profile(declined)}}% of asked items left unanswered{p_end}
{synopt :{cmd:profile(refused)}}% of asked items refused; needs {opt refusedcode()}{p_end}
{synopt :{cmd:profile(dontknow)}}% of asked items answered don't know; needs {opt dkcode()}{p_end}
{synopt :{cmd:profile(asked)}}how many items they were asked{p_end}
{synopt :{cmd:profile(answered)}}how many items they answered{p_end}
{synopt :{cmd:profile(breakoff)}}the position of the last item they answered{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
You can band any of these in the same way as a continuous gate, in the units of
the measure itself. {cmd:profile(declined = cut(10 25))} reads its breaks as
percentages, and {cmd:profile(asked = q(4))} cuts a count into quartiles.{p_end}

{pstd}
{cmd:refused} and {cmd:dontknow} will not run until you give the code this
survey uses, because survey houses do not agree on the codes and
{cmd:surveymap} does not guess. Look at what the file contains, then pass the
code:{p_end}

{phang2}{cmd:. codebook q13_income, tabulate(0)}{p_end}
{phang2}{cmd:. surveymap, profile(refused) refusedcode(.b)}{p_end}
{phang2}{cmd:. surveymap, profile(dontknow) dkcode(99)}{p_end}

{pstd}
If the file uses numeric codes such as 98 and 99 instead of extended missings,
also pass them to {opt nonresponse()} on the same scan. Otherwise every other
part of the map counts those answers as real values.{p_end}

{pstd}
The first three measures are shares because skip logic routes different
respondents to different numbers of questions. A parent who answered three
child-related items and a non-parent who was routed past all three have
different denominators, so you can compare their shares of declines but not
their counts. The share divides by the items that respondent was asked. An item
a skip routed past is in neither the numerator nor the denominator, because
counting it would make a well-behaved respondent on a long branch look like a
bad one. NCES Statistical Standard 1-3-5 and the AAPOR
{it:Standard Definitions} (10th ed., 2023) both define the item base this way.{p_end}

{pstd}
With no banding, {cmd:surveymap} cuts a share only at zero, which gives you
{bf:none} and {bf:at least one}. Zero is the only boundary on this measure that
is not a judgement call. A threshold like "declined more than 20 percent"
defines what counts as a lot. AAPOR is explicit that such a boundary belongs to
the researcher and has to be declared in advance, so {cmd:surveymap} does not
supply one. On a long instrument, where almost everybody declines something,
the default puts nearly the whole sample in one lane and shows you little. In
that case, look at the distribution and set your own breaks:{p_end}

{phang2}{cmd:. surveymap, profile(declined = cut(2 10))}{p_end}

{pstd}
When the bands are the default ones, a note in the journal says so, and a later
reader can tell that you did not choose them. For {cmd:breakoff} the default
splits at reaching the last item, which needs no judgement either.{p_end}

{pstd}
A lane built this way is descriptive. It shows where answers were not obtained.
Whether that distorts an estimate depends on whether the people who declined
differ on the thing being measured, and you cannot tell that from the response
data alone. Groves and Peytcheva's (2008) meta-analysis of 59 nonresponse bias
studies found the nonresponse rate is by itself a poor predictor of nonresponse
bias, and Groves (2006) put the variance in bias it explains at about 11
percent. You can publish the finding that "this item lost 220 of the people it
was asked, and they are in the high-decline lane", but not that "this item is
biased".{p_end}

{pstd}
The {it:amount} of declining inside a lane you defined by declining is true by
construction, so read where it happened and not how much of it there was.{p_end}

{pstd}
If you use a weight, report these lanes unweighted. A weight is built to make a
sample represent a population, and "respondents who declined a lot of items" is
not a group that exists in the population. A weighted percentage inside one of
these lanes therefore describes the weighted sample and nothing beyond it. The
journal of a weighted scan that uses {opt profile()} contains this warning, so
anyone who opens the journal later sees it. If a weighted figure has to appear
in a table, put the warning beside it.{p_end}

{pstd}
{cmd:profile(exaggerator)} stops with a message that gives the reasons, which
you can forward to somebody who asks for an "exaggerator" flag. People who
over-report a socially desirable answer resemble people who report it honestly
on everything a survey can observe. Ansolabehere and Hersh's (2012) fifty-state
vote validation found over-reporters look like voters on demographics and
attitudes alike. A flag built from the answers alone reproduces the profile of
the behaviour and not of the misreporting, so it labels older, better-educated,
more engaged respondents as liars. To measure over-reporting you need an
external record to validate against, or an instrument designed for it: a list
experiment, randomised response, or the planted foils of the over-claiming
technique.{p_end}

{pstd}
{cmd:profile(straightlining)} is refused for a different reason.
Non-differentiation can be measured, but only inside a named battery of items
that share a response scale, and only where answering the same way down that
battery would be implausible. Where it is plausible, Schonlau and Toepoel
(2015) found 15 to 40 percent of respondents produce a straight line, against
under 2 percent where it is implausible, and no index separates those two
cases. Non-differentiation is also more common among respondents with less
schooling (Krosnick and Alwin 1988), so a lane built on it is partly a lane
built on education. A survey file does not record which items share a response
scale, so {cmd:surveymap} does not infer the battery for you.{p_end}

{pstd}
You can compare {cmd:profile(refused)} with {cmd:profile(dontknow)} instead.
Shoemaker, Eichholz and Skewes (2002) found don't-know associated with the
cognitive effort a question demands, and refusal associated with effort
{it:and} with how sensitive the question is. Refusals concentrated on an income
block therefore suggest a sensitivity problem, and don't-knows spread across an
attitude battery suggest burden. The first calls for rewording one question and
the second for shortening a battery, so {cmd:surveymap} reports the two counts
separately and not as one "missing".{p_end}


{marker detect}{...}
{title:How routing is found}

{pstd}
{cmd:surveymap} infers the routing from the answers, because a delivered file
contains no other trace of the instrument. It records category {it:v} of gate
{it:g} as routing people around item {it:i} when almost nobody in that lane
answered {it:i} while the other lanes did:{p_end}

{phang2}
answer rate of {it:i} within {it:g}{cmd:==}{it:v} at most {bf:2%}, and{p_end}
{phang2}
answer rate of {it:i} among {it:g}'s other answered categories at least {bf:50%}{p_end}

{pstd}
{opt detect(# #)} changes the two thresholds. Raise the first when a routed
item still collected a handful of stray answers, which happens with back-coded
or interviewer-entered values. Lower the second when many of the people who
were asked did not answer, which happens on a long or sensitive item where the
answer rate never reaches 50 percent even among those who saw it.{p_end}

{pstd}
A detected gate is evidence, not a questionnaire specification. If everyone in
a category happened not to answer an item, that looks the same as an item they
were never shown, and no amount of data will separate the two. The receipt
prints one line saying so. Check a detected gate before you rely on it, and
when you know the instrument, name the gates yourself with {opt branch()}
instead.{p_end}


{marker prune}{...}
{title:Pruning noisy branches}

{pstd}
A gate with a long tail of small categories produces a map nobody can read, so
{cmd:surveymap} folds the small categories into one {bf:other} lane. A category
folds when it fails any of these rules:{p_end}

{synoptset 26 tabbed}{...}
{synopt :{opt prune(#)}}fold a category under {it:#} percent of the sample {it:(default 5)}{p_end}
{synopt :{opt minn(#)}}fold a category under {it:#} respondents {it:(default 30)}{p_end}
{synopt :{opt maxc:ats(#)}}keep at most the {it:#} largest {it:(default 6)}{p_end}
{synopt :{opt noprune}}keep every category{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
The journal keeps every category whatever the rules say, and the folding
happens when you build a map or a tracker. You can therefore change the rules
at draw time without reading the data again:{p_end}

{phang2}{cmd:. surveymap, branch(party)}{p_end}
{phang2}{cmd:. surveymap draw, prune(10)}{p_end}
{phang2}{cmd:. surveymap draw, noprune}{p_end}

{pstd}
If you set the rules on the scan, later drawings use them as their defaults.
The categories you left out of an explicit {cmd:branch(}{it:var} {cmd:= ...)}
list work differently. The list states which lanes you want, the journal keeps
it, and only {opt noprune} brings the other categories back.{p_end}


{marker draw}{...}
{title:Drawing the map}

{pstd}
{cmd:surveymap draw} turns a journal into a picture. If you do not name a
journal file, it uses the one the last scan wrote. {cmd:surveymap} stores that
path in the global {cmd:$SM_LASTJ}, which lasts until the end of the Stata
session and is not removed by {helpb clear:clear all}. If no path is stored,
{cmd:draw} uses {cmd:survey_journal.tsv} in the working directory. In a do-file
that somebody else will run, name the file yourself.{p_end}

{pstd}
The files {cmd:surveymap} names for you are overwritten every time without
{opt replace}, so you can rescan and redraw as often as you like. They are the
scan's {cmd:survey_journal.tsv}, the draw's {cmd:surveymap_map.html}
(or {cmd:.mmd}/{cmd:.md}, {cmd:.png}/{cmd:.svg}), the {cmd:paths} journal and
page, and the export's {cmd:surveymap_tracker.xlsx}. {cmd:surveymap} will not
write over a file you name with {opt out()} or {opt saving()} unless you add
{opt replace}. The exception is {cmd:surveymap band}, which always overwrites
the file named in {opt saving()}.{p_end}

{synoptset 22 tabbed}{...}
{synopt :{opt export(html)}}a self-contained page: no internet, no JavaScript {it:(the default)}{p_end}
{synopt :{opt export(mermaid)}}text that GitHub, Quarto and VS Code render{p_end}
{synopt :{opt export(png)}}a figure through Stata's own graph engine{p_end}
{synopt :{opt export(svg)}}the same figure, scalable{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
{opt png} and {opt svg} come from one {helpb twoway} call, so asking for either
one writes both. A figure with too many columns is hard to read, so past
{opt maxnodes(#)} drawn columns (default 14) {cmd:surveymap} stops and points
you to the HTML page, which scrolls and has the full record on hover. A fan,
the set of lanes where a gate splits the spine, counts as one column however
many items it contains, because the limit is on how much a reader has to
follow. If you reach the limit, narrow the map with a {varlist} or
{opt exclude()}, or draw the whole instrument with
{help surveymap##band:{cmd:surveymap band}} instead.{p_end}

{pstd}
The PNG is 2000 pixels wide unless you set {opt width(#)}, a whole number of
pixels from 400 to 8000. Use a wider PNG for a poster or a slide on a large
screen:{p_end}

{phang2}{cmd:. surveymap draw, export(png) saving(figures/flow) width(3000) replace}{p_end}

{pstd}
{opt width()} changes the PNG only, because the SVG is scalable already. A
value outside 400 to 8000, or one that is not a whole number, stops {cmd:draw}
with r(198) before any file is written. With {opt export(html)} or
{opt export(mermaid)} no PNG is written, so {cmd:draw} prints a note and
ignores {opt width()}.{p_end}

{pstd}
Items run left to right on the spine, in questionnaire order. Each box shows
the item name, its label, and the count and percent who answered, with
{cmd:!!} on any item where the declines come to more than 5 percent of the respondents
in scope. Where a gate splits the sample, the spine divides into a fan of
lanes, headed {bf:split by} and the gate's name, and each lane is labelled with
its category and size. Inside a lane, a plain box is an item the respondents in
that lane were asked, and a dashed grey box is one the gate routed them around.
The lanes rejoin at a dot and the spine continues. Hover over a box to see its
full record.{p_end}

{pstd}
The lanes open at the items the gate affects, which may not come immediately
after the gate. A party question asked early can gate primary-turnout questions
much later, and the fan is drawn at those later questions.{p_end}

{pstd}
{opt layout(vertical)} turns the map on its side, so that items run down the
page and a gate spreads its lanes across it, one column per lane. It applies to
all four {opt export()} formats of a scan journal. A paths journal always runs
left to right. Use the vertical layout for a report or a README, because a page
scrolls downward and a long instrument is taller than any screen is wide. The
horizontal default suits a slide or a wide monitor. In either layout, a mermaid
map draws each lane as a labelled {cmd:subgraph}, so a reader does not have to
infer the grouping from where the boxes are placed. Both layouts read the same
journal, so you can write one of each without rescanning:{p_end}

{phang2}{cmd:. surveymap draw, layout(vertical) saving(flow_tall.html) replace}{p_end}
{phang2}{cmd:. surveymap draw, export(mermaid) layout(vertical) saving(flow_tall) replace}{p_end}

{pstd}
Do not rely on the order of the lanes in a mermaid map. {cmd:surveymap}
declares lane 1 first, but the program that displays the file sets the order
they are drawn in, and those programs disagree: mermaid-cli and GitHub lay the
same file out in opposite orders. Every lane is labelled with the answer that
opened it, so a reader can still identify it. When you need a fixed order, as
you do for a banded gate whose lanes run low to high, use the HTML map or the
{opt export(png)} figure, which {cmd:surveymap} lays out itself.{p_end}

{pstd}
Under the figure, the page has a {cmd:<details>} block that contains the whole
map as a table, because not everyone can read a diagram. The table has one row
per item, with answered, declined, not shown, and what routed it. Use it for an
accessibility review, or give it to a reader who wants the numbers. The figure
is marked {cmd:role="img"}, points at its own title and description, and is
kept out of the keyboard tab order, so a forty-node map does not become forty
tab stops.{p_end}

{pstd}
The page has no height cap and the diagram scrolls sideways, because a survey
is wider than it is tall. {opt embed} writes a fragment for a report page
instead of a whole document. The fragment has scoped styles, no element
selectors, and a bounded box, so it cannot restyle the page you paste it into.
The package's GitHub repository includes the check that tests this,
{cmd:tests/embedcheck/check_embed_scoping.py}, which fails any fragment
containing an unscoped selector, a script, or a page wrapper.{p_end}


{marker band}{...}
{title:The band chart}

{pstd}
The PNG and SVG versions of the flow map stop past {opt maxnodes()} drawn
columns, and on a 230-item instrument no arrangement of boxes and lanes fits on
a page. {cmd:surveymap band} has no such limit. It draws one thin column per
item, in questionnaire order, divided into answered, declined and not shown,
which stack to the whole sample.{p_end}

{phang2}{cmd:. surveymap band}{p_end}
{phang2}{cmd:. surveymap band journal.tsv, saving(leaks.png) replace}{p_end}

{pstd}
The band chart answers a different question from the map. The map shows who was
asked what. The band chart shows where along the instrument the answers stop
coming, on one page, for a questionnaire of any length. A wide block of
{bf:not shown} is a filter working as intended, and a widening band of
{bf:declined} is people who were asked and did not answer. In a percent-missing
table those two look identical.{p_end}

{pstd}
If you do not name a journal, {cmd:band} uses the one the last scan wrote, as
{cmd:draw} does. The chart is drawn with {helpb twoway}, with one bar per item
on a short survey and a filled area once there are more items than separate
bars can show. The switch is automatic above 60 items. The shape follows the
state-distribution plot of TraMineR (Gabadinho et al. 2011). Past 16 items the
main axis no longer names every item, and the top axis names a few landmark
positions instead. They are picked where the not-shown share jumps, which is
where the gates are.{p_end}

{pstd}
A name in {opt saving()} without an extension becomes a
{cmd:.png}. When {opt saving()} names a bitmap ({cmd:.png},
{cmd:.tif}, {cmd:.gif} or {cmd:.jpg}), the file is 2400 pixels wide unless you
set {opt width(#)}, from 400 to 8000, as for {cmd:draw}. A bad value stops
{cmd:band} with r(198) before anything is drawn. With a vector file such as
{cmd:.svg} or {cmd:.pdf}, {cmd:band} prints a note and ignores {opt width()}.{p_end}

{phang2}{cmd:. surveymap band journal.tsv, saving(leaks.png) width(3600) replace}{p_end}

{pstd}
The columns are drawn from the three counts. When a journal's counts do not add
to the sample, {cmd:band} prints a warning and draws every column over that
item's own total instead of the sample. {cmd:r(devmax)} is the largest gap, in
respondents, and you can assert that it is zero, as you do with
{cmd:r(N_unbalanced)} after a scan. Expect zero on any journal {cmd:surveymap}
wrote, because the scan checks the same arithmetic. The check is here for a
journal that somebody has edited by hand.{p_end}


{marker export}{...}
{title:The Excel tracker}

{pstd}
{cmd:surveymap export, saving(flow.xlsx)} writes three sheets:{p_end}

{synoptset 18 tabbed}{...}
{synopt :{bf:sm_items}}one row per item: asked, answered, declined, not shown, percent, and what routed it. The first column is named {cmd:variable}{p_end}
{synopt :{bf:sm_branches}}one row per gate category: label, count, share, and whether it pooled{p_end}
{synopt :{bf:sm_flow}}one row per lane and item: lane size, answered, rate, and status{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
Counts are stored as numbers, so Excel sorts and filters them correctly without
any cleaning. The map can hide the small lanes while the workbook keeps every
one of them. Add {opt noprune} to the export, and the tracker is complete
whatever the drawing shows.{p_end}

{pstd}
{opt format(dta)} and {opt format(csv)} write the whole journal as data, which
you can merge with something else you track, such as a question bank or a
fieldwork log.{p_end}


{marker dd}{...}
{title:Working with datadictionary}

{pstd}
{helpb datadictionary} documents a survey's variables: types, labels, value
labels, summary statistics, and how labels changed across waves.
{cmd:surveymap} documents how respondents moved through them. You can put both
in one codebook, and neither needs the other installed.{p_end}

{pstd}
To add flow columns to the codebook, use {cmd:datadictionary}'s {opt flow()}
option (datadictionary 1.0.1 or later). It reads a surveymap journal and adds
{cmd:pct_answered_sm} and {cmd:skipped_by_sm} to the Variables sheet and the
saved dataset, matched on variable name:{p_end}

{phang2}{cmd:. surveymap, branch(party) out(flow.tsv) replace}{p_end}
{phang2}{cmd:. datadictionary, excel(codebook.xlsx) flow(flow.tsv) replace}{p_end}

{pstd}
To add flow sheets to a codebook workbook that already exists, use
{opt dictionary()}. It adds the three surveymap sheets and leaves every sheet
{cmd:datadictionary} wrote untouched:{p_end}

{phang2}{cmd:. datadictionary, excel(codebook.xlsx) replace}{p_end}
{phang2}{cmd:. surveymap export, dictionary(codebook.xlsx)}{p_end}

{pstd}
The workbook then contains the item definitions, the response distributions,
the label history, and the flow. Both packages identify an item by its variable
name, so a lookup across sheets takes one formula.{p_end}


{marker options}{...}
{title:Options}

{dlgtab:Scan}

{synoptset 26 tabbed}{...}
{synopt :{opt br:anch(spec)}}the gates to split the flow by; see {help surveymap##branch:Branching}{p_end}
{synopt :{opt prof:ile(spec)}}split by what the respondent did rather than by what they answered; see {help surveymap##profile:Splitting by what the respondent did}{p_end}
{synopt :{opt ref:usedcode(value)}}which value means refused, such as {cmd:.b} or {cmd:99}; required by {cmd:profile(refused)} and used by nothing else{p_end}
{synopt :{opt dk:code(value)}}which value means don't know; required by {cmd:profile(dontknow)} and used by nothing else{p_end}
{synopt :{opt out(filename)}}write the journal here; default {cmd:survey_journal.tsv}, which each scan overwrites{p_end}
{synopt :{opt non:response(numlist)}}coded values to count as declined rather than answered, such as {cmd:98 99}; extended missings always count as declined{p_end}
{synopt :{opt ex:clude(varlist)}}columns to leave out: ids, sample frame, admin{p_end}
{synopt :{opt nostrings}}leave the string columns out, which are usually verbatims{p_end}
{synopt :{opt ver:ify(filename)}}check the routing found against a declared skip-logic table{p_end}
{synopt :{opt resp:onses(#)}}show each item's {it:#} most common answers inside its box, {it:#} from 1 to 8; see {help surveymap##start:Showing the paths people took}{p_end}
{synopt :{opt det:ect(# #)}}the two routing thresholds; default {cmd:2 50}{p_end}
{synopt :{opt noautodetect}}do not look for gates; draw only the ones named in {opt branch()}{p_end}
{synopt :{opt noreceipt}}skip the receipt table{p_end}
{synopt :{opt replace}}overwrite an existing journal named in {opt out()}; the default journal is always overwritten{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
A {varlist} chooses which items to map. It does not reorder them, because
{cmd:surveymap} always reads dataset order. {cmd:if} and {cmd:in} restrict who
is in scope, and all counts and percents are computed within that scope.{p_end}

{pstd}
{opt nonresponse()} and {opt refusedcode()} do different jobs, so set both when
your survey codes its refusals numerically. {opt nonresponse()} moves coded
values out of answered and into declined in the counts of every item. On a gate
that is not banded, such a code still has a lane of its own. Recode it to an
extended missing value to put those respondents in the {bf:no answer} lane.
{opt refusedcode()} tells {cmd:profile(refused)} which one of those codes is a
refusal and not a don't know, and changes nothing else.{p_end}

{dlgtab:Pruning (scan, draw and export)}

{synoptset 26 tabbed}{...}
{synopt :{opt prune(#)}}fold a category under {it:#} percent; default {cmd:5}{p_end}
{synopt :{opt minn(#)}}fold a category under {it:#} respondents; default {cmd:30}{p_end}
{synopt :{opt maxc:ats(#)}}keep at most the {it:#} largest; default {cmd:6}{p_end}
{synopt :{opt noprune}}keep every category{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
A category folds when it fails any of the three, so at the defaults a
category with 4 percent of the sample folds even when that is 200 people.
Raise {opt prune()} and {opt minn()} together, or give {opt noprune}, when you
want the small categories back.{p_end}

{dlgtab:Draw}

{synoptset 26 tabbed}{...}
{synopt :{opt exp:ort(html|mermaid|png|svg)}}the output format; default {cmd:html}{p_end}
{synopt :{opt lay:out(horizontal|vertical)}}which way the questionnaire runs; default {cmd:horizontal}{p_end}
{synopt :{opt sav:ing(filename)}}where to write it{p_end}
{synopt :{opt high:light(spec)}}on a paths journal, redraw with this highlight; see {help surveymap##paths:The paths subcommand}{p_end}
{synopt :{opt name(text)}}what to call the survey on the page{p_end}
{synopt :{opt embed}}write a fragment to paste into another page; with {cmd:export(html)} only{p_end}
{synopt :{opt maxn:odes(#)}}the most columns {cmd:surveymap} draws in a {cmd:png}/{cmd:svg} figure; default {cmd:14}. Past it {cmd:surveymap} stops with a message pointing you at {cmd:export(html)}{p_end}
{synopt :{opt wid:th(#)}}the PNG's width in pixels, a whole number from 400 to 8000; default {cmd:2000}. Ignored, with a note, by {cmd:export(html)} and {cmd:export(mermaid)}{p_end}
{synopt :{opt noop:en}}write the page but do not open a browser{p_end}
{synopt :{opt replace}}overwrite a file named in {opt saving()}; the default {cmd:surveymap_map} files are always overwritten{p_end}
{synoptline}
{p2colreset}{...}

{dlgtab:Export}

{synoptset 26 tabbed}{...}
{synopt :{opt sav:ing(filename)}}where to write it; the extension picks the format, and a name with no extension gets the format's own ({cmd:.xlsx}, {cmd:.dta} or {cmd:.csv}){p_end}
{synopt :{opt f:ormat(xlsx|dta|csv)}}the format, when {opt saving()} does not say; a format that disagrees with the extension is an error{p_end}
{synopt :{opt dict:ionary(filename)}}add the sheets to an existing {helpb datadictionary} workbook{p_end}
{synopt :{opt replace}}overwrite a tracker named in {opt saving()}; the default {cmd:surveymap_tracker.xlsx} is always overwritten{p_end}
{synoptline}
{p2colreset}{...}

{dlgtab:Band}
{synoptset 26 tabbed}{...}
{synopt :{opt sav:ing(filename)}}export the figure here; the extension picks the format, and a name with no extension gets {cmd:.png}{p_end}
{synopt :{opt ti:tle(text)}}title above the figure{p_end}
{synopt :{opt sub:title(text)}}subtitle under the title{p_end}
{synopt :{opt not:e(text)}}note under the figure; the default states the denominator{p_end}
{synopt :{opt names(spec)}}which items to name on the top axis: {cmd:auto}, {cmd:none}, or a list of variable names or positions{p_end}
{synopt :{opt nn:ames(#)}}how many items {cmd:auto} names; default {cmd:6}{p_end}
{synopt :{opt bar}}one discrete bar per item, whatever the item count{p_end}
{synopt :{opt area}}one filled area, whatever the item count{p_end}
{synopt :{opt areamin(#)}}switch from bars to area above this many items; default {cmd:60}{p_end}
{synopt :{opt xsi:ze(#)} {opt ysi:ze(#)} {opt sc:ale(#)}}figure inches and text scaling{p_end}
{synopt :{opt wid:th(#)}}a bitmap's width in pixels, a whole number from 400 to 8000; default {cmd:2400}. Ignored, with a note, when {opt saving()} names a vector file{p_end}
{synopt :{opt noleg:end}}leave the legend off{p_end}
{synopt :{opt name(text)}}the Stata graph name{p_end}
{synopt :{opt replace}}accepted, as in the other subcommands; {cmd:band} overwrites the file named in {opt saving()} with or without it{p_end}
{synoptline}
{p2colreset}{...}

{pstd}
{opt bar} and {opt area} override the automatic switch at {opt areamin()}. Use
{opt bar} above 60 items when you need columns a reader can count and can
accept the seams. Use {opt area} below it when the figure is going next to
another area chart. For a figure the width of a report page,
{cmd:xsize(6.5) ysize(2.5) scale(1.3)} works. Below {cmd:ysize(2)} the axis
labels start to collide.{p_end}


{marker examples}{...}
{title:Examples}

{pstd}Run the demonstration{p_end}
{phang2}{stata "surveymap demo":. surveymap demo}{p_end}
{pstd}
This writes a 600-person survey and its journal into {cmd:./surveymap_demo},
prints the receipt, and offers the drawing commands as clickable links. Name a
folder as {it:foldername} or in {opt folder()} to put it somewhere else (in
double quotes when the name contains a space: {cmd:surveymap demo "my demo"}).
A folder the demo wrote before is refreshed in place. Add {opt replace} to
write into an existing folder that contains other files. The data in memory do
not change.{p_end}

{pstd}Draw a response braid from data that come with Stata{p_end}

{pstd}
The lines below run as typed on the {cmd:nlsw88} data, and you can click them.
Load the data and draw three items as a braid, keeping each item's two most
common answers:{p_end}

{phang2}{stata "sysuse nlsw88, clear":. sysuse nlsw88, clear}{p_end}
{phang2}{stata `"surveymap paths married collgrad union, top(2) out(flows.tsv) saving(flows.html) replace"':. surveymap paths married collgrad union, top(2) out(flows.tsv) saving(flows.html) replace}{p_end}

{pstd}
The page opens with three columns, one per item, each stacking all 2,246 women.
The first column is {bf:Married} at 64.2% and {bf:Single} at 35.8%. Follow a
ribbon to the right to see where each group goes on {cmd:collgrad}, and then on
{cmd:union}. The light grey block on {cmd:union} is the 368 women with no union
answer recorded, and the ribbons show which earlier answers they came from. A
table under the figure lists the most common complete paths. Its top line reads
{bf:Married} -> {bf:Not college grad} -> {bf:Nonunion}, 740 women and 32.9% of
the sample.{p_end}

{pstd}Highlight the most common paths, or one answer{p_end}
{phang2}{stata `"surveymap paths married collgrad union, top(2) highlight(paths 2) out(flows.tsv) saving(flows.html) replace"':. surveymap paths married collgrad union, top(2) highlight(paths 2) ...}{p_end}
{phang2}{stata `"surveymap paths married collgrad union, top(2) highlight(union = 1) out(flows.tsv) saving(flows.html) replace"':. surveymap paths married collgrad union, top(2) highlight(union = 1) ...}{p_end}

{pstd}
The first line keeps the two most common complete paths in full colour and
fades every other ribbon. The picked paths are in bold in the table, and the
caption gives their combined share. The second keeps only the ribbons into and
out of the {cmd:union} members block, so you can see which earlier answers the
members came from. {cmd:highlight(union = noanswer)} picks the grey block of
women with no union answer the same way, and {cmd:other} picks a pooled block
when {opt top()} leaves one.{p_end}

{pstd}Draw a braid for one subgroup, and redraw a journal without rescanning{p_end}
{phang2}{stata `"surveymap paths collgrad union if south == 1, top(2) out(flows_s.tsv) saving(flows_s.html) replace"':. surveymap paths collgrad union if south == 1, ...}{p_end}
{phang2}{stata `"surveymap draw flows.tsv, saving(flows2.html) highlight(paths 1) replace"':. surveymap draw flows.tsv, saving(flows2.html) highlight(paths 1) replace}{p_end}

{pstd}
The page for the subgroup opens with
{bf:scope: only respondents where south == 1}, and every count on it describes
the 942 women it selects. The second line redraws an existing paths journal
with a different highlight, without rescanning.{p_end}

{pstd}Map the survey in memory{p_end}
{phang2}{cmd:. surveymap}{p_end}

{pstd}Map the questions, leaving the identifiers and paradata out{p_end}
{phang2}{cmd:. surveymap q1-q42}{p_end}
{phang2}{cmd:. surveymap, exclude(respid wtfinal interviewer) nostrings}{p_end}

{pstd}Map a weighted survey, with both the unweighted and the weighted counts{p_end}
{phang2}{cmd:. surveymap [pweight=wtfinal], exclude(respid) nostrings}{p_end}

{pstd}Check the map against the skip-logic table{p_end}
{phang2}{cmd:. surveymap, verify(skiplogic.csv)}{p_end}
{pstd}
This prints a table of declared against observed, with one row per declared
gate, and stores the number of disagreements in {cmd:r(N_mismatch)}. Zero means
that the answers reproduced every declared gate that is in the map.
{cmd:r(notmapped)} lists the declared items that are not in the map. If
{cmd:r(N_mismatch)} is not zero, read the names in {cmd:r(mismatched)} and open
the map, where those items are marked {cmd:!?} with the two counts on
hover.{p_end}

{pstd}Map completed interviews only{p_end}
{phang2}{cmd:. surveymap if status == 1}{p_end}

{pstd}Split the flow by party, and by whether they voted{p_end}
{phang2}{cmd:. surveymap, branch(party, voted)}{p_end}

{pstd}Give the three main parties a lane each, and pool everything else into one{p_end}
{phang2}{cmd:. surveymap, branch(party = 1 2 3)}{p_end}

{pstd}Count the codes 98 and 99 as declined{p_end}
{phang2}{cmd:. surveymap, nonresponse(98 99)}{p_end}

{pstd}Loosen the routing test when a routed item collected a few stray answers{p_end}
{phang2}{cmd:. surveymap, detect(5 40)}{p_end}
{pstd}
Compare the {cmd:routed around by} column with the run before it. The gate you
expected should now appear there. A looser test can also produce false
positives, so check any new gate against the questionnaire before you keep the
setting.{p_end}

{pstd}Name the gate yourself and turn off gate detection{p_end}
{phang2}{cmd:. surveymap, branch(screener) noautodetect}{p_end}

{pstd}Split the lanes by age, and by household income in quartiles{p_end}
{phang2}{cmd:. surveymap, branch(age = cut(30 45 65))}{p_end}
{phang2}{cmd:. surveymap, branch(hhinc = q(4))}{p_end}

{pstd}Split the map by the share of asked items left blank{p_end}
{phang2}{cmd:. surveymap, profile(declined)}{p_end}
{phang2}{cmd:. surveymap, profile(declined = cut(2 10))}{p_end}
{pstd}
The default splits at zero, which on a long instrument puts almost everyone in
one lane. Run the second line once you have looked at the spread. Report these
lanes unweighted, because a lane defined by behaviour is not a population
subgroup.{p_end}

{pstd}Compare where the refusals are with where the don't-knows are{p_end}
{phang2}{cmd:. surveymap, profile(refused) refusedcode(.b)}{p_end}
{phang2}{cmd:. surveymap, profile(dontknow) dkcode(.a)}{p_end}

{pstd}Draw the last scan{p_end}
{phang2}{cmd:. surveymap draw}{p_end}

{pstd}Draw it with every small lane kept, then with fewer lanes{p_end}
{phang2}{cmd:. surveymap draw, noprune}{p_end}
{phang2}{cmd:. surveymap draw, prune(10) maxcats(4)}{p_end}

{pstd}Write a fragment for a report page, and mermaid text for a README{p_end}
{phang2}{cmd:. surveymap draw, saving(flow_frag.html) embed replace}{p_end}
{phang2}{cmd:. surveymap draw, export(mermaid) saving(flow) replace}{p_end}

{pstd}Write a figure for a paper or a slide (the {cmd:figures/} folder must already exist){p_end}
{phang2}{cmd:. surveymap draw, export(png) saving(figures/flow) replace}{p_end}

{pstd}Draw the map down the page, for a report or a README{p_end}
{phang2}{cmd:. surveymap draw, layout(vertical) saving(flow_tall.html) replace}{p_end}
{phang2}{cmd:. surveymap draw, export(mermaid) layout(vertical) saving(flow_tall) replace}{p_end}

{pstd}Draw a 230-item instrument, which is too wide for a flow map on one page{p_end}
{phang2}{cmd:. surveymap band, saving(leaks.png) replace}{p_end}
{pstd}
The chart has one column per item, so the whole instrument fits on one page. A
wide dark block is a filter working as intended, and a widening grey band is
people who were asked and did not answer.{p_end}

{pstd}Write the tracker with every lane, whatever the map shows{p_end}
{phang2}{cmd:. surveymap export, saving(flow.xlsx) noprune replace}{p_end}

{pstd}Put the codebook and the flow in one workbook{p_end}
{phang2}{cmd:. datadictionary, excel(codebook.xlsx) flow(survey_journal.tsv) replace}{p_end}
{phang2}{cmd:. surveymap export, dictionary(codebook.xlsx)}{p_end}

{pstd}Reprint a receipt from a journal saved last month{p_end}
{phang2}{cmd:. surveymap receipt audit/wave3.tsv}{p_end}


{marker limits}{...}
{title:Limitations}

{pstd}
Routing is inferred from the answers. An item that everyone in a category
happened not to answer looks the same as an item they were never shown, and a
category that routes around an item only sometimes is not reported at all. Name
the gates with {opt branch()} when you know the instrument.{p_end}

{pstd}
Lanes do not nest. Each item belongs to at most one gate's segment. When two
gates both route it, the item goes to whichever gate comes latest in
questionnaire order before it, so a map shows one level of branching at a time.
To see the other level, scan again with a different {opt branch()} gate.{p_end}

{pstd}
A blank string does not record whether the item was never shown or was left empty, so blank
strings are counted as not shown. Code the item numerically if the difference
matters.{p_end}

{pstd}
Columns are read in dataset order, which is taken to be the order the questions
were asked. A file whose columns have been reordered maps in that order, not in
the order the instrument ran.{p_end}

{pstd}
{cmd:surveymap} takes a {cmd:pweight} and nothing more of a survey design. It
does not read {helpb svyset} information, so strata, PSUs and finite population
corrections are not used, and the output has no standard errors. Every figure
is a count or a share of a count.{p_end}


{marker results}{...}
{title:Stored results}

{pstd}{cmd:surveymap} stores the following in {cmd:r()}:{p_end}

{synoptset 22 tabbed}{...}
{p2col 5 22 26 2: Scalars}{p_end}
{synopt:{cmd:r(N)}}respondents in scope{p_end}
{synopt:{cmd:r(K_items)}}items mapped{p_end}
{synopt:{cmd:r(N_gates)}}gates drawn{p_end}
{synopt:{cmd:r(N_unbalanced)}}items whose three counts do not add to the sample; assert this is 0{p_end}
{synopt:{cmd:r(N_mismatch)}}after {opt verify()}: declared gates the answer counts contradict{p_end}
{synopt:{cmd:r(n_sequences)}}after {cmd:paths}: distinct complete answer sequences{p_end}
{synopt:{cmd:r(n_unique)}}after {cmd:paths}: interviews on unique complete routes{p_end}
{synopt:{cmd:r(nitems)}}after {cmd:band}: columns drawn{p_end}
{synopt:{cmd:r(folded)}}after {cmd:draw}: categories folded into {bf:other}{p_end}
{synopt:{cmd:r(N_items)}}after {cmd:export}: item rows{p_end}
{synopt:{cmd:r(N_branches)}}after {cmd:export}: category rows{p_end}
{synopt:{cmd:r(N_cells)}}after {cmd:export}: lane-by-item rows{p_end}
{synopt:{cmd:r(devmax)}}after {cmd:band}: largest gap, in respondents, between an item's three counts and the sample; assert this is 0{p_end}
{p2col 5 22 26 2: Macros}{p_end}
{synopt:{cmd:r(journal)}}path to the journal file{p_end}
{synopt:{cmd:r(gates)}}the gate variables drawn{p_end}
{synopt:{cmd:r(mismatched)}}after {opt verify()}: the items whose counts disagree{p_end}
{synopt:{cmd:r(notmapped)}}after {opt verify()}: declared items that are not in the map{p_end}
{synopt:{cmd:r(output)}}after {cmd:draw}: the file it wrote{p_end}
{synopt:{cmd:r(file)}}after {cmd:export}: the tracker it wrote{p_end}
{synopt:{cmd:r(format)}}after {cmd:export}: {cmd:xlsx}, {cmd:csv}, or {cmd:dta}{p_end}
{p2colreset}{...}

{pstd}
You can read the journal with {cmd:import delimited, delimiter(tab)}. Its
columns, in order:
{cmd:seq class var position vallabel value gatevar n_asked n_answered}
{cmd:n_nonresp n_sysmiss pct_answered rate status gate gated_by pooled type}
{cmd:severity flags w_asked w_answered pct_answered_w}. The three weighted
columns contain {cmd:.} unless you supplied a weight. Tabs and line breaks in a
label are written as spaces and a double quote as a single quote, so every row
has the same columns whichever way you read it.{p_end}

{pstd}
The columns whose names need explaining:{p_end}

{synoptset 18 tabbed}{...}
{synopt :{cmd:class}}which kind of row: {cmd:survey} once for the scan's own settings, {cmd:item} one per item, {cmd:resp} one per item answer when {opt responses()} was set, {cmd:cat} one per gate category, {cmd:cell} one per lane crossed with one item, {cmd:note} for warnings and for what {opt verify()} found{p_end}
{synopt :{cmd:n_asked}}the respondents in scope, which is the same on every item row{p_end}
{synopt :{cmd:pct_answered}}answered as a share of scope, not of the people who were shown the item{p_end}
{synopt :{cmd:rate}}answered as a share of the lane, on {cmd:cell} rows only; {cmd:.} on item rows{p_end}
{synopt :{cmd:status}}on an item row {cmd:open} or {cmd:gated}; on a cell row {cmd:answered}, {cmd:partial} or {cmd:skipped}{p_end}
{synopt :{cmd:gated_by}}the answers that routed people around this item, semicolon separated{p_end}
{synopt :{cmd:pooled}}{cmd:1} on a category the prune rules folded into {bf:other}{p_end}
{synopt :{cmd:severity}}{cmd:note} or {cmd:warn}; {cmd:warn} is what puts {cmd:!!} or {cmd:!?} on the drawing{p_end}
{synopt :{cmd:flags}}the text of the warning, or the scan's settings on the {cmd:survey} row{p_end}
{synoptline}
{p2colreset}{...}


{marker related}{...}
{title:Related commands}

{pstd}
{cmd:surveymap} draws boxes and lanes because a survey node has to show more
than a width: the item name, its label, how many were asked, how many answered,
and how many declined. The commands below draw flows in other shapes, and are
the better tool when that is the shape you want.{p_end}

{phang2}
{cmd:sankey} and {cmd:alluvial} (Naqvi) draw ribbons whose width is the count,
using {cmd:from}/{cmd:to}/{cmd:value} data. Mermaid's own {cmd:sankey-beta}
does the same from three CSV columns. Use one of them when two or three
transitions are all you need to show. The flow map drawn by
{cmd:surveymap draw} does not encode counts as widths. Readers of a ribbon
diagram expect the widths at a node to add up, and on a questionnaire they do
not, because the people who declined an item leave a gap that a reader takes
for attrition already accounted for. Also, on a 15 to 40 item instrument the
smallest flows fall below a pixel, so a path nobody took disappears, and on a
QC map that empty path is usually what you were checking for.{p_end}

{phang2}
{cmd:flowchart} (Dodd) writes the LaTeX PGF/TikZ code for CONSORT and PRISMA
diagrams, for use as a study-disposition figure in a paper. It needs LaTeX, and
you supply the counts.{p_end}

{phang2}
{cmd:direct_flow} (Pacheco, Martimbianco and Riera) draws study-selection
flowcharts for systematic reviews, again from counts you supply.{p_end}

{phang2}
{cmd:statflow} fills in a flowchart in a spreadsheet. It takes an Excel sheet
of logic, variable, statistic and value, and rewrites the value column from the
data. You set the shape.{p_end}

{phang2}
{helpb datadictionary} (Booth) builds the codebook: types, labels, value
labels, statistics, and label changes across waves. It reads a surveymap
journal through its {opt flow()} option, and
{cmd:surveymap export, dictionary()} writes into its workbook. See
{help surveymap##dd:Working with datadictionary}.{p_end}

{phang2}
{helpb mergemap} (Booth) maps the merges, appends and joins across a set of
do-files. It shows how the datasets were assembled, and {cmd:surveymap} shows
movement through one dataset's columns.{p_end}

{phang2}
In official Stata, {helpb misstable} summarises missingness patterns, and
{helpb tabulate} with {cmd:missing} shows one crosstab at a time. Neither
separates a refusal from a skip, and neither follows the flow across the whole
instrument.{p_end}


{title:Also see}

{psee}
Help: {helpb datadictionary}, {helpb mergemap}, {helpb misstable}, {helpb tabulate}
{p_end}


{title:Companion book}

{pstd}
{cmd:surveymap} is used in Chapter 5 of:{p_end}

{phang}
Booth, E. A., and E. Teas.  January 2027.
{it:Applied Program Evaluation Using Stata: A Practical Workflow from Data to}
{it:Deliverables}.  Austin, TX: Applied Evidence Press.
{browse "https://ericabooth.github.io/applied-evaluation-stata/"}{p_end}


{marker author}{...}
{title:Author}

{pstd}
Eric A. Booth{break}
Sr Researcher, Texas 2036{break}
{browse "mailto:eric.a.booth@gmail.com":eric.a.booth@gmail.com}{break}
{browse "https://github.com/ericabooth":github.com/ericabooth}{p_end}

{pstd}
Issues and suggestions:
{browse "https://github.com/ericabooth/surveymap-stata-public/issues":github.com/ericabooth/surveymap-stata-public/issues}{p_end}
