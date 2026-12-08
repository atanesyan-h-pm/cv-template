# A CV, explained

This is a LaTeX template for a CV and a cover letter. By the end of this page you will be able to build the example, put your own words in it, make a version for one job, and say why it looks the way it does. You need a terminal and a text editor. You do not need to know LaTeX.

Read it once from the top. After that, the [reference](#reference) is enough.

1. [What is this?](#1-what-is-this)
2. [Your first PDF](#2-your-first-pdf)
3. [Where things live](#3-where-things-live)
4. [Changing the words](#4-changing-the-words)
5. [One CV, many versions](#5-one-cv-many-versions)
6. [Why it looks like this](#6-why-it-looks-like-this)
7. [Two readers](#7-two-readers)
8. [What stays private](#8-what-stays-private)


## 1. What is this?

A CV is usually one file in which words and design are mixed. Change a word, and a line jumps to the next page. Change a font, and you do it forty times.

This project keeps them apart. You write the words in small text files. A program reads the words and the design, and prints a PDF.

```mermaid
flowchart LR
  A[Words<br>data/] --> C[Tectonic]
  B[Order<br>templates/] --> C
  D[Design<br>style/] --> C
  C --> E[PDF<br>build/]
```

> **Definition.** *LaTeX* is a language for describing documents. *Tectonic* is the program that turns it into a PDF.

**Check yourself.** You want a different red. Which of the three boxes on the left do you open?

<details><summary>Answer</summary>

Design. The words do not know what colour they are.

</details>


## 2. Your first PDF

Get the files and install the tools, once:

```sh
git clone https://github.com/atanesyan-h-pm/cv-template.git
cd cv-template
make install
```

Build the sample:

```sh
make sample
```

Open `build/sample.cv.pdf`. It is the life of the painter Martiros Saryan, from Wikipedia. The brandbook takes its six colours from Saryan’s flag proposal. Next to it are `sample.cv-dark.pdf` and `sample.letter.pdf`.

Now make it yours. Copy the sample words, change them, and build:

```sh
cp -R data/sample data/base
make base
```

The result is `build/my.cv.pdf`. To start the file names with your own name, write it in `local.mk`:

```make
PREFIX := firstname.lastname
.DEFAULT_GOAL := base
```

> **Note.** `make` looks at what has changed and builds only that. Run it twice, and the second time it has nothing to do.

**Try it.** Run `make help`. Which command deletes the PDFs, and why is that safe?

<details><summary>Answer</summary>

`make clean`. PDFs are results, not sources: `make all` makes them again.

</details>


## 3. Where things live

```
data/sample/          the words of the example, about Saryan. Public
  details.tex           name, title, city, contacts, document properties
  summary.tex           two or three sentences
  skills.tex
  experience.tex        which jobs, in which order
  experience/           one file per job
  education.tex
  letter.tex
data/base/            your own words: the same files. Git ignores it
data/applications/    one folder for each job you apply to. Git ignores it
templates/            the order of the sections
style/                the design, one subject per file
hasmikcv.cls          loads the design
fonts/                the typefaces and their licences
tools/                helper scripts
Makefile              what gets built, and from which words
local.mk              your settings. Git ignores it
```

For each PDF, the Makefile writes a short file in `build/.src/`. Open one: it says *use the words in this folder*, *fall back to that folder*, and *use the CV template*. Everything else follows from those.

**Check yourself.** Where would you move Education above Experience?

<details><summary>Answer</summary>

In `templates/cv.tex`. Order is neither words nor design.

</details>


## 4. Changing the words

A job is a file. This is the whole grammar:

```latex
\job[now]{January 2025 – Present}{Job title}{Company}{City, Country}
\more{\blurb{One sentence about the company.}}
\begin{itemize}
  \item A result, with a number you may share.
  \more{\item Something only the full CV needs to say.}
\end{itemize}
```

| You write | It means |
|---|---|
| `\job{dates}{title}{company}{place}` | A job, on a grey band |
| `[now]` | The current job: adds the red edge |
| `\item` | One bullet |
| `\blurb{...}` | A quiet line about the company |
| `\more{...}` | Leave this out of the short version |
| `\entry{dates}{name}{text}` | One line of education |
| `\facts{label}{text}` | One line of skills |

> **Beware.** Five characters mean something to LaTeX. Write `\&`, `\%`, `\#`, `\_` and `\$` to print them. A bare `%` is the worst: it hides the rest of its line without complaint.

**Try it.** In `data/sample/experience/paris.tex`, add a bullet that ends in `100%`, without the backslash. Build the sample. What happened to the sign? Fix it, then undo your change with `git checkout data/sample`.

**Try it.** Leave one job out of the sample without deleting its file.

<details><summary>Answer</summary>

Put `%` before its line in `data/sample/experience.tex`. The character that just hurt you is also useful.

</details>


## 5. One CV, many versions

A good application rarely uses the same CV twice. Make a folder for the job, and copy into it only the files you change:

```sh
mkdir -p data/applications/acme
cp data/base/summary.tex data/base/skills.tex data/applications/acme/
make app APP=acme
```

Every file that is not in the folder comes from `data/base`. This works for one job too: copy `data/base/experience/paris.tex` to `data/applications/acme/experience/paris.tex` and change only that job. The results are `build/my.cv.acme.pdf`, `build/my.cv-dark.acme.pdf` and `build/my.letter.acme.pdf`. `make apps` builds every application.

> **Note.** If you copied a whole folder, `tools/dedupe-applications.sh --dry-run` shows the files that are the same as in `data/base`. Without `--dry-run`, it moves them aside, and nothing is deleted.

The CV is on white paper, and the Makefile also makes a dark version. Other options change how the same words are printed:

| Option | Effect |
|---|---|
| `dark` | Black page, white type. The `cv-dark` PDF has it |
| `short` | Leaves out everything in `\more{...}` |
| `measure` | Lines 65 characters wide, as on the site. Longer document |
| `photo` | A round photo from `photo.jpg`. Off by default |

**Try it.** Make a short version of the sample.

<details><summary>Answer</summary>

`make -B sample OPTIONS=short`. `-B` builds again even when nothing changed.

</details>


## 6. Why it looks like this

Design is a list of decisions. These are the ones that matter here.

**Sixty, thirty, ten.** The site is 60% black, 30% white and 10% grey. The CV follows it in spirit: black ground, white words, grey bands. The bands cover about a tenth of the page.

**Colour marks a function.** Grey says *a job starts here*. Red says *this is the current one*. Nothing is red because it looks nice.

**Six colours, together or not at all.** They appear once on a page, as the line at the top.

**One job per typeface.** Archivo ExtraCondensed for headlines, Newsreader for reading, IBM Plex Mono for facts such as dates.

**One unit.** The screen grid is built on 8 pixels, which is 6 points on paper. Margins, bands and body lines are multiples of it.

**One column.** Software reads it in the right order, and a person does not have to choose where to look.

> **An honest exception.** The brandbook says text should be no wider than 65 characters. The CV is wider, because at 65 it needs three pages. A rule you break knowingly is a decision. A rule you break without noticing is a mistake.


## 7. Two readers

Most CVs are read twice: first by software, then by a person in a hurry.

> **Definition.** An *ATS*, or applicant tracking system, is the software a company uses to collect and search applications.

The software wants plain things, and the design gives them:

| It looks for | So here |
|---|---|
| Text in the right order | One column, real text, no text in images |
| Sections it knows | Summary, Skills, Experience, Education |
| Dates beside the right job | On the company line |
| Contacts | Plain text, also clickable |
| Properties | Title, author, language and keywords, set in `details.tex` |

The keywords may contain only words that also appear in the CV. Hidden text and instructions to a machine are a trick, and tricks get found.

The person wants to know what changed because of you. No template can help with that.

**Check yourself.** Which PDF do you upload to a job portal?

<details><summary>Answer</summary>

The white one, `my.cv.pdf`: somebody may print it. The black one, `my.cv-dark.pdf`, is for sending to a person.

</details>


## 8. What stays private

Your CV holds a phone number and a work history. This repository holds none of it.

Git ignores `data/base/`, `data/applications/`, `local.mk`, `photo.jpg` and every PDF. Only `data/sample/` is shared. Before you push, check it:

```sh
git ls-files data     # only data/sample/ may appear
git status --ignored  # your folders appear as ignored
```

> **Beware.** Ignoring a file does not remove it from Git history. If you ever commit your own words, deleting them later is not enough.


## Reference

| Command | Does |
|---|---|
| `make help` | Lists the commands |
| `make install` | Installs Tectonic, if it is missing |
| `make sample` | Builds the sample: CV, dark CV and letter |
| `make base` | Builds the same three from `data/base` |
| `make app APP=acme` | Builds the same three for `data/applications/acme` |
| `make apps` | Builds every application |
| `make all` | Builds everything |
| `make build/sample.cv.pdf` | Builds just one |
| `make clean` | Deletes the PDFs |

| I want to change | Open |
|---|---|
| A word | `data/base/` |
| A word for one job | `data/applications/NAME/` |
| The order of jobs | `data/base/experience.tex` |
| The order of sections | `templates/cv.tex` |
| A colour | `style/colours.tex` |
| A typeface | `style/type.tex` |
| Margins, the line at the top | `style/page.tex`; margins also in `hasmikcv.cls` |
| Name and contacts layout | `style/header.tex` |
| Bands, headings, bullets | `style/entries.tex`; bullets in `style/page.tex` |

**Fonts:** Archivo, Newsreader and IBM Plex Mono, under the SIL Open Font License, in `fonts/`.

**License:** the template is under the MIT License, in `LICENSE`. The fonts keep their own licence.
