# Citation rules: sourcing, verification and referencing style

The workspace's shared source-verification policy, plus example templates for one family of
referencing style. Read it whenever you write, check or edit a citation: `drafter` while drafting,
`fact-checker` at verification, `vetter` at the compliance gate, and the lead agent on any small edit
that touches a citation.

## Which style applies

1. The referencing style the current brief requires.
2. Otherwise the default referencing style in `.claude/student-profile.md`.
3. If the student has saved their university's style guide in `Templates/`, read it. The style
   guide wins over every example in this file.

The templates in "Example author-date templates" below show one author-date (Harvard-type) style.
They are labelled examples, not a claim about any particular university. Do not apply them when the
brief or the student's style guide requires something different. A numeric style (for example IEEE
or Vancouver) numbers sources in the order they first appear in the text, and the reference list
follows that numbering: check every number against its list entry and every list entry against a
number, in both directions, by hand.

If the brief names a style and no guide is saved, follow the brief and record in the plan that the
templates were taken from the brief's wording, not from a saved guide. If a template's format matters
and the guide is not saved, ask the student to save the guide or confirm the format.

Lecture decks, course guides, module notes and library pages are cited only if the brief or the
student says so. Prefer the underlying external source.

**Mechanical check:** `pwsh -File .claude/scripts/check-citations.ps1 <draft.md>` assumes an
author-date style (author surname and year in brackets). It flags recognised author/date forms,
et al. thresholds, serial commas and possible in-text/list mismatches. It does not understand
numeric styles such as IEEE, so on a numeric style treat its output as limited and check the
numbering by hand. It is a heuristic, not a complete citation parser or source proof. Confirm each
hit manually and audit unsupported forms, every reference, claim support and the reverse matching
direction.

---

## Example author-date templates

Everything from here to "Finding a source" is a labelled example of one author-date style. Where the
brief or the student's own style guide differs, theirs wins.

### An et al. rule that is easy to miss (example)

In this example style, **three or more authors take `et al.` in-text, from three and not from four.**

| Authors | In-text | Reference list |
|---|---|---|
| 1 | `(Friedman 1970)` | `Friedman M` |
| 2 | `(Hills and Welford 2005)` | `Hills J and Welford R` |
| 3 or more | `(Hancock et al. 2018)` | all names: `Hancock L, Ralph N and Martino FP` |

No serial comma before "and" anywhere in this example style, in-text or in the list:
`Mobbs D, Wise T, Suthana N, Guzmán N, Kriegeskorte N and Leibo JZ (2021)`. Other styles do the
opposite, so check which one you are in before applying either habit.

A rule like this was once written down and still shipped wrong in a submitted essay, because no
agent's job description said "check the form of the in-text citation". It is now `fact-checker`
check 2b, and the script tests it.

### Which date form goes where (example)

The full date is determined by source type, not taste.

| Source type | After the author | `accessed` date at the end |
|---|---|---|
| Newspaper or magazine article | **Day Month Year**, for example `(13 September 1970)` | No |
| Journal article | Year only | Only if no DOI |
| Book, edited book, book chapter | Year only | No |
| Report | Year only | Yes |
| Webpage | Year only | Yes |
| No date findable | `n.d.` | Yes |

In-text is always author + year, whatever the type. `Friedman M (13 September 1970)` in the list,
`(Friedman 1970)` in the body. The logic: a newspaper publishes daily, so the year alone does not
identify the issue; a journal has a volume and issue doing that job, and a book has an edition.

### Format templates (example)

Italics are `*asterisks*` in Markdown. The **container** is italicised: the journal, book,
newspaper or website the piece sits in. An article or chapter title takes single quotes and no
italics. A whole work that is its own container (a book, a report, a webpage) takes italics on
its own title.

#### Journal article, with DOI
```
Family Name Initial (Year) 'Article title', *Journal Name*, Volume(Issue):pages, doi:XX.XXXX/XXXXX
```
```
Papadopoulou M (2020) 'Supporting the development of early years students' professional identities
through an action research programme', *Educational Action Research*, 28(4):686-699,
doi:10.1080/09650792.2019.1652196.
```
No accessed date and no URL when a DOI is present. No page range: use `Article [number]`.

#### Journal article, no DOI, read online
```
Family Name Initial (Year) 'Article title', *Journal Name*, Volume(Issue):pages, accessed DD Month YYYY, Database Name.
```

#### Newspaper or magazine article
```
Family Name Initial (Day Month Year) 'Article title', *Name of Newspaper or Magazine*.
```
```
Yeates C (6 December 2021) 'CEO pay of big banks could be linked to climate change targets', *The Age*.
```
In-text: `(Yeates 2021)`. No author: start with the publication name, unitalicised, then the full
date: `Financial Review (7 August 2021) 'Small business response to COVID-19', *Financial Review*.`

#### Book
```
Family Name Initial (Year) *Title of book: subtitle*, [edition] edn, Publisher, Place of Publication.
```
```
Deegan C (2019) *An introduction to accounting: accountability in organisations and society*,
Cengage Learning Australia, Southbank.
```
Edition only if not the first.

#### Edited book
```
Family Name Initial (ed/s) (Year) *Title of book: subtitle*, [edition] edn, Publisher, Place of Publication.
```
```
Meiner S and Yeager JJ (eds) (2019) *Gerontologic nursing*, 6th edn, Elsevier, St. Louis.
```

