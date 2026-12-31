# Median Time from ED Arrival to ED Departure for Discharged ED Patients

> Draft written by AI agents from the public specification named below, and reviewed by AI agents.
> No clinician and no measure steward has reviewed it. Do not use it for reporting or for care.

## Intent

The median number of minutes patients spend in the emergency department, from arrival until they leave, for visits that end in discharge or transfer. A shorter time is better. This package has the four rates of the specification: all such visits (OP-18a), the reporting measure (OP-18b), patients with a mental disorder (OP-18c), and transfers to a general acute or federal hospital (OP-18d).

CMS programs that list this measure: Hospital Outpatient Quality Reporting, Rural Emergency Hospital Quality Reporting. CMS Measures Inventory Tool (CMIT) measure ID 00427. Steward: Centers for Medicare & Medicaid Services.
The steward did not write, review or endorse this package.

### Why it is measured

Long stays go with crowded emergency departments, longer waits and worse outcomes for patients. Studies the specification cites link work on crowding with shorter stays and fewer patients who leave before they are seen.

### What this package computes

For one patient, the package finds emergency department visits in the period, removes those the specification leaves out, and gives the minutes from arrival to departure for each remaining visit. It covers all four OP-18 rates. It does not compute a hospital's median or draw samples.

## How the specification was read

- OP-18b, the reporting measure, takes visits whose principal diagnosis is not in OP Table 7.01 and that did not end in a transfer to a general acute or federal hospital. OP-18c takes visits whose principal diagnosis is in that table. A transfer with a mental disorder is in both OP-18c and OP-18d, as in the specification's algorithm.
- OP Table 7.01 is written out as codes, because the specification names no value set for it. The mental health value sets CMS uses in other measures were not substituted. The table also holds codes outside the mental disorders chapter, such as poisoning, self-harm and personal history codes, and leaves out nicotine dependence. It was copied as printed, with the decimal point added.
- The principal diagnosis is read from an active Claim whose use is claim, on a diagnosis typed principal and listed by an item that names the encounter. The CMS emergency care measure CMS1244 in this repository reads it the same way. The specification allows the claim form as a source for this element.
- A visit with no principal diagnosis on a claim is treated as not in OP Table 7.01, so it counts in OP-18b. The algorithm has only two branches, in the table or not, and the manual rejects a record for a missing diagnosis only if the procedure code is missing too.
- A visit is found by a visit code from OP Table 1.0 on the Encounter type, because the specification defines the population by that code alone. The class of the encounter does not have to be emergency.
- Encounters with an inpatient class are left out. The specification collects hospital outpatient encounters, and one of the six codes is also used for inpatients.
- Only finished encounters count. The specification is applied to closed records.
- The period is tested against the arrival date, because the specification dates a visit by the day the patient arrived.
- Arrival is the earlier of the start of the encounter and the start of the first emergency department location. The specification asks for the earliest documented time.
- Departure is the latest end of an emergency department location. If the location that started last has no end time, or no location has one, departure is the end of the encounter. The specification asks for the time the patient physically left, and the latest one if there are several, so the end of an earlier room is only a move within the department. If the encounter has no end either, the time is undetermined and the visit is excluded.
- For a patient placed in observation, departure is the time of the first observation order during the encounter, unless the recorded departure is earlier. The specification gives this rule. The order is read as a ServiceRequest with status active or completed and intent order.
- Seconds are dropped from both times before subtracting, as the specification instructs. A result of zero counts and a negative result does not.
- The discharge setting is read from National Uniform Billing Committee discharge status codes on the Encounter. The specification has its own list of settings, gives no mapping, and excludes the UB-04 claim form, where these codes are used, as a source for this element. The codes are used here only as a vocabulary, because they tell general, critical access and federal hospitals apart, which two of the rates need. The mapping is this package's reading.
- Transfers are status 02 (general hospital, setting 4a) and 43 (federal facility, setting 4d), with 82 and 88, which add a planned readmission. Status 66 and 05 are settings 4b and 4c, which the algorithm keeps out of the transfer rate.
- Status 21, court or law enforcement, counts as home, because the specification lists jails and other detention under home.
- Status 09, admitted to this hospital, and 30, still a patient, are treated as an undetermined setting and excluded. Neither describes a discharge from the emergency department.
- Deaths, patients who left against advice, undetermined settings and unusable times are reported as measure population exclusions. The specification lists only deaths as excluded, but its algorithm also removes the others before the median.
- No age limit is applied, because the specification has none.

## Data needed

- Encounter: status, class, type with a CPT code, period, hospitalization.dischargeDisposition with a discharge status code
- Encounter.location: location, period, status, for the time the patient left the emergency department
- Location: type
- Claim: status, use, diagnosis with sequence, type and an ICD-10-CM code, and item with diagnosisSequence and encounter
- ServiceRequest: code, status, intent, authoredOn, for observation orders

## Terminology

Value sets are referenced, not included. Expanding them needs a free UMLS account.

