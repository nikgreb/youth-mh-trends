# MTF audit, December 2026

Scripts (run from the repository root, in order): `audit_mtf.R`, `compare.R`, `plot_audit.R`.
`rcode/check_rmd.R` checks every flag chunk of an R Markdown file against the data.

Correction (15 Dec 2026, when the audit was rewritten in R): the first version of these checks read the files
with a reader that treats the text "None" as missing. The cleaned files do keep "None" as an answer.
Results that changed:
- Work hours (HRS/W_WRK_SCHYR): the denominator problem reported for 2010-2024 was not real; "None" is listed in the code.
  The 2025 finding stands: every 2025 answer is blank.
- Doctor or psychologist visits (#X/12M_DOC-PSY): only 1976-81 are affected ("3 Times" and "4 or More Times" are not listed,
  about 4-5% of each year). The coding change at 1982 is real.
- Difficulty thinking: no problem.
- The earlier note that the cleaned files turned "None" into blanks was wrong.
No MTF graph rate changed: the MTF measures either have no "None" answer or count it as "no" either way.
