# Diabetes: Glycemic Status Assessment Greater Than 9% (SQL on FHIR)

A SQL-on-FHIR ViewDefinition implementation of the same measure that
[`cms-fhir-2026/diabetes-glycemic-status-assessment-greater-than-9`](../../cms-fhir-2026/diabetes-glycemic-status-assessment-greater-than-9/)
carries in CQL. It exists so the corpus holds one measure implemented two
independent ways, which is the clearest demonstration that `dataModel` and the
conformance ladder do real work.

## Intent

Project HbA1c observations into a tabular form so the measure's numerator can be
computed in SQL against a warehouse, rather than through a CQL engine.
Percentage of patients 18 to 75 years of age with diabetes whose most recent
glycemic status assessment was greater than 9%, or who had none.

## Known Limitations

This package is a partial implementation and says so rather than pretending
otherwise. It ships the observation projection only: `views/patient-hba1c.json`
selects qualifying HbA1c observations and their patient references. The
denominator, the exclusions, and the numerator logic are not implemented here.
The CQL also accepts a glucose management indicator result (LOINC `97506-0`),
which this view does not select.

It also enumerates HbA1c LOINC codes directly in the `where` clause, while the
CQL implementation resolves the same concept through the HbA1c Laboratory Test
value set. The list holds the 5 codes in version 20170504 of that value set, and
nothing updates it when the value set changes. Version 0.1.0 of this package
listed only 3 of them (`17855-8` and `96595-4` were missing), so it dropped
results sent under the other two. The difference between the two approaches is
recorded in [`cms122-2026-002`](../../../knowledge/cms122/2026-002-value-set-versus-enumerated-loinc.md).

Not clinically validated. Not suitable for reporting.

## Provenance

Original work, authored for Open Quality as a worked example of the package
format. Not redistributed from any upstream source, which is why this package
carries no `provenance` block: that field is required for redistributed
content, and requiring it here would make an original author invent an
upstream that does not exist.

The measure it implements is stewarded by the National Committee for Quality
Assurance. Open Quality is not a measure steward and is not affiliated with or
endorsed by NCQA or CMS.