- [Emergency Department Location](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113762.1.4.1046.284/expansion): not named by the specification; used by the CMS emergency care measures CMS1244 and CMS1264 in this repository for the same purpose
- [Observation Services](https://vsac.nlm.nih.gov/valueset/2.16.840.1.113762.1.4.1111.143/expansion): not named by the specification; used by CMS1244 and CMS1264 and other CMS hospital measures in this repository for observation care

## Run it

`pnpm oq test` on this directory translates `cql/MedianTimeEDArrivalToDeparture.cql` and runs the 105 synthetic
cases in `tests/`. See [Running measures](../../../docs/running-measures.md).

## Known Limitations

- The first rate, OP-18a, is not the one the specification names the reporting measure. Compare a publicly reported OP-18b value only with the second rate, and only after sampling and the median are applied as the manual says.
- The discharge status must be coded from the clinical record, not copied from the claim. A status copied from the claim can miss a patient who left against medical advice, which the specification excludes if any part of the chart says so, and can misstate the level of care at the receiving facility.
- If the claim is missing, does not type the principal diagnosis, or does not link it to the encounter through an item, a visit for a mental disorder is counted in OP-18b and missed in OP-18c.
- The visit codes and the mental disorder codes come from the code tables for October 2024 through September 2025. The 2026 tables were not available. Check both lists before use.
- National Uniform Billing Committee codes could not be looked up on the public terminology server used by this repository, which does not hold them. They were checked by hand against the two CMS sources named below.
- The only code in the Observation Services value set belongs to the United States edition of SNOMED CT. The code checking tool asks for the international edition and reports it as unknown. It was looked up in the United States edition on the same server and found with the expected meaning.
- A discharge setting recorded with other codes, such as SNOMED CT or the HL7 discharge disposition codes, is not recognized, and the visit is excluded. Map it first.
- Status 43 also covers a federal nursing home, so a patient sent to one is counted as a transfer. The specification puts such homes under other facilities.
- Rooms inside the emergency department must carry a location type from the Emergency Department Location value set. If later rooms carry another type, such as treatment room, the departure is taken too early.
- If a patient left the main room for a short stay in another emergency department room and came back, and the main room was never closed, the end of the short stay is taken as the departure.
- Where the end of the encounter is used as the departure, time spent elsewhere in the hospital under the same encounter is counted as emergency department time, unless an observation order marks an earlier departure.
- Abstractors choose between conflicting times by reading the chart. This package uses only the structured times. It also does not apply the special rule for patients sent to labor and delivery.
- The test runner compares which visits are counted, not the minutes. The minutes for every case were compared separately with the values stated in the case descriptions when this version was written.
- The synthetic cases were run with value set expansions held in a local cache and dated August 2025. They were not compared with a current VSAC download.

## Provenance

Original CQL and synthetic test cases. The measure definition comes from:

- [Rural Emergency Hospital Quality Reporting Specifications Manual, Measure Information Form OP-18 and its data elements](https://edge.sitecorecloud.io/michigansta4a14-msu70a4-prod718c-8cd0/media/project/msu/mcrh/docs/programs/hospital/reh_v30a_fullmanual.pdf), v3.0a, encounters 2026-01-01 through 2026-12-31, retrieved 2026-12-31. This is the CMS manual for a sister program that reports the same OP-18 measure, read from a copy a university hosts. The Hospital Outpatient Quality Reporting manual, v19.0a for 2026, sits behind a CPT license agreement on QualityNet and was not opened, so its OP-18 form has not been compared line by line.
- [Rural Emergency Hospital Quality Reporting Specifications Manual, Appendix A, OP Tables 1.0 and 7.01](https://edge.sitecorecloud.io/michigansta4a14-msu70a4-prod718c-8cd0/media/Project/MSU/MCRH/Docs/programs/hospital/REHSpecsManualv20a-1.pdf), v2.0a, code tables for encounters 2024-10-01 through 2025-09-30, retrieved 2026-12-31. Source of the six visit codes and the 1,979 mental disorder diagnosis codes. The 2026 copy says its code tables would be published later and does not contain them.
- [Medicare Claims Processing Manual transmittal 1718, patient discharge status codes](https://www.cms.gov/Regulations-and-Guidance/Guidance/Transmittals/Downloads/R1718CP.pdf), Transmittal 1718, April 24, 2009, retrieved 2026-12-31. Meaning of discharge status codes 01 to 70, except 69.
- [CMS Blue Button data dictionary, patient discharge status code](https://bluebutton.cms.gov/resources/variables/ptnt_dschrg_stus_cd), as published on the retrieval date, retrieved 2026-12-31. Meaning of discharge status codes 69 and 81 to 95.

Evidence cited by the specification:

- Gardner RM, Friedman NA, Carlson M, Bradham TS, Barrett TW. Impact of revised triage to improve throughput in an ED with limited traditional fast track population. American Journal of Emergency Medicine. 2017;36(1):124-127.
- Chang AM, Lin A, Fu R, McConnell KJ, Sun B. Associations of Emergency Department Length of Stay With Publicly Reported Quality-of-care Measures. Academic Emergency Medicine. 2017;24(2):246-250.
- Zocchi MS, McClelland MS, Pines JM. Increasing Throughput: Results From A 42-Hospital Collaborative To Improve Emergency Department Flow. The Joint Commission Journal on Quality and Patient Safety. 2015;41(12):532-542.
