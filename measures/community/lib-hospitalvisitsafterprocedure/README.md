# HospitalVisitsAfterProcedure

> Draft written by AI agents from the public specifications named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

Shared CQL for the CMS measures of unplanned hospital visits within 7 days of an outpatient procedure: colonoscopy, general
surgery, orthopedic and urology procedures in ambulatory surgical centers, and surgery in hospital outpatient departments. It
finds the procedures on professional claims and decides whether an unplanned hospital visit followed.

It reads `ExplanationOfBenefit` in the shape of the [CARIN Blue Button](http://hl7.org/fhir/us/carin-bb/) profiles.

## What it decides

- **`Procedure Claims`** gives one professional claim for each date with a listed code in one of the given places of service.
  The surgeon and the facility each send a claim for one procedure, so several claims of one date count once.
- **`Surgical Center Procedures`** gives those with place of service 24, for a patient who `Is Eligible On` the date: aged 65 or
  over, with fee-for-service Part A and Part B for the 12 months before. A day in Medicare Advantage does not count.
- **`Dates Billed`** gives the dates on which any of the given claims has a listed code. It is for procedures at the same time.
- **`Follow-Up`** runs from the day of the procedure (day 0) through day 7, or through the day of the next procedure when that
  comes first. A visit belongs to one procedure only. One on the day of the next procedure belongs to the first of the two, so the
  follow-up of the next one then begins the day after. Give it the dates of the procedures that share visits: the measures here
  leave out excluded ones.
- **`Had Unplanned Visit`** is true when the follow-up has an emergency visit, an observation stay or an unplanned admission.
  One outpatient claim is one visit, dated by its first emergency or observation line.
- **`Claims For Hospital Visits`** gives the claims of every visit, planned or not, with all parts of a stay that was billed in parts.
- **`Is Planned`** applies the planned admission rules. An admission on day 0 or day 1 is always unplanned. From day 2 the CMS
  Planned Readmission Algorithm decides. `edition` is `surgery`, or `colonoscopy` for longer lists: 13 more procedure
  categories and 5 more acute diagnoses.

## The code lists

The two colonoscopy lists were taken by script from tables PA.3 and PA.4 of the colonoscopy data dictionary, and compared with it
afterwards. CMS names procedure categories, and a separate map turns those into 2,239 ICD-10-PCS codes. PlannedReadmission lists 35
of them already. The other 2,204 are written as the shortest beginnings of codes that select no code outside the two lists.

## Known Limitations

- Two procedures on one date in two different facilities count as one. A claim with listed codes on two dates counts once, on the
  first date.
- Giving a visit on the day of the next procedure to the first of the two is a reading. The CMS reports put that day in the first
  follow-up, and the questions and answers give a visit only to the nearest procedure before it. Claims do not show whether a
  visit that day came before or after the second procedure.
- Emergency visits and observation stays count from any outpatient hospital claim, because the CMS reports include rural emergency
  hospitals and give no rule to recognize them.
- Care in Veterans Affairs hospitals has no Medicare claims.
- The planned admission lists in PlannedReadmission are those for 2026. The measures use the 2025 lists, which differ only in
  retired codes and in 23 codes that are new since October 2024.
- Revenue codes, place of service codes and CPT codes are used as code values only. CPT codes belong to the American Medical
  Association.

## Provenance

Original CQL. The rules come from CMS files retrieved 2026-12-31.

- [2023 updates and specifications report for surgical centers](https://qualitynet.cms.gov/files/69a5e046cf8dd6ca0fb20a23?filename=ASC-12_CY25_PaymentDtrmn.pdf), in a zip file
- [2023 updates and specifications report for hospital outpatient departments](https://qualitynet.cms.gov/files/69b4473c60cb3bcc37b4aa2b?filename=2025_op-36_PaymentDtrmn.zip), in a zip file
- [Questions and answers on the surgical center measures](https://qualitynet.cms.gov/files/6515cb1170a30f001c387f10?filename=CY23_ASC_12_17_18_19_FAQs.pdf), 2023
- [Colonoscopy data dictionary for payment year 2027](https://qualitynet.cms.gov/files/69a5d718cf8dd6ca0fb1f4e5?filename=ASCColonoscopy-PY2027-202509.xlsx), September 2025
- [2026 CCS to ICD-10 mappings](https://qualitynet.cms.gov/files/6a0dd165b58870567d26e47e?filename=2026_CCStoICD10_Mappings.xlsx), version 6.0
