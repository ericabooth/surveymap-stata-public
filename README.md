# surveymap

`surveymap` is a Stata command that maps how respondents moved through a survey. It reads a survey dataset and counts, for each question, who answered, who declined, and who was sent past it by the skip logic. The results are a flow map that opens in your browser and an Excel tracker.

<img width="900" alt="surveymap flow map of a political survey" src="images/surveymap_flow.png" />

*A twelve-item poll. The items run left to right in questionnaire order along a central line, the spine. Where a question's answer determines what comes next, the spine divides into lanes. Dashed grey boxes are questions that lane was never shown.*

## Use case

Suppose you have a survey with skip logic. Some questions were asked of everyone, some only of people who answered an earlier question a particular way, and some collected far fewer answers than you expected. `describe` and `misstable` show that a column is 52% missing. They do not show whether 52% of people refused to answer or 52% of people were never shown the question at all. If people refused, you have a question-wording problem that you can fix. If they were never shown the question, the instrument is working correctly.

<img width="900" alt="surveymap figure exported as PNG" src="images/surveymap_figure.png" />

`surveymap` separates the two for every item, and draws the path through the questionnaire that the answers imply.

```stata
surveymap
surveymap draw
```

The first command reads the data in memory and prints a receipt. The second opens the map in your browser.

## Install

The package contains the commands and a help file. It does not need any other Stata packages or Python, and it downloads nothing at run time.

```stata
ssc install surveymap
```

To install the development version from this repository instead:

```stata
net install surveymap, from("https://raw.githubusercontent.com/ericabooth/surveymap-stata-public/main/") replace
discard
which surveymap
help surveymap
```

The package includes `surveymap.pkg` and `stata.toc`, so Stata's installer downloads all the files in one call and you do not have to set an `adopath`.

Requires Stata 16 or later (the first version with frames). The map is a self-contained HTML page that opens with no internet connection and runs no JavaScript.

## Start here

```stata
surveymap demo
```

This writes a 600-person survey with a consent question, an age question, a party question, and a voting question that routes voters around the reason-for-not-voting item. It then scans the survey, prints the receipt, and prints the commands to run next.

## The receipt

A scan prints one line per item, in questionnaire order:

```
   #  item         answered      declined    not shown   routed around by
   7  q5_voted        1,133 (94.4%)      28      39  q1_consent==0
   8  q6_whovote        578 (48.2%)      22     600  q4_reg==0; q5_vo~
   9  q7_whynot         507 (42.2%)      26     667  q5_voted==1
  15  q13_income        941 (78.4%)     220      39  q1_consent==0
```

`q6_whovote` and `q13_income` both look badly answered, but for opposite reasons. `q6_whovote` was never shown to 600 people, because it asks who you voted for and only people who had just said they voted see it. `q13_income` was shown to nearly everyone, and 220 of them refused. The two counts are in adjacent columns of the table, and you would respond to them in completely different ways.

These labels mean the same thing in the receipt, the tracker, and the maps:

