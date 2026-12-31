# Authoring a measure from a public specification

For anyone, person or agent, writing CQL here for a measure that has a public specification and no
published CQL. Read [CONTRIBUTING](../CONTRIBUTING.md) and [TERMINOLOGY](../TERMINOLOGY.md) first.

You write two files. A tool generates the rest, so the FHIR Measure, manifest, README and test cases
cannot disagree.

| You write | Generated in `measures/community/<slug>/` |
|---|---|
| `measures/community/<slug>/cql/<Library>.cql` | `fhir/Measure-<Library>.json` |
| `tools/authored/<slug>.yaml` | `openquality.yaml`, `README.md`, `tests/*.json` |

```bash
node --import tsx tools/build-measure.ts <slug>     # generate
node --import tsx tools/check-codes.ts <slug>       # look up every code on a terminology server
node --import tsx tools/check-order.ts measures/community/<slug>   # the result must not depend on resource order
pnpm oq validate measures/community/<slug>          # must reach Level 1
pnpm oq test measures/community/<slug>
```

## Rules

1. **Start from the primary specification.** Read the steward's own document for the current year, not a
   summary. Record its title, URL, version and date under `specification`. If you cannot open it, say so
   and stop; do not write logic from memory.
2. **Federal stewards only.** Write logic for measures whose steward is a federal agency. Do not write
   logic for a measure owned by NCQA or another private steward without its written permission. If the
   specification carries a third party's copyright on the logic itself, stop and report it.
3. **Do not copy specification text.** State the rule in your own words.
4. **Never invent a code or an OID.** Use codes the specification lists. Every code must come back `ok`
   from `check-codes`, and the server's description must match what you mean by it. The server lacks some
   code systems (NUBC revenue codes, CARIN Blue Button) and prints `UNCHECKED`: check those against the
   publisher's own list and say so in `limitations`.
5. **Value sets** are referenced by VSAC URL. Use one only if the specification names it or a package in
   `measures/cms-fhir-2026` already uses it for the same concept, and say so in `valueSetNotes`. If a
   short code list in the specification is enough, declare the codes instead.
6. **CPT**: code and system only, system `http://www.ama-assn.org/go/cpt`. Never a `display`, and never
   the descriptor in a name, comment or README. Name the CQL code `"CPT 99213"`.
7. **Record every reading.** Where the specification is ambiguous or FHIR has no direct equivalent, write
   the choice and the reason in `decisions`. Where the package does less than the measure, say so in
   `limitations` and `coverage`. A risk-adjusted measure can only be written here as its unadjusted
   patient-level part: put "unadjusted" in the coverage statement and never call the result the measure's rate.

## CQL style

- `library <Name> version '0.1.0'`, `using QICore version '6.0.0'`, and
  `include FHIRHelpers version '4.4.000' called FHIRHelpers`. Include other shared libraries only when used,
  at the version packaged in `measures/cms-fhir-2026/lib-*`. Use `FHIR version '4.0.1'` when the data has no
  QI-Core profile (for example `ExplanationOfBenefit`, or `QuestionnaireResponse` items).