#### Chapter in an edited book
```
Family Name Initial (Year) 'Chapter title: subtitle', in Editor Family Name Initial (ed/s) *Title of
book: subtitle*, Publisher, doi:number OR Place of Publication.
```
```
Sahai S, Goel R and Singh G (2021) 'Building the world of internet of things', in Abraham A,
Dash SY, Liang Y and Pani SK (eds) *Advanced soft computing techniques in data science, IoT and
cloud computing*, Springer International Publishing AG, doi:10.1007/978-3-030-75657-4.
```
In-text: `(Sahai et al. 2021)`, three authors, so et al.

#### Report
```
Organisation Name (Year) *Title of report*, [report number,] Publisher or Website name, accessed DD Month YYYY. URL
```
```
AASW (Australian Association of Social Workers) (2021) *Annual report 2020-2021*, AASW website,
accessed 13 December 2021.
```
This entry matches the organisation-author webpage form and was not checked against a full style
guide. **If a report's format matters, check the student's style guide rather than trusting it.**

#### Webpage, organisation author
```
Organisation Name (Year) *Title of webpage*, Website Name website, accessed DD Month YYYY. URL
```
```
WHO (World Health Organization) (2021) *WHO accelerates work on nutrition targets with new
commitments*, WHO website, accessed 9 December 2021. https://www.who.int/...
```
Full name first, then in-text by the abbreviation if widely recognised: `(WHO 2021)`.

#### Webpage, individual author
```
Family Name Initial (Year) *Title of webpage*, Website Name website, accessed DD Month YYYY. URL
```
```
Heath N (2021) *What is AI? Here's everything you need to know about artificial intelligence*,
ZDNet website, accessed 9 December 2021. https://www.zdnet.com/...
```

### Author formatting (example)

- One: `Family Name Initial`, for example `Smith J` or `Narayanan VG`. No comma between family name and initial.
- Two: `Smith J and Jones K`.
- Three or more: every name in the list, `Smith J, Jones K, Lee M and Brown P`. In-text
  `(Smith et al. 2020)`.
- Organisation: full name on first reference, then the abbreviation in-text if widely recognised.
- The name in-text must match the entry exactly, including `&` vs `and`. `Business & Human Rights
  Resource Centre` in the list means `(Business & Human Rights Resource Centre 2016)` in the body.

### Title formatting (example)

- Sentence case throughout: first word and proper nouns only.
- Preserve acronyms and product names as written (SAP S/4HANA, AI, PLOS ONE).
- Container titles italicised; article and chapter titles in single quotes, roman.

### Reference list (example, with rules that hold in most styles)

- Alphabetical by the first element of the entry: the family name, or the organisation name.
  `Freeman` before `Friedman` before `Hancock` before `Hillard` before `Hills`. A numeric style
  orders by first appearance instead.
- At the very end of the submission, inside the file, never a separate document.
- One entry per source, deduplicated.
- Terminal punctuation consistent across all entries; pick one and hold it.
- Every entry complete before delivery: publisher or website name, volume(issue) and pages or
  article number for journals, accessed date and URL for web sources. Same element order for
  every entry of one type. Marker feedback has flagged incomplete web and publication details.

---

## Finding a source

Only when a claim needs a source you do not already have.

1. **Search.** Prefer, in order: peer-reviewed journals and books; official bodies and standards
   (government, UN, regulators); established institutions and reputable industry or news
   publications. Avoid blogs, content farms, AI-generated pages. Unless the brief says otherwise:
   peer-reviewed for contested or causal claims; primary documents for institutional acts; NGO or
   news reporting where nothing peer-reviewed covers the ground; advocacy sources only when
   disclosed in-text. Read `.claude/student-profile.md` for any standing source preference.
2. **Check the module's own reading list first.** A source the lecturer set is the safest citation
   position there is.
3. **Open the claim-bearing source.** Confirm bibliographic identity and that the inspected passage
   supports the specific claim, not merely the topic. Check student-supplied references too.
   Do not cite a source for a claim it does not support.
4. **Record access limitations separately.** A live URL is not claim support; a blocked URL is not
   proof the source is false. A paywall does not invalidate text actually read through legitimate
   access or a supplied copy. Record the inspected copy/location and marker access limitation.
5. **Cite it** from verified metadata and inspected claim-bearing text using the required style.
   Preserve evidence in the shared fact-check report bound to assessed path/hash.

### When a fetch fails (403, timeout, bot block)

Search on the domain plus title keywords to confirm metadata, not the unread claim. Ask for
accessible/full-text material or leave CHECK for unverified support. If metadata remains incomplete:

```
STATUS: INCOMPLETE
MISSING: [author, year, ...]
URL: [the original]
ACTION REQUIRED: Provide missing details to complete citation.
```

### When nothing supports the claim

```
STATUS: NO SOURCE FOUND
CLAIM: [the claim]
ACTION REQUIRED: soften, remove, or re-scope the claim, or ask the student for a source.
```

**Hard rule: verify identity and claim support separately this session.** Search confirmation or
a student-supplied citation establishes a candidate/metadata only; read the claim-bearing text
before treating support as verified. Record passage/location, source and access limits in the
path/hash-bound evidence ledger. Never cite from memory, a guessed URL or plausible DOI.
Incomplete details or unread support stay marked, never invented or silently assumed.