| | meaning |
|---|---|
| **answered** | a real answer |
| **declined** | extended missing (`.a` to `.z`: don't know, refused), or any code you list in `nonresponse()` |
| **not shown** | system missing (`.`), which is what skip logic produces |

The scan also checks its own arithmetic. A respondent in scope is counted in exactly one of answered, declined or not shown at each item, so those three counts have to add to the sample on every row. The receipt reports the result, because you cannot see from a map that its arithmetic is wrong. `r(N_unbalanced)` is the number of items that failed. The result is also recorded in the journal (the file of counts that the scan writes), so someone who opens the file later can see that the check was run.

## Showing the paths people took

A survey with little skip logic draws as a single line of boxes, which shows who was asked what and nothing else. The commands and options below add the paths that people took through it, and you can combine them freely.

All the HTML pages include a section called **How to read this map, step by step**, which uses the names of your survey's own items and gates (a gate is a question that splits the map into lanes). The map page adds the full record as a table, and the paths page lists its largest flows and most common complete paths.

### The response braid

`surveymap paths` follows the answers instead of the routing. Each item becomes a column, and its `top(k)` most common answers are blocks in that column. A ribbon between two blocks shows the respondents who gave both answers on consecutive items. The remaining answers are pooled into *other answers*, and *no answer recorded* contains everyone with nothing on the item. Every respondent in scope is in exactly one block of each column, so the columns add back to the sample, and the regression tests check that.

A table under the figure lists the largest item-to-item flows, then the ten most common complete paths from end to end. When half or more of the interviews follow a unique route, the page says so and directs the reader to the ribbons. When a `highlight(paths #)` covers less than five percent of the scope, the caption says that too.

<img width="900" alt="surveymap paths response braid" src="images/surveymap_paths.png" />

*The gallery's fake 1,200-person poll as a braid: consent, party, turnout, approval. The grey blocks are pooled and missing answers, and the table under the figure lists the most common complete paths.*

You can run this example as typed, because it uses data that come with Stata:

```stata
sysuse nlsw88, clear
surveymap paths married collgrad union, top(2) out(flows.tsv) saving(flows.html)
```

### Highlighting paths

`highlight()` keeps the flows you want a reader to see first and fades the other ribbons. `highlight(paths 3)` keeps the three most common complete paths, prints them in bold in the table, and gives their combined share in the caption. `highlight(union = 1)` keeps the ribbons into and out of one answer block (`other` and `noanswer` name the grey blocks). The option also works on `surveymap draw` with a paths journal, so you can redraw a journal with different highlights without rescanning.

```stata
surveymap paths married collgrad union, top(2) highlight(paths 2) saving(flows.html) replace
surveymap draw flows.tsv, highlight(union = 1) saving(flows2.html) replace
```

<img width="900" alt="surveymap paths braid with the two most common paths highlighted" src="images/surveymap_paths_hl.png" />

*The same braid with `highlight(paths 2)`. The two most common complete routes keep full colour and are in bold in the table, and everything else fades.*

### Showing the top answers in each box

`responses(3)` adds each item's three most common answers to its box on the routing map, drawn as share bars. The remaining answers are pooled into *other answers*, and the declined share has its own row. The denominator is the people the item was put to (answered plus declined), so the rows inside a box account for everyone who saw the question. Items with more than 30 distinct values are skipped, with a note advising `branch(age = cut(...))` instead.

```stata
surveymap, responses(3)
```

### Mapping one subgroup

An `if` restriction follows only the respondents it selects through the questionnaire. It works on the paths view and on the scan, and the page states the restriction: the map opens with `scope: only respondents where ...`.

```stata
surveymap paths q1 q2 q3 if inlist(party, 2, 3) & age > 40
```

### Splitting by response behaviour

`profile()` splits the routing map by what respondents did rather than what they answered. The section "Splitting by what the respondent did" describes it.

```stata
surveymap, profile(declined)
```

## Using it on a real survey file

A delivered survey file is wider than the questionnaire. It also has record ids, sample-frame columns from a voter or panel list, interviewer admin, vendor recodes, and verbatim text. If you map all of it, the map is hard to read, and the routing detector can flag columns that were never questions as branching.

```stata
surveymap [pweight=wtfinal], exclude(respid interviewer) nostrings
```

A blank does not always come from skip logic. An item is blank because the respondent was routed past it, or because a sample-frame column does not apply to them, or because, under a split ballot, they were asked the other version. (In one real file every voter-file column was blank for all the panel respondents, who are never matched to the voter file.) The map is meant for the first case, and you should exclude the columns that are blank for the other two reasons. The detector works only from the answers, so read a detected gate as a claim to check.

## Weights

`pweight`s are allowed, and `surveymap` keeps both the unweighted and the weighted counts. The unweighted count describes the people interviewed, so it is the denominator for who was asked what. The weighted count describes the estimate. With weights, the journal also has `w_asked`, `w_answered` and `pct_answered_w`, and the receipt has a `wtd%` column.

```
   #  item         answered      declined    not shown   wtd%   routed around by
   4  Q8                  294 (26.8%)       0     805     28.4  Q7==0
```

A respondent whose weight is zero is out of scope, as in a weighted estimate, so the respondent count becomes the positive-weight base. The weight itself is never mapped as an item.

The map shows unweighted counts and weighted answer rates. Its caption says so, which lets a reader tell a weighted map from an unweighted one. The share printed on each lane, and the shares of each answer that `responses()` adds, are unweighted, and the caption says that too.

## Checking the map against the questionnaire

Survey projects usually keep their own table of the skip logic. That table and this map are independent accounts of the same routing, so you can check one against the other:

```stata
surveymap, verify(skiplogic.csv)
```

The file needs a header naming at least `varname` and `expected_n`. The declared items are compared with what the answers show, and `r(N_mismatch)` returns the number of declared items where the two disagree.

An item that the map routes but the table does not mention is usually an undocumented filter, or a small-cell correlation. If the table declares a gate that the answer counts do not reproduce, follow that one up first, because the questionnaire and the file disagree about who was asked.

You can also work in the other direction. On a new delivery, scan first and use the `gated_by` output as the draft skip-logic table, then check that draft against the questionnaire.

`verify()` adds its results to the journal as `note` rows. When an item disagrees, the HTML map and the mermaid text mark it with `!?`, on the spine or in a lane, and the HTML page shows the declared and observed counts on hover. The PNG/SVG figure does not show the mark. The journal schema is append-only and read by name, so a program that ignores those rows is not affected by them, and a journal written without `verify()` draws as before. `!?` means the questionnaire and the file disagree, while `!!` still means the declines on an item come to more than 5 percent of the respondents in scope.

## Branching

Name the questions whose answers should split the flow, and their categories become lanes:

```stata
surveymap, branch(party)                    // every category is a lane
surveymap, branch(party = 1 2 3)            // these; everything else pools into "other"
surveymap, branch(party = 1/3 5)            // numlists expand
surveymap, branch(party = 1 3, voted = 1)   // two gates, comma separated
surveymap, branch(party, voted)             // two gates, every category of each
```

A gate has one lane for each category you kept, one **other** lane for the rest, and one **no answer** lane for people who left the gate blank. It has at most 30 lanes of its own, and respondents in any further categories are in the **other** lane. The lane counts sum to the number of respondents in scope, so nobody is lost and nobody is double counted. The regression tests check this on every gate.

The lanes open at the questions the gate affects, which may not be in the next column. A party question asked early can gate primary-turnout questions much later, and the lanes are drawn at those later questions. The map heads the block with **split by party** so you know which question opened it.

To use a continuous item as a gate, you say where to cut it. Age in years, for example, has too many values to give each one a lane:

```stata
surveymap, branch(age = cut(25 35 45 65))   // age bands cut at 25, 35, 45, 65
surveymap, branch(hhinc = q(4))             // quartile bands
```

There is no default cut. Where to divide age is a decision about the population you are describing, and a break chosen by software becomes a stated fact in a figure somebody else reuses. You make the choice, and the journal records it. Everyone below the first break is in the first lane, and everyone at or above the last break is in the top one, so nobody falls outside the bands. This differs from `egen cut, at()`, which leaves both tails missing. Lanes that dropped the tails would no longer add up to the sample.

With no `branch()`, `surveymap` draws the two questions that route the most respondents. The map heads each block with its question, and `r(gates)` stores the names, so you can see what was chosen and name a different gate if you care more about another one.

<img width="820" alt="surveymap lanes split by party" src="images/surveymap_lanes.png" />

*Split by party. Democrats answer the Democratic primary question and are routed around the Republican one, and Republicans the reverse. Independents answer both. The smallest category, *Something else*, becomes the **other** lane, and people who would not give a party form their own lane. The five lanes sum to the sample, and they rejoin the spine at the dot.*

## Splitting by what the respondent did

`branch()` splits the map by an answer, so the lanes show what Republicans did and what Democrats did. `profile()` splits it by something the respondent did while answering, so the lanes show what the people who left items blank did. Use it when you want to know whether nonresponse is concentrated in one kind of respondent or spread evenly, and *where* along the instrument it happened.

```stata
surveymap, profile(declined)                  // % of asked items left unanswered
surveymap, profile(declined = cut(10 25))     // breaks read as percentages
surveymap, profile(refused) refusedcode(.b)  // the survey's own refusal code
surveymap, profile(breakoff)                  // where they stopped answering
surveymap, profile(asked = q(4))              // how far the routing carried them
```

The first three measures are shares because skip logic sends different respondents to different numbers of questions. A Democrat and a Republican on a split-ballot instrument have different denominators, so you can compare their shares of declines but not their counts. The share divides by the items the respondent was asked. An item a skip routed around is in neither the numerator nor the denominator, because counting it as a decline would make a well-behaved respondent on a long branch look like a bad one. NCES Statistical Standard 1-3-5 and the AAPOR *Standard Definitions* (10th ed., 2023) both define the item base this way.

By default a share is cut only at zero, which gives you **none** and **at least one**. Zero is the only boundary on this measure that is not a judgement call. A threshold like "declined more than 20 percent" is a decision about what counts as a lot. AAPOR is explicit that such a boundary belongs to the researcher and has to be declared, so `surveymap` does not supply one. Set your own with `cut()`, and the journal records that you did.

A lane built this way is descriptive. It shows where answers were not obtained. Whether that distorts an estimate depends on whether the people who declined differ on the thing being measured, and you cannot establish that from response data alone. Groves and Peytcheva's meta-analysis of 59 nonresponse bias studies found the nonresponse rate is by itself a poor predictor of nonresponse bias, and Groves (2006) put the variance in bias it explains at about 11%. A high nonresponse rate is not, on its own, evidence of a biased estimate. The *amount* of declining inside a lane you defined by declining is also true by construction, so the finding is *where* it happened. Derived gates are drawn with their own shape and labelled `derived, not asked`, and the journal records the caveat.

The package refuses to build some conditions. `profile(exaggerator)` stops with a message that gives the reason. People who over-report a socially desirable answer resemble people who report it honestly on everything a survey records. Ansolabehere and Hersh's fifty-state vote validation found over-reporters look like voters on demographics and attitudes alike. A flag built from the answers alone reproduces the profile of the behaviour and not of the misreporting, so it labels older, better-educated, more engaged respondents as liars. To measure over-reporting you need an external record to validate against, or an instrument designed for it: a list experiment, randomised response, or planted foils.

`profile(straightlining)` is refused for a different reason. Non-differentiation can be measured, but only inside a named battery of items that share a response scale, and only where answering the same way down that battery would be implausible. Where a straight line is a plausible set of answers, Schonlau and Toepoel found 15 to 40% of respondents produce one, against under 2% where it is implausible, and no index separates those two cases. Non-differentiation is also more common among respondents with less schooling (Krosnick and Alwin 1988), and attention-check failure correlates with substantive characteristics in the same way (Berinsky, Margolis and Sances 2014), so a lane built on it is partly a lane built on education. A survey file does not record which items share a response scale, so the package does not infer the battery.

You can compare `profile(refused)` with `profile(dontknow)` instead. Shoemaker, Eichholz and Skewes found don't-know associated with the cognitive effort a question demands, and refusal associated with effort *and* with how sensitive the question is. Refusals concentrated on an income block are evidence about sensitivity, and don't-knows spread across an attitude battery are evidence about burden. The two problems have different fixes, so the package reports them separately and does not add them together.

## Mermaid maps on GitHub

`export(mermaid)` writes text that GitHub, Quarto and VS Code draw as a diagram, so you have no image file to keep in sync with a README or a report. This block is the command's own output, pasted without its first two lines, which set the style and record the date:

```mermaid
flowchart LR
  accTitle: surveymap flow of the vote-turnout branch
  accDescr {
    1,200 respondents, 4 items, 1 gate. Items run left to right in questionnaire order. A gate fans the sample into lanes that rejoin the spine at the end of its segment. A dashed node is a cell the lane was routed around. Two exclamation marks flag a warning.
  }
  classDef default fill:#ffffff,stroke:#5a5a5a,color:#1a1a1a,stroke-width:1px;
  classDef smghost fill:#fbfbfb,stroke:#b0b0b0,stroke-dasharray: 5 4,color:#8a8a8a,stroke-width:1px;
  classDef smwarn fill:#ffffff,stroke:#4a6d8c,stroke-width:2px,color:#1a1a1a;
  classDef smgate fill:#eef2f6,stroke:#4a6d8c,stroke-width:1.5px,color:#1a1a1a;
  n1{{"q5_voted<br/>1,133 (94.4%)"}}
  subgraph SG1x1["q5_voted = No · 533"]
  n2v1["q6_whovote<br/>skipped"]
  n3v1["q7_whynot<br/>507 (95.1%)"]
  end
  subgraph SG1x2["q5_voted = Yes · 600"]
  n2v2["q6_whovote<br/>578 (96.3%)"]
  n3v2["q7_whynot<br/>skipped"]
  end
  subgraph SG1x3["q5_voted = no answer · 67"]
  n2v3["q6_whovote<br/>skipped"]
  n3v3["q7_whynot<br/>skipped"]
  end
  n4["q8_approve<br/>1,053 (87.8%)<br/>!! nonresp 108"]
  n1 --> n2v1
  n2v1 --> n3v1
  n3v1 --> n4
  n1 --> n2v2
  n2v2 --> n3v2
  n3v2 --> n4
  n1 --> n2v3
  n2v3 --> n3v3
  n3v3 --> n4
  class n1 smgate;
  class n2v1,n3v2,n2v3,n3v3 smghost;
  class n4 smwarn;
```


`layout(vertical)` turns the map on its side. In both layouts the lanes are labelled `subgraph` blocks. A report page scrolls down, so the vertical map is usually the one you want in a document, and the horizontal default suits a slide. The example below starts two questions earlier.

```mermaid
flowchart TB
  accTitle: surveymap flow of the vote-turnout branch
  accDescr {
    1,200 respondents, 6 items, 1 gate. Items run top to bottom in questionnaire order. A gate fans the sample into lanes that rejoin the spine at the end of its segment. A dashed node is a cell the lane was routed around. Two exclamation marks flag a warning.
  }
  classDef default fill:#ffffff,stroke:#5a5a5a,color:#1a1a1a,stroke-width:1px;
  classDef smghost fill:#fbfbfb,stroke:#b0b0b0,stroke-dasharray: 5 4,color:#8a8a8a,stroke-width:1px;
  classDef smwarn fill:#ffffff,stroke:#4a6d8c,stroke-width:2px,color:#1a1a1a;
  classDef smgate fill:#eef2f6,stroke:#4a6d8c,stroke-width:1.5px,color:#1a1a1a;
  n1["q1_consent<br/>1,200 (100.0%)"]
  n2["q3_party<br/>1,074 (89.5%)<br/>!! nonresp 87"]
  n3{{"q5_voted<br/>1,133 (94.4%)"}}
  subgraph SG3x1["q5_voted = No · 533"]
  n4v1["q6_whovote<br/>skipped"]
  n5v1["q7_whynot<br/>507 (95.1%)"]
  end
  subgraph SG3x2["q5_voted = Yes · 600"]
  n4v2["q6_whovote<br/>578 (96.3%)"]
  n5v2["q7_whynot<br/>skipped"]
  end
  subgraph SG3x3["q5_voted = no answer · 67"]
  n4v3["q6_whovote<br/>skipped"]
  n5v3["q7_whynot<br/>skipped"]
  end
  n6["q8_approve<br/>1,053 (87.8%)<br/>!! nonresp 108"]
  n1 --> n2
  n2 --> n3
  n3 --> n4v1
  n4v1 --> n5v1
  n5v1 --> n6
  n3 --> n4v2
  n4v2 --> n5v2
  n5v2 --> n6
  n3 --> n4v3
  n4v3 --> n5v3
  n5v3 --> n6
  class n3 smgate;
  class n4v1,n5v2,n4v3,n5v3 smghost;
  class n2,n6 smwarn;
```

## How routing is found

A `.dta` file has no questionnaire spec in it, so `surveymap` infers the routing from the answers. A category is recorded as routing people around a later item when almost nobody in that lane answered it while the other lanes did: at most 2% inside, at least 50% outside. `detect(# #)` changes both thresholds.

The detector can only report what the answers show. If everyone in a category happened not to answer an item, that looks the same as an item they were never shown, and the receipt says so once. Check a detected gate before you rely on it, and name the gates yourself when you know the instrument.

## Pruning noisy branches

A gate with a long tail of small categories produces a map nobody can read. `surveymap` therefore folds the small ones into one **other** lane by three rules: `prune(5)` for a share of the sample, `minn(30)` for a headcount, and `maxcats(6)` for how many lanes to keep. Those values are the defaults, and `noprune` keeps every category.

The journal keeps every category whatever the rules say, and the folding happens when the map is built, so you can change the rules without reading the data again:

```stata
surveymap, branch(party)
surveymap draw, prune(10)
surveymap draw, noprune
```

## Drawing the map

```stata
surveymap draw                                        // HTML, opens in your browser
surveymap draw, saving(flow_frag.html) embed replace  // a fragment for a report page
surveymap draw, export(mermaid) saving(flow) replace  // text GitHub renders itself
surveymap draw, export(png) saving(figures/flow)      // a figure for a paper; the figures folder must exist
```

The files that `surveymap` names for you (`survey_journal.tsv`, `surveymap_map.html` and its `.mmd`/`.png` siblings, `surveymap_paths.tsv`/`.html`, `surveymap_tracker.xlsx`) are overwritten on every scan, draw or export, so you can rescan and redraw freely. A file you name with `out()` or `saving()` needs `replace` before `surveymap` will write over it. The exception is `surveymap band`, which always overwrites the file named in `saving()`.

Items run left to right on a spine. The boxes show the item's name, its label, and the count and percent who answered, with `!!` on items where the declines come to more than 5 percent of the respondents in scope. Where a gate splits the sample, the spine divides into a fan of lanes, and a dashed grey box is an item that lane was routed around. The lanes rejoin at a dot and the spine continues. Hover over a box to see its full record.

`layout(vertical)` turns the map on its side, so that items run down the page and a gate spreads its lanes across it, one column per lane. It applies to all four `export()` formats.

```stata
surveymap draw, layout(vertical) saving(flow_tall.html) replace
surveymap draw, export(mermaid) layout(vertical) saving(flow_tall) replace
```

Use the vertical layout when the map is going into a report or a README, because a page scrolls down and a long instrument is taller than any screen is wide. The horizontal default suits a slide and a wide monitor. In mermaid, both layouts draw the lanes as labelled `subgraph` blocks, so a reader does not have to infer the grouping from where the boxes are placed. Both layouts read the same journal, so you can write one of each without rescanning.

A mermaid file declares the lanes in order, starting with lane 1, but the order they are *drawn* in is set by the program that displays the file, and those programs disagree: mermaid-cli and GitHub lay the same file out in opposite orders. Lanes are therefore labelled with the answer that opened them, and nothing depends on where they are drawn. When you need a fixed order, as you do for a banded gate whose lanes run low to high, use the HTML map or the `export(png)` figure, which `surveymap` lays out itself.

Under the figure, the page has a `<details>` block that contains the whole map as a table, because not everyone can read a diagram. The table has one row per item, with answered, declined, not shown, and what routed it. The figure is marked `role="img"`, points at its own title and description, and is taken out of the keyboard tab order so a forty-node map does not become forty tab stops.

The page has no height cap and scrolls sideways, because a survey is wider than it is tall. The `embed` fragment is scoped so it cannot restyle the page you paste it into. The package includes the check that tests this (`tests/embedcheck/check_embed_scoping.py`), which fails any fragment containing an unscoped selector, a script, or a page wrapper.

`export(png)` and `export(svg)` draw the same figure with Stata's own graph engine, for a paper or a slide. Asking for either one writes both.

<img width="900" alt="surveymap figure exported as PNG" src="images/surveymap_figure.png" />

A figure with too many columns is hard to read, so past `maxnodes()` drawn columns (default 14) `surveymap` stops and points you to the HTML page, which scrolls and has the full record on hover. A fan counts as one column however many items it contains, because the limit is on how much a reader has to follow.

The PNG is 2000 pixels wide unless you set `width(#)`, a whole number of pixels from 400 to 8000. Use a wider PNG for a poster or a slide on a large screen:

```stata
surveymap draw, export(png) saving(figures/flow) width(3000) replace
```

`width()` changes the PNG only, because the SVG is scalable already. A value outside 400 to 8000, or one that is not a whole number, stops `draw` with r(198) before any file is written. With `export(html)` or `export(mermaid)` no PNG is written, so `draw` prints a note and ignores `width()`.

## The band chart

The PNG and SVG versions of the flow map stop past `maxnodes()` drawn columns, and on a 230-item instrument no arrangement of boxes and lanes fits on a page. `surveymap band` has no such limit. It draws one thin column per item, in questionnaire order, divided into answered, declined and not shown, which stack to the whole sample.

```stata
surveymap band
surveymap band journal.tsv, saving(leaks.png) replace
```

<img width="900" alt="surveymap band chart" src="images/surveymap_band.png" />

*Each column is one item. `q6_whovote` and `q7_whynot` are half **not shown**, because of the vote filter. `q13_income` was shown to nearly everyone and has the widest **declined** band, which is 220 people refusing. In a "percent missing" table, the skipped items and the refused one would look the same.*

The band chart answers a different question from the map. The map shows who was asked what. The band chart shows where along the instrument the answers stop coming, on one page, for a questionnaire of any length. Like `draw`, it reads the journal the last scan wrote when you don't name one. It has the shape of TraMineR's state-distribution plot and is drawn with `twoway`, with one bar per item on a short survey and a filled area once there are more items than bars can show.

A name in `saving()` without an extension becomes a `.png`. When `saving()` names a bitmap (`.png`, `.tif`, `.gif` or `.jpg`), the file is 2400 pixels wide unless you set `width(#)`, from 400 to 8000, as for `draw`. With a vector file such as `.svg` or `.pdf`, `band` prints a note and ignores `width()`.

```stata
surveymap band journal.tsv, saving(leaks.png) width(3600) replace
```

The columns are drawn from the three counts. When a journal's counts don't add to the sample, `band` prints a warning, draws every column over that item's own total instead of the sample, states that in the note, and returns the largest gap in `r(devmax)`. On a journal this package wrote, expect zero, because the scan checks the same arithmetic.

## The Excel tracker

```stata
surveymap export, saving(flow.xlsx) replace
```

The workbook has three sheets:

- `sm_items` has one row per item: asked, answered, declined, not shown, and what routed it.
- `sm_branches` has one row per gate category.
- `sm_flow` has one row per lane and item, with the lane's answer rate, answered as a share of the lane, and whether it was skipped.

Counts are stored as numbers, so you can sort and filter them in Excel.

The map can hide the small lanes while the workbook keeps all of them. Add `noprune` to the export, and the tracker is complete whatever the drawing shows. `format(dta)` and `format(csv)` write the journal as data to merge with anything else you track.

## Works with datadictionary

[`datadictionary`](https://github.com/ericabooth/datadictionary-stata-public) documents a survey's variables: types, labels, value labels, summary statistics, and how labels changed across waves. `surveymap` documents how respondents moved through them. The two join on the variable name, and neither requires the other to be installed.

To add flow columns to the codebook:

```stata
surveymap, branch(party) out(flow.tsv) replace
datadictionary, excel(codebook.xlsx) flow(flow.tsv) replace
```

This adds `pct_answered_sm` and `skipped_by_sm` to the Variables sheet. To add flow sheets to the codebook workbook instead:

```stata
datadictionary, excel(codebook.xlsx) replace
surveymap export, dictionary(codebook.xlsx)
```

This leaves the sheets `datadictionary` wrote untouched and adds the three `sm_` sheets beside them. The workbook then contains the item definitions, the response distributions, the label history, and the flow.

## Commands

| command | what it does |
|---|---|
| `surveymap` *[varlist]* *[weight]* | scan the data, write the journal, and print the receipt |
| `surveymap demo` | write a small survey, scan it, show the output |
| `surveymap paths` *varlist* | the response braid: every complete answer sequence, as an HTML flow |
| `surveymap draw` | the flow map: HTML, mermaid, or a PNG/SVG figure |
| `surveymap band` *[journal]* | the band chart: one stacked column per item |
| `surveymap export` | the tracker: `.xlsx`, `.dta`, or `.csv` |
| `surveymap receipt` *journal* | reprint a receipt from a saved journal |
| `surveymap clear` | clear the stored journal path, without changing any files |

A varlist chooses which items to map, and the columns keep their dataset order either way. `if` and `in` restrict who is in scope, and all counts are computed within that scope. The data in memory are never modified.

### Stored results

| result | what it contains |
|---|---|
| `r(N)`, `r(K_items)`, `r(N_gates)` | respondents in scope, items mapped, gates drawn |
| `r(N_unbalanced)` | items whose three counts do not add to the sample; assert this is 0 |
| `r(N_mismatch)`, `r(mismatched)`, `r(notmapped)` | after `verify()`: declared gates the counts contradict, and which items |
| `r(n_sequences)`, `r(n_unique)` | after `paths`: distinct complete sequences, and interviews on unique routes |
| `r(nitems)`, `r(devmax)` | after `band`: columns drawn, and the largest gap between an item's three counts and the sample (assert 0) |
| `r(journal)`, `r(gates)` | the journal file, and the gate variables drawn |
| `r(output)`, `r(file)` | after `draw`: the file it wrote; after `export`: the tracker it wrote |

## Related work

`surveymap` draws boxes and lanes because a survey node has to show more than a width: the item, its label, how many were asked, how many answered, how many declined. The programs below draw flows in other shapes and are the better tool when that is the shape you want.

- [`sankey`](https://github.com/asjadnaqvi/stata-sankey) and `alluvial` (@asjadnaqvi via https://github.com/asjadnaqvi): ribbons whose width is the count, from `from`/`to`/`value` data. Mermaid's own [`sankey-beta`](https://mermaid.js.org/syntax/sankey.html) does the same from three CSV columns. Use one of them when two or three transitions are all you need to show. The `surveymap draw` flow map does not encode counts as widths. Readers of a ribbon diagram expect the widths at a node to add up, and on a questionnaire they do not, because the people who declined an item leave a gap that a reader takes for attrition already explained. Also, on a 15 to 40 item instrument the smallest flows fall below a pixel, so a path taken by nobody disappears, which on a QC map is usually the finding you most wanted.
- [`flowchart`](https://ideas.repec.org/c/boc/bocode/s458387.html) (Dodd): CONSORT and PRISMA subject-disposition figures as LaTeX PGF/TikZ. It needs LaTeX, and you supply the counts.
- [`direct_flow`](https://rlpacheco.github.io/direct_flow) (Pacheco, Martimbianco and Riera): systematic-review study-selection flowcharts, again from counts you supply.
- `statflow`: an Excel sheet of logic, variable, statistic and value, with the value column rewritten from the data. You set the shape and it fills in the numbers.
- [`datadictionary`](https://github.com/ericabooth/datadictionary-stata-public) (Booth): the codebook side, which you can connect in both directions as described above.
- [`mergemap`](https://github.com/ericabooth/mergemap-stata-public) (Booth): maps how the datasets were assembled, where `surveymap` covers movement through one dataset's columns.
- In official Stata, `misstable` summarises missingness patterns and `tabulate, missing` shows one crosstab. They do not separate a refusal from a skip or follow the flow across the instrument.

## Repository layout

| path | contents |
|---|---|
| `src/` | the package: `surveymap.ado`, the `_sm_*` helpers, and the help file |
| `tests/` | the regression tests, the fake-survey fixture, and the fragment-scoping check |
| `gallery/` | the example outputs, regenerated from scratch by `gallery/runall.do` |
| `proto/` | the journal schema and the example files that the programs reading a journal are tested against |
| `images/` | the screenshots in this README |

## Testing

```stata
cd tests
do surveymap_pkgtest.do
```

The do-file runs 462 checks in 30 blocks. They cover:

- the fixture's known routing, the branch parser, banding a continuous gate, lane partitioning, and pruning at scan and at draw time
- the derived conditions and the ones the package refuses to build
- the arithmetic: the three counts, the response rows and their exact partition of the answered count, and the response braid, where columns, ribbons and complete paths all partition the scope
- weights, `exclude()`/`nostrings`, and `verify()`, including how a disagreement is drawn
- the band chart at 230 items, both layouts of the maps, the pixel width of every PNG `width()` sets, the scope text on the page, and the fragment's scoping
- the Excel tracker and both directions of the `datadictionary` connection

The gallery is a second, coarser test. It rebuilds the example files from one fake survey and counts its own failures, because a Stata do-file can abort and still leave the runner reporting success.

```stata
cd gallery
do runall.do
```

Two checks of the pages run outside Stata. `check_map_geometry.py` reads the coordinates of a map and reports a box off the canvas, two boxes on top of each other, or a lane heading with nothing under it. `check_embed_scoping.py` reports a fragment that contains an unscoped selector, a script, or a page wrapper.

```bash
python3 tests/svgcheck/check_map_geometry.py gallery/*.html
```

## Companion book

`surveymap` is used in Chapter 5 of:

Booth, E. A., and E. Teas. January 2027. *Applied Program Evaluation Using Stata:
A Practical Workflow from Data to Deliverables*. Austin, TX: Applied Evidence Press.
<https://ericabooth.github.io/applied-evaluation-stata/>

## Author and license

Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com). MIT licensed; see [LICENSE](LICENSE).
Issues and suggestions: [github.com/ericabooth/surveymap-stata-public/issues](https://github.com/ericabooth/surveymap-stata-public/issues)