- Write CQL 1.5. HL7 published [CQL 2.0.0](https://cql.hl7.org/) for trial use on 2026-07-29 and says it has no
  breaking changes, so 1.5 logic stays valid. Leave out what 2.0 adds (such as `~in`, `Slice` and directives)
  until the engines you target run it.
- Name definitions as the specification does: `Initial Population`, `Denominator`, `Denominator Exclusions`,
  `Denominator Exceptions`, `Numerator`. Break complex criteria into named definitions a clinician can read.
- `parameter "Measurement Period" Interval<DateTime>` with no default, `context Patient`.
- Say the precision in every date comparison: `during day of`, `on or before day of`.
- Test `status` on every resource, and test for null before comparing a value.
- Compare quantities with UCUM units.
- `expand Interval[0, n]` returns intervals in this engine, not integers. `Choice` is reserved and cannot be
  an alias.
- Sort by one whole-number key when two items can fall on the same date. The engine used here does not treat
  two equal dates as a tie, so a second sort key after a date is never reached.
- Use only standard CQL. No engine-specific functions, no external functions, no string surgery on codes
  where a code or value set will do.

## Test cases

Synthetic only. Each case has one patient and the counts you expect, worked out from the specification
**before** you run it. Never change an expected count to match the engine unless you can point to the
sentence in the specification that shows the expectation was wrong.

Cover at least: a patient who meets the numerator; one who is in the denominator and does not; one outside
the initial population for each criterion; each exclusion and exception; and both sides of every date, age
and value boundary. Give every coded resource a code from the measure's own code list or value set.

An engine finds QI-Core resources by `meta.profile`. The build tool adds it where a type has one plain
profile. For `Observation` and `Condition`, and for anything not done, write `meta.profile` yourself.

## Source file

```yaml
title: Example Measure
cmitId: "00000"                  # CMIT measure ID
identifiers: [MIPS 000]          # optional program numbers
programs: [MIPS]
steward: Centers for Medicare & Medicaid Services
type: process                    # process | outcome | intermediate-outcome | structural | patient-reported-outcome
improvementNotation: increase    # increase | decrease
domain: [preventive-care]
setting: [ambulatory]
scoring: proportion              # proportion | ratio | continuous-variable | cohort
basis: boolean                   # boolean, or the resource type counted, such as Encounter
period: { start: "2026-01-01", end: "2026-12-31" }
description: One or two sentences, in your own words.
rationale: Why it is measured, in your own words, citing references.
specification:
  - { title: "...", url: "https://...", version: "...", retrieved: "2026-12-31" }
references:
  - { citation: "...", url: "https://..." }
coverage: What this package computes, and what it leaves out.
decisions: ["Each reading of the specification, with its reason."]
limitations: ["What a user must know before relying on it."]
dataNeeded: ["Encounter: type, period, status"]
valueSetNotes: { "Value Set Name": "why this value set" }
groups:
  - populations:                 # one entry per rate, in this order
      initial-population: { expression: Initial Population, description: "..." }
      denominator: { expression: Denominator, description: "..." }
      denominator-exclusion: { expression: Denominator Exclusions, description: "..." }
      numerator: { expression: Numerator, description: "..." }
cases:
  - name: numerator-met          # letters, digits, hyphens
    description: Who the patient is and why the expected counts follow.
    patient: { gender: female, birthDate: "1960-05-01" }
    resources:                   # FHIR R4 resources; id and patient reference are added for you
      - resourceType: Encounter
        status: finished
        class: { system: "http://terminology.hl7.org/CodeSystem/v3-ActCode", code: AMB }
        type: [{ coding: [{ system: "http://www.ama-assn.org/go/cpt", code: "99213" }] }]
        period: { start: "2026-03-01T09:00:00Z", end: "2026-03-01T09:30:00Z" }
    expect:                      # one entry per group; a population left out is expected to be 0
      - { initial-population: 1, denominator: 1, numerator: 1 }
```

A continuous-variable measure uses `measure-population`, `measure-population-exclusion` and
`measure-observation`, whose `expression` is a CQL function and which takes `aggregate: Median`. The runner
does not compare observation values, so test them with a boolean or count definition as well.

## Measures from Medicare claims

Two shared libraries hold what claims-based outcome measures have in common. Read their READMEs before you use them,
and do not write the same logic again.

- [MedicareClaims](../measures/community/lib-medicareclaims/README.md): acute care stays, transfers, codes and discharge
  status on a claim, date of death, and Medicare enrollment.
- [PlannedReadmission](../measures/community/lib-plannedreadmission/README.md): the first admission within 30 days, the
  CMS Planned Readmission Algorithm, and the rule for stays within 30 days of an index stay.

[Readmission after heart failure](../measures/community/readmission-30-day-heart-failure/) uses both and is the example
to follow. Include them as `MedicareClaims version '0.1.0'` and `PlannedReadmission version '0.1.0'`.

A claim is long in FHIR, so a test case may use a short form in `resources`. [tools/claims.ts](../tools/claims.ts) lists
every key.

```yaml
    resources:
      - { medicare: { A: "2015-01-01", B: "2015-01-01" } }
      - { hospitalStay: { facility: "010001", admit: "2024-03-01", discharge: "2024-03-05", principal: I50.9 } }
      - { outpatientClaim: { facility: "010001", date: "2024-03-15", principal: R07.9, lines: [{ cpt: "99284", revenue: "0450" }] } }
      - { professionalClaim: { date: "2024-03-20", principal: I50.9, lines: [{ cpt: "99213", place: "11" }] } }
```

The libraries return ICD-10 codes as text without the decimal point. Write a code list for them as a list of strings,
with `// codes: icd-10-cm` or `// codes: icd-10-pcs` on the line above its `define`, so that `check-codes` looks up
every one. A list that CMS publishes in a file should be copied by a script and compared with the file afterwards.

These measures are risk-adjusted by CMS. What is written here is the unadjusted patient-level part, and the coverage
statement must say so.

## A SQL on FHIR version

Optional, and written after the CQL matches every case. It is a second implementation for people who run
measures in a database. Three parts, all inside the package:

- `views/<name>.json`: [ViewDefinitions](https://hl7.org/fhir/uv/sql-on-fhir/), each with a `url` of
  `http://openquality.us/ViewDefinition/<slug>-<name>`, so that no two packages share one. Project what the query needs and leave the measure logic
  to the SQL. Give one row per coding, with `forEach`, where a resource can carry several codes.
- `sql/<slug>.sql`: one query. It declares its views and value sets with the annotations of the SQL on FHIR
  `SQLQuery` profile: `-- @relatedDependency: <canonical url> as <table name>`. A value set is a table with
  the columns `system`, `version`, `code`, `display` and `inactive`. Two parameters are supplied,
  `:measurement_period_start` and `:measurement_period_end`.
- The result: one row per patient, with `patient_id` and one integer column per population, named as in the
  Measure with `_` for `-` (`initial_population`, `denominator_exclusion`). A measure with several groups
  adds `group_index`, from 0. A patient with no row counts 0 everywhere.

Rules:

- `pnpm oq test-sql measures/community/<slug>` runs the query over the package's cases in DuckDB and in
  PostgreSQL. Both must match every case. Use only SQL both accept.
- All cases sit in one database, so join on `patient_id` in every step.
- Match on `system` and `code` together.
- Dates arrive as text, because FHIR allows partial dates. CQL `date from` keeps the date as recorded:
  `CAST(SUBSTRING(x FROM 1 FOR 10) AS DATE)`. A comparison of whole DateTimes converts to one time zone:
  `CAST(x AS TIMESTAMPTZ)`. Use the one the CQL uses.
- CQL engines take an excluded patient out of the numerator. Do the same in the query.
- Name each common table expression after the CQL definition it stands for, so the two can be read side by
  side.
- Never copy an expected result into the query, and never change a test case to make the SQL match. If the
  SQL and the CQL disagree, go back to the specification: either one can be wrong.
- `node --import tsx tools/compare-engines.ts measures/community/<slug> --count 600` changes the synthetic
  patients at random and reports any that the CQL and the SQL count differently. Work out who is right from
  the specification, fix that one, and add the patient as a test case.
- Run `node --import tsx tools/build-measure.ts <slug>` again, which adds the files to the manifest and README.
