# From draft to production

For an architect or QA analyst who wants to run a package from this repository
on real patients. It lists what this repository checks, what it does not, and what
your organization still has to do.

## What a package has passed when you get it

Not every package has passed every row. The package README says which ones.

| Gate | Command | What a pass means | What it does not mean |
|---|---|---|---|
| Structure and content policy | `pnpm oq validate <package>` | Level 1: the manifest, license, provenance and value set references are in order | The logic is right |
| Known codes | `node --import tsx tools/check-codes.ts <package>` | A terminology server knows each code written in the logic, except those listed as unchecked | The code is the right one for the concept |
| Test cases | `pnpm oq test <package>` | The CQL translates, and every population count matches the expected one | The expected counts are right, or the cases cover your data |
| SQL version | `pnpm oq test-sql <package>` | The SQL gives the expected counts in DuckDB and in PostgreSQL | It runs unchanged in your warehouse |
| CQL against SQL | `node --import tsx tools/compare-engines.ts <package>` | The two versions agree on randomly altered patients | Both could share the same misreading of the measure |
| Record order | `node --import tsx tools/check-order.ts <package>` | Reversing the order of the records changed no count, on randomly altered patients | No order can change a result |
| Clinical review by an AI agent | README | An AI agent compared the logic with the published specification, and its findings were handled | A clinician has approved it |

No package written in this repository has been approved by a human clinician
unless its README names the review. Level 2 of the conformance scale is not
implemented, so no package has it.

## What you still have to do

### 1. Clinical sign-off

Give a clinician who knows the topic the package README, the CQL and the CMS
specification it links to. The README lists the choices made where the specification
could be read two ways. Start there. Record who reviewed, when, and what version.

### 2. Freeze what you run

A rate depends on four things. Record all four with every result.

- The package version and the Git commit.
- The CQL engine and its version, or the SQL engine and its version.
- The release of each value set. The same value set URL can return different codes
  in a different release, and rates move when it does. For a reported result, expand
  value sets from VSAC for the measurement year.
- The measurement period, and the date the data was extracted.

### 3. Map the data

Most wrong rates come from the data, not from the logic. Check these first.

- Each resource type the logic retrieves is in your export, with the codes the value
  sets expect. A mammogram sent as a report, for example, is not seen by CMS125.
- `Patient` carries the `us-core-sex` extension, if the logic reads it.
- `meta.profile` is filled in, or your engine is told how to treat missing profiles.
- Dates have a time zone, and the engine uses the one you expect.
- Records of something *not done* are not mistaken for records of it being done.

The [knowledge](../knowledge/README.md) directory records the problems found so far.

### 4. Run next to the current method

Run the package beside the way you produce the number today, on the same patients
and period. Then compare patient by patient, not only the rate: two errors can cancel
out. For every patient on whom the two disagree, read the record and decide which is
right. Also read a random sample of those on whom they agree, including patients
left out of the denominator.

Set the acceptance rule before you look. For example: every disagreement has an
explanation, and none of the explanations is a defect in the logic.

### 5. Release

- Run the test commands above on the exact commit you will deploy, on your own
  engine if it is not the one used here.
- Keep the previous version ready to run.
- Name the person who can stop a report from going out.

### 6. Watch it

Each month, compare the initial population, the exclusions and the rate with the
month before. A denominator that moves sharply is nearly always a change in the data
feed. An initial population of zero is a fault until proven otherwise.

Each year, CMS updates most specifications. Treat the new version as a new measure:
new package version, new test run, new clinical sign-off.

## Moving between engines

The CQL is written for version 1.5 of the language, and tested here with one engine
(`cql-execution`, through `fqm-execution`). It has not been tested in other engines.
To check another one, load the package with `pnpm oq fhir-bundle <package>`, run the
test cases in `tests/`, and compare the counts with the `MeasureReport` in each case.

The SQL follows the SQL on FHIR approach: view definitions flatten the resources, and
a query runs over the views. DuckDB and PostgreSQL are tested. For another engine,
expect to change date arithmetic first.

## Patient data

Test cases in this repository are synthetic. Do not add real patient data to a
package, an issue or a pull request, even with names removed. The JSON output of
`oq score` lists patient ids. Keep it where you keep patient data.
