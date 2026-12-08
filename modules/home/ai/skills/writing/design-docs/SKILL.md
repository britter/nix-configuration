---
name: design-docs
description: Rules for writing and revising software design documents that a team reviews before work starts. Keep the document short, at the level of what and why, built on existing standards, and free of debates it does not need. Use when drafting a design document, revising one after review feedback, shortening one, or comparing it with a counterproposal.
---

# Design documents

A design document asks reviewers to agree with a proposal. Every
paragraph must help them agree or disagree. Text that does not do
this costs reviewer attention and hides the decisions that matter.

## What goes in the document

### Set a length budget

The budget depends on the scope of the design. A small change to
one component needs fewer words than a new system with several
parts. Before you write, estimate the budget from the decisions that
reviewers must make and the sections that explain them. Propose the
budget and its division among the sections to the user, and get
their agreement.

Count the words after each revision. Count with a tool, for example
`wc -w`. When a revision goes over the budget, stop and go back to
the user. Tell them how far over the budget the document is and
which sections grew. Propose what to cut, or propose a larger budget
when the scope grew. Do not cut decisions or increase the budget
without their agreement.

### Write what and why, not how

Test each paragraph with one question: does a reviewer need this to
agree or disagree with the design? If not, move it to a ticket, the
code, or a separate implementation note.

Typical implementation details that do not belong:

- file layouts, file names and file formats of your own
- locks, process flags, timeouts, retry rules and status codes
- the order of tickets and the size of each ticket
- exact queries, dashboards and test procedures
- names of internal functions and modules

Keep a detail only when the design depends on it. For example, keep
"the client sends data in a background process", because it explains
how the design meets a latency requirement. Remove the flags that
start that process.

### Use standards before you invent

Before you define a format, a field name, a protocol or a
configuration mechanism, find out if the domain has a standard for
it. Examples are wire formats, semantic conventions for field names,
and context propagation through environment variables. Use the
standard. Invent only what is specific to your system, and put your
own names in a namespace of their own.

Each invention needs a reason that reviewers must accept. Each
standard brings its reason with it.

### Leave out alternatives after the decision

When the team already agrees on the approach, do not add an
alternatives section. A list of options that nobody wants only
makes the document longer. Add alternatives only when the choice is
still open and the reviewers must make it.

### Do not start debates that the design does not need

Do not ask stakeholders to decide questions that nobody asked. If a
precedent exists, state it as a fact in one or two sentences. For
example, an existing tool that already collects similar data is a
precedent for data collection. Do not argue the case at length, and
do not ask for a review that nobody requires.

### Make requirements easy to check

Make a requirement only as exact as the risk needs. "Adds no
noticeable overhead" is easy to try and check off. "Adds less than
50 ms at the 95th percentile" needs a measurement program before
anyone can check it. Use a number only when a number is necessary.

## How to keep the design simple

### Use one mechanism, not several

Give each concern one mechanism. For example, use one environment
variable for an on/off setting, not a variable, a command and a
settings file. Do not design for problems that may never occur, such
as a remote kill switch, until a requirement asks for it.

### Use a general rule, not special cases

Prefer a rule without exceptions to a list that someone must
maintain. For example, record every command, not a list of selected
commands. Record every resolved option with one attribute pattern,
not one field for each important option.

Record the effective state, not the raw input. A setting can come
from a flag, a default or a remote lookup. The effective value is
what the readers of the data need.

### State the cost of a simplification

When a simpler design loses something, state the loss in one
sentence. For example: "When `kill -9` stops a process, the
process does not write its data." Do not add a mechanism to prevent the loss
unless a requirement needs it.

## How to revise

### Do not let review rounds make the document longer

Reviewers ask questions. If you answer each question with a new
paragraph, the document grows with each round. Instead:

1. Answer the question in the comment thread.
2. Or change the design so that the question no longer applies.
3. If you must add text, remove the same amount of text in the
   same revision.

### Keep decisions when you shorten

When you shorten a document, you can remove the reason for a
decision without noticing it. Then the problem that the decision
solved comes back. Before you shorten:

1. List the edge cases that earlier versions solved.
2. After you shorten, check each edge case.
3. Keep each one, or remove it on purpose and state why.

### Compare a counterproposal item by item

When a reviewer writes a counterproposal, compare it with your
document one item at a time. For each item, decide to adopt it,
reject it, or discuss it. Adopt the decisions of the counterproposal,
not its length or its level of detail.

### Check claims against the source

Check each fact before you write it as a fact. Check field names and
their stability against the specification. Check the behavior of
existing code by reading the code. Write an assumption or an
estimate as an assumption or an estimate, not as a fact.
