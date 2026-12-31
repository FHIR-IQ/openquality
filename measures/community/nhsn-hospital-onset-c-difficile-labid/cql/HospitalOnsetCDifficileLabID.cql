library HospitalOnsetCDifficileLabID version '0.1.0'

// Finds the observed events only. The reported measure is a standardized infection ratio:
// observed events divided by the number CDC's model predicts for the hospital. The predicted
// number is not computed here, so this library does not give the measure's rate.
// Load the records of one hospital at a time.
using QICore version '6.0.0'

include FHIRHelpers version '4.4.000' called FHIRHelpers

codesystem "LOINC": 'http://loinc.org'
codesystem "SNOMEDCT": 'http://snomed.info/sct'
codesystem "ObservationInterpretation": 'http://terminology.hl7.org/CodeSystem/v3-ObservationInterpretation'
codesystem "HSLOC": 'https://www.cdc.gov/nhsn/cdaportal/terminology/codesystem/hsloc.html'

// ---- Laboratory results ----

code "C. difficile toxin A and B in stool": '34713-8' from "LOINC"
code "C. difficile toxin A and B in stool by immunoassay": '34468-9' from "LOINC"
code "C. difficile toxin A and B in stool by cytotoxin assay": '6362-8' from "LOINC"
code "C. difficile toxin A in stool by immunoassay": '13957-6' from "LOINC"
code "C. difficile toxin B in stool": '10895-1' from "LOINC"
code "C. difficile toxin B in stool by cytotoxin assay": '46131-9' from "LOINC"
code "C. difficile toxin genes in stool by nucleic acid amplification": '54067-4' from "LOINC"
code "C. difficile toxin B gene in stool by nucleic acid amplification": '74822-8' from "LOINC"
code "C. difficile toxin A and B genes in stool by nucleic acid amplification": '80685-1' from "LOINC"
code "C. difficile toxin A and B genes in stool by amplification without probe": '82197-5' from "LOINC"
concept "C. difficile Toxin Tests": {
  "C. difficile toxin A and B in stool",
  "C. difficile toxin A and B in stool by immunoassay",
  "C. difficile toxin A and B in stool by cytotoxin assay",
  "C. difficile toxin A in stool by immunoassay",
  "C. difficile toxin B in stool",
  "C. difficile toxin B in stool by cytotoxin assay",
  "C. difficile toxin genes in stool by nucleic acid amplification",
  "C. difficile toxin B gene in stool by nucleic acid amplification",
  "C. difficile toxin A and B genes in stool by nucleic acid amplification",
  "C. difficile toxin A and B genes in stool by amplification without probe"
}

code "Positive": '10828004' from "SNOMEDCT"
code "Detected": '260373001' from "SNOMEDCT"
code "Positive answer": 'LA6576-8' from "LOINC"
code "Detected answer": 'LA11882-0' from "LOINC"
code "Positive interpretation": 'POS' from "ObservationInterpretation"
code "Detected interpretation": 'DET' from "ObservationInterpretation"
concept "Positive Findings": { "Positive", "Detected", "Positive answer", "Detected answer", "Positive interpretation", "Detected interpretation" }

code "Negative": '260385009' from "SNOMEDCT"
code "Not detected": '260415000' from "SNOMEDCT"
code "Negative answer": 'LA6577-6' from "LOINC"
code "Not detected answer": 'LA11883-8' from "LOINC"
code "Negative interpretation": 'NEG' from "ObservationInterpretation"
code "Not detected interpretation": 'ND' from "ObservationInterpretation"
concept "Negative Findings": { "Negative", "Not detected", "Negative answer", "Not detected answer", "Negative interpretation", "Not detected interpretation" }

// ---- NHSN location types (CDC Healthcare Service Location codes) ----

// Units with beds, where an event can be reported.
code "Burn Critical Care": '1026-4' from "HSLOC"
code "Medical Cardiac Critical Care": '1028-0' from "HSLOC"
code "Medical Critical Care": '1027-2' from "HSLOC"
code "Medical-Surgical Critical Care": '1029-8' from "HSLOC"
code "Neurologic Critical Care": '1035-5' from "HSLOC"
code "Neurosurgical Critical Care": '1031-4' from "HSLOC"
code "Oncology Medical Critical Care": '1223-7' from "HSLOC"
code "Oncology Surgical Critical Care": '1224-5' from "HSLOC"
code "Oncology Medical-Surgical Critical Care": '1225-2' from "HSLOC"
code "Prenatal Critical Care": '1034-8' from "HSLOC"
code "Respiratory Critical Care": '1033-0' from "HSLOC"
code "Surgical Cardiothoracic Critical Care": '1032-2' from "HSLOC"
code "Surgical Critical Care": '1030-6' from "HSLOC"
code "Trauma Critical Care": '1025-6' from "HSLOC"
code "Oncology Pediatric Critical Care": '1233-6' from "HSLOC"
code "Pediatric Burn Critical Care": '1042-1' from "HSLOC"
code "Pediatric Surgical Cardiothoracic Critical Care": '1043-9' from "HSLOC"
code "Pediatric Medical Critical Care": '1044-7' from "HSLOC"
code "Pediatric Medical-Surgical Critical Care": '1045-4' from "HSLOC"
code "Pediatric Neurosurgical Critical Care": '1046-2' from "HSLOC"
code "Pediatric Respiratory Critical Care": '1047-0' from "HSLOC"
code "Pediatric Surgical Critical Care": '1048-8' from "HSLOC"
code "Pediatric Trauma Critical Care": '1049-6' from "HSLOC"
code "Onsite Overflow Critical Care": '1272-4' from "HSLOC"

concept "Critical Care Units": {
  "Burn Critical Care",
  "Medical Cardiac Critical Care",
  "Medical Critical Care",
  "Medical-Surgical Critical Care",
  "Neurologic Critical Care",
  "Neurosurgical Critical Care",
  "Oncology Medical Critical Care",
  "Oncology Surgical Critical Care",
  "Oncology Medical-Surgical Critical Care",
  "Prenatal Critical Care",
  "Respiratory Critical Care",
  "Surgical Cardiothoracic Critical Care",
  "Surgical Critical Care",
  "Trauma Critical Care",
  "Oncology Pediatric Critical Care",
  "Pediatric Burn Critical Care",
  "Pediatric Surgical Cardiothoracic Critical Care",
  "Pediatric Medical Critical Care",
  "Pediatric Medical-Surgical Critical Care",
  "Pediatric Neurosurgical Critical Care",
  "Pediatric Respiratory Critical Care",
  "Pediatric Surgical Critical Care",
  "Pediatric Trauma Critical Care",
  "Onsite Overflow Critical Care"
}

code "Well Newborn Nursery (Level I)": '1038-9' from "HSLOC"
code "Neonatal Critical Care (Level II/III)": '1039-7' from "HSLOC"
code "Neonatal Critical Care (Level III)": '1040-5' from "HSLOC"
code "Neonatal Critical Care (Level IV)": '1269-0' from "HSLOC"
code "Special Care Nursery (Level II)": '1041-3' from "HSLOC"

concept "Neonatal Units": {
  "Well Newborn Nursery (Level I)",
  "Neonatal Critical Care (Level II/III)",
  "Neonatal Critical Care (Level III)",
  "Neonatal Critical Care (Level IV)",
  "Special Care Nursery (Level II)"
}

code "Behavioral Health/Psych Ward": '1051-2' from "HSLOC"
code "Burn Ward": '1052-0' from "HSLOC"
code "Chemical Dependency Ward": '1270-8' from "HSLOC"
code "Ear, Nose, Throat Ward": '1053-8' from "HSLOC"
code "Gastrointestinal Ward": '1054-6' from "HSLOC"
code "Genitourinary Ward": '1055-3' from "HSLOC"
code "Gerontology Ward": '1056-1' from "HSLOC"
code "Gynecology Ward": '1057-9' from "HSLOC"
code "Jail Unit": '1171-8' from "HSLOC"
code "School Infirmary": '1172-6' from "HSLOC"
code "Labor and Delivery Ward": '1058-7' from "HSLOC"
code "Labor, Delivery, Recovery, Postpartum Suite": '1059-5' from "HSLOC"
code "Medical Ward": '1060-3' from "HSLOC"
code "Medical-Surgical Ward": '1061-1' from "HSLOC"
code "Neurology Ward": '1062-9' from "HSLOC"
code "Neurosurgical Ward": '1063-7' from "HSLOC"
code "Ophthalmology Ward": '1064-5' from "HSLOC"
code "Orthopedic Ward": '1065-2' from "HSLOC"
code "Orthopedic Trauma Ward": '1066-0' from "HSLOC"
code "Plastic Surgery Ward": '1067-8' from "HSLOC"
code "Postpartum Ward": '1068-6' from "HSLOC"
code "Pulmonary Ward": '1069-4' from "HSLOC"
code "Rehabilitation Ward (within Hospital)": '1070-2' from "HSLOC"
code "Stroke (Acute) Ward": '1071-0' from "HSLOC"
code "Surgical Ward": '1072-8' from "HSLOC"
code "Vascular Surgery Ward": '1073-6' from "HSLOC"
code "Oncology Leukemia Ward": '1226-0' from "HSLOC"
code "Oncology Lymphoma Ward": '1228-6' from "HSLOC"
code "Oncology Leukemia-Lymphoma Ward": '1229-4' from "HSLOC"
code "Oncology Solid Tumor Ward": '1230-2' from "HSLOC"
code "Oncology Hematopoietic Stem Cell Transplant Ward": '1231-0' from "HSLOC"
code "Oncology General Hematology-Oncology Ward": '1232-8' from "HSLOC"
code "Telemetry Ward": '1208-8' from "HSLOC"
code "Antenatal Care Ward": '1205-4' from "HSLOC"
code "Adolescent Behavioral Health Ward": '1075-1' from "HSLOC"
code "Pediatric Medical Ward": '1076-9' from "HSLOC"
code "Pediatric Behavioral Health Ward": '1077-7' from "HSLOC"
code "Pediatric Burn Ward": '1078-5' from "HSLOC"
code "Pediatric Ear, Nose, Throat Ward": '1079-3' from "HSLOC"
code "Pediatric Genitourinary Ward": '1080-1' from "HSLOC"
code "Pediatric Medical-Surgical Ward": '1081-9' from "HSLOC"
code "Pediatric Neurology Ward": '1082-7' from "HSLOC"
code "Pediatric Neurosurgical Ward": '1083-5' from "HSLOC"
code "Pediatric Orthopedic Ward": '1084-3' from "HSLOC"
code "Pediatric Rehabilitation Ward (within Hospital)": '1085-0' from "HSLOC"
code "Pediatric Surgical Ward": '1086-8' from "HSLOC"
code "Oncology Pediatric Hematopoietic Stem Cell Transplant Ward": '1234-4' from "HSLOC"
code "Oncology Pediatric General Hematology-Oncology Ward": '1235-1' from "HSLOC"
code "Onsite Overflow Ward": '1271-6' from "HSLOC"

concept "Wards": {
  "Behavioral Health/Psych Ward",
  "Burn Ward",
  "Chemical Dependency Ward",
  "Ear, Nose, Throat Ward",
  "Gastrointestinal Ward",
  "Genitourinary Ward",
  "Gerontology Ward",
  "Gynecology Ward",
  "Jail Unit",
  "School Infirmary",
  "Labor and Delivery Ward",
  "Labor, Delivery, Recovery, Postpartum Suite",
  "Medical Ward",
  "Medical-Surgical Ward",
  "Neurology Ward",
  "Neurosurgical Ward",
  "Ophthalmology Ward",
  "Orthopedic Ward",
  "Orthopedic Trauma Ward",
  "Plastic Surgery Ward",
  "Postpartum Ward",
  "Pulmonary Ward",
  "Rehabilitation Ward (within Hospital)",
  "Stroke (Acute) Ward",
  "Surgical Ward",
  "Vascular Surgery Ward",
  "Oncology Leukemia Ward",
  "Oncology Lymphoma Ward",
  "Oncology Leukemia-Lymphoma Ward",
  "Oncology Solid Tumor Ward",
  "Oncology Hematopoietic Stem Cell Transplant Ward",
  "Oncology General Hematology-Oncology Ward",
  "Telemetry Ward",
  "Antenatal Care Ward",
  "Adolescent Behavioral Health Ward",
  "Pediatric Medical Ward",
  "Pediatric Behavioral Health Ward",
  "Pediatric Burn Ward",
  "Pediatric Ear, Nose, Throat Ward",
  "Pediatric Genitourinary Ward",
  "Pediatric Medical-Surgical Ward",
  "Pediatric Neurology Ward",
  "Pediatric Neurosurgical Ward",
  "Pediatric Orthopedic Ward",
  "Pediatric Rehabilitation Ward (within Hospital)",
  "Pediatric Surgical Ward",
  "Oncology Pediatric Hematopoietic Stem Cell Transplant Ward",
  "Oncology Pediatric General Hematology-Oncology Ward",
  "Onsite Overflow Ward"
}

code "Dialysis Specialty Care Area": '1198-1' from "HSLOC"
code "Pediatric Dialysis Specialty Care Area": '1091-8' from "HSLOC"
code "Pediatric Solid Organ Transplant Specialty Care Area": '1093-4' from "HSLOC"
code "Solid Organ Transplant Specialty Care Area": '1092-6' from "HSLOC"
code "Adult Step Down Unit": '1099-1' from "HSLOC"
code "Pediatric Step Down Unit": '1100-7' from "HSLOC"
code "Oncology Step Down Unit": '1227-8' from "HSLOC"
code "Adult Mixed Acuity Unit": '1210-4' from "HSLOC"
code "Pediatric Mixed Acuity Unit": '1211-2' from "HSLOC"
code "Mixed Age Mixed Acuity Unit": '1212-0' from "HSLOC"
code "Oncology Mixed Acuity Unit (all ages)": '1236-9' from "HSLOC"

concept "Specialty, Step-Down And Mixed Acuity Units": {
  "Dialysis Specialty Care Area",
  "Pediatric Dialysis Specialty Care Area",
  "Pediatric Solid Organ Transplant Specialty Care Area",
  "Solid Organ Transplant Specialty Care Area",
  "Adult Step Down Unit",
  "Pediatric Step Down Unit",
  "Oncology Step Down Unit",
  "Adult Mixed Acuity Unit",
  "Pediatric Mixed Acuity Unit",
  "Mixed Age Mixed Acuity Unit",
  "Oncology Mixed Acuity Unit (all ages)"
}

code "Inpatient Hospice": '1165-0' from "HSLOC"
code "Chronic Alzheimer's Unit": '1103-1' from "HSLOC"
code "Chronic Behavioral Health/Psych Unit": '1104-9' from "HSLOC"
code "Chronic Rehabilitation Unit": '1105-6' from "HSLOC"
code "Chronic Care Unit": '1102-3' from "HSLOC"
code "Ventilator Dependent Unit": '1164-3' from "HSLOC"

concept "Chronic Care Units In A Hospital": {
  "Inpatient Hospice",
  "Chronic Alzheimer's Unit",
  "Chronic Behavioral Health/Psych Unit",
  "Chronic Rehabilitation Unit",
  "Chronic Care Unit",
  "Ventilator Dependent Unit"
}

// Inpatient areas without beds. They start a hospital stay, but an event is never reported from them.
code "Operating Room/Suite": '1096-7' from "HSLOC"
code "Cesarean Section Room/Suite": '1095-9' from "HSLOC"
code "Interventional Radiology": '1203-9' from "HSLOC"
code "Cardiac Catheterization Room/Suite": '1005-8' from "HSLOC"
code "Post-Anesthesia Care Unit/Recovery Room": '1097-5' from "HSLOC"

concept "Inpatient Areas Without Beds": {
  "Operating Room/Suite",
  "Cesarean Section Room/Suite",
  "Interventional Radiology",
  "Cardiac Catheterization Room/Suite",
  "Post-Anesthesia Care Unit/Recovery Room"
}

// Places a patient goes to for a test or treatment while still assigned to a unit.
code "Endoscopy Suite": '1007-4' from "HSLOC"
code "Radiology": '1008-2' from "HSLOC"
code "Pulmonary Function Testing": '1009-0' from "HSLOC"
code "Hyperbaric Oxygen Center": '1017-3' from "HSLOC"
code "Infusion Center": '1018-1' from "HSLOC"
code "Specimen Collection Area (Healthcare)": '1019-9' from "HSLOC"
code "Mobile MRI/CT": '1175-9' from "HSLOC"
code "Transport Service": '1178-3' from "HSLOC"
code "Therapeutic Apheresis Clinic": '1207-0' from "HSLOC"
code "Treatment Room": '1209-6' from "HSLOC"
code "Outpatient Operating Room/Suite (Attached)": '1242-7' from "HSLOC"
code "Pediatric Outpatient Operating Room/Suite (Attached)": '1248-4' from "HSLOC"

concept "Test And Treatment Areas": {
  "Endoscopy Suite",
  "Radiology",
  "Pulmonary Function Testing",
  "Hyperbaric Oxygen Center",
  "Infusion Center",
  "Specimen Collection Area (Healthcare)",
  "Mobile MRI/CT",
  "Transport Service",
  "Therapeutic Apheresis Clinic",
  "Treatment Room",
  "Outpatient Operating Room/Suite (Attached)",
  "Pediatric Outpatient Operating Room/Suite (Attached)"
}

// Outpatient areas that must report events when the hospital reports facility-wide.
code "Emergency Department": '1108-0' from "HSLOC"
code "Pediatric Emergency Department": '1109-8' from "HSLOC"
code "24-Hour Observation Area": '1162-7' from "HSLOC"

concept "Emergency And Observation Areas": {
  "Emergency Department",
  "Pediatric Emergency Department",
  "24-Hour Observation Area"
}

// Marks a unit certified by CMS under its own number (CCN), as a second type on the Location.
code "Inpatient Rehabilitation Facility Unit(s)": '1264-1' from "HSLOC"
code "Inpatient Psychiatric Facility Unit(s)": '1265-8' from "HSLOC"

concept "Separately Certified Units": {
  "Inpatient Rehabilitation Facility Unit(s)",
  "Inpatient Psychiatric Facility Unit(s)"
}

concept "Labor, Delivery And Postpartum Units": {
  "Labor and Delivery Ward",
  "Labor, Delivery, Recovery, Postpartum Suite",
  "Postpartum Ward"
}

parameter "Measurement Period" Interval<DateTime>

context Patient

// The observed events, one result for each.
define "Initial Population":
  "Observed Events Counted In The SIR" Event
    return Event.result

// ---- C. difficile toxin results ----

define "Final Lab Results":
  [LaboratoryResultObservation] Result
    where Result.status in { 'final', 'amended', 'corrected' }

define "Specimens":
  [USCoreSpecimenProfile]

define "Toxin Test Results":
  "Final Lab Results" Result
    where Result.code ~ "C. difficile Toxin Tests"

// When one specimen has several tests, the last one decides. Tests with no time, or the
// same time, count as done together, and then any positive one is enough.
define "Positive C. difficile Toxin Results":
  "Toxin Test Results" Result
    where "Has Finding"(Result, "Positive Findings")
      and not exists (
        "Toxin Test Results" Later
          where "Has Finding"(Later, "Negative Findings")
            and "Specimen Key"(Later) = "Specimen Key"(Result)
            and Later.issued after Result.issued
      )

define function "Specimen Key"(result LaboratoryResultObservation):
  Coalesce(Last(Split(result.specimen.reference, '/')), ToString("Collection Time"(result)))

define function "Has Finding"(result LaboratoryResultObservation, findings Concept):
  Coalesce(result.value as Concept ~ findings, false)
    or exists (result.interpretation Interpretation where Interpretation ~ findings)

define function "Specimen Of"(result LaboratoryResultObservation):
  singleton from (
    "Specimens" Sample
      where Sample.id = Last(Split(result.specimen.reference, '/'))
  )

// The specimen's own collection time, or else the clinically relevant time of the result.
define function "Collection Time"(result LaboratoryResultObservation):
  Coalesce(
    "Specimen Of"(result).collection.collected as DateTime,
    ("Specimen Of"(result).collection.collected as Interval<DateTime>).low,
    result.effective as DateTime,
    (result.effective as Interval<DateTime>).low
  )

// ---- Hospital visits and the units the patient was in ----

define "Hospital Visits":
  ( [Encounter] Visit
      let
        lastDay: case
          when Visit.period.high is not null then date from Visit.period.high
          when Visit.status = 'finished' then null
          else @9999-12-30
        end
      where Visit.status in { 'arrived', 'triaged', 'in-progress', 'onleave', 'finished' }
        and Visit.period.low is not null
        and lastDay is not null
      return Tuple {
        id: Visit.id,
        firstDay: date from Visit.period.low,
        lastDay: lastDay,
        begins: Visit.period.low,
        ends: Visit.period.high,
        stays: Visit.location Stay
          where Coalesce(Stay.status, 'completed') in { 'active', 'completed' }
      }
  )

define "Locations":
  [Location]

// One result for each unit of a visit. A unit with no Location record, or with a type that is
// not listed above, is kept: the patient was somewhere, but no event can be placed there.
// A visit's only unit may take its start from the visit. When one of several units has no
// start, their order is not known, so no event can be placed in any of them.
define "Unit Stays":
  flatten (
    "Hospital Visits" Visit
      let unitsInOrder: Count(Visit.stays) = 1
        or not exists (Visit.stays Stay where Stay.period.low is null)
      return (
        ("Positions"(Count(Visit.stays))) Position
          let
            Stay: Visit.stays[Position],
            begins: Coalesce(Stay.period.low, if Count(Visit.stays) = 1 then Visit.begins else null),
            place: singleton from (
              "Locations" Place
                where Place.id = Last(Split(Stay.location.reference, '/'))
            )
          where begins is not null
          return Tuple {
            visitId: Visit.id,
            position: Position,
            visitFirstDay: Visit.firstDay,
            visitLastDay: Visit.lastDay,
            visitEnds: Visit.ends,
            begins: "At Hour If Missing"(begins, 0, 0),
            beginsSecond: difference in seconds between @2000-01-01T00:00:00.0Z and "At Hour If Missing"(begins, 0, 0),
            beginsMillisecond: Coalesce(millisecond from begins, 0),
            ends: "At Hour If Missing"(Stay.period.high, 23, 59),
            unit: place.id,
            canHoldEvents: unitsInOrder
              and ("Is Bedded Inpatient Unit"(place) or "Has Type"(place, "Emergency And Observation Areas")),
            isPassedOver: "Has Type"(place, "Inpatient Areas Without Beds") or "Has Type"(place, "Test And Treatment Areas"),
            hasBeds: "Is Bedded Inpatient Unit"(place),
            isInpatient: "Is Bedded Inpatient Unit"(place) or "Has Type"(place, "Inpatient Areas Without Beds"),
            isSeparatelyCertified: "Has Type"(place, "Separately Certified Units"),
            isNeonatal: "Has Type"(place, "Neonatal Units"),
            isMaternity: "Has Type"(place, "Labor, Delivery And Postpartum Units")
          }
      )
  )

define function "Has Type"(place Location, types Concept):
  exists (place.type PlaceType where PlaceType ~ types)

define function "Is Bedded Inpatient Unit"(place Location):
  "Has Type"(place, "Critical Care Units")
    or "Has Type"(place, "Neonatal Units")
    or "Has Type"(place, "Wards")
    or "Has Type"(place, "Specialty, Step-Down And Mixed Acuity Units")
    or "Has Type"(place, "Chronic Care Units In A Hospital")

// Hospital day 1 is the day the patient first reaches an inpatient area, whatever the
// billing status. Stays that overlap, or follow with no day missed, are one stay.
define "Inpatient Periods":
  collapse (
    "Hospital Visits" Visit
      let firstInpatientStay: Min(
        "Unit Stays" Stay
          where Stay.isInpatient
            and Stay.visitFirstDay = Visit.firstDay
            and Stay.visitLastDay = Visit.lastDay
          return date from Stay.begins
      )
      where firstInpatientStay on or before Visit.lastDay
      return Interval[firstInpatientStay, Visit.lastDay]
  ) per day

// The unit the patient was assigned to when the specimen was collected: the last unit reached
// by then that the patient had not left, or else the last unit reached. It may be a unit of
// unknown type. Of units reached at the same moment, the one of the visit whose id sorts last is
// taken, and within a visit the one listed last. The sort is by whole numbers and ids, because
// some engines do not see two equal times as a tie and would never reach the later keys.
define function "Unit At"(collected DateTime, moment DateTime):
  Coalesce(
    Last(
      ("Unit Stays Begun By"(collected, moment)) Stay
        where Stay.ends is null
          or Stay.ends >= moment
        sort by beginsSecond, beginsMillisecond, visitId, position
    ),
    Last(
      ("Unit Stays Begun By"(collected, moment)) Stay
        sort by beginsSecond, beginsMillisecond, visitId, position
    )
  )

// Only visits that had not ended when the specimen was collected. If either time is a date
// only, the whole last day belongs to the visit.
define function "Unit Stays Begun By"(collected DateTime, moment DateTime):
  "Unit Stays" Stay
    where not Stay.isPassedOver
      and Stay.begins <= moment
      and date from moment in Interval[Stay.visitFirstDay, Stay.visitLastDay]
      and not Coalesce(collected after Stay.visitEnds, false)

// 0, 1, ... size - 1
define function "Positions"(size Integer):
  if size < 1 then List<Integer>{ }
    else ( expand { Interval[0, size - 1] } ) Unit
      return all start of Unit

// A time recorded as a date only is given an hour, so that any two times can be ordered.
define function "At Hour If Missing"(value DateTime, hourIfMissing Integer, minuteIfMissing Integer):
  if value is not null and hour from value is null
    then DateTime(year from value, month from value, day from value, hourIfMissing, minuteIfMissing, 0, 0, timezoneoffset from value)
  else value

// ---- LabID events ----

define "Positives By Unit":
  "Positive C. difficile Toxin Results" Positive
    let
      collected: "Collection Time"(Positive),
      moment: "At Hour If Missing"(collected, 23, 59),
      stay: "Unit At"(collected, moment)
    where day from moment is not null
      and Coalesce(stay.canHoldEvents, false)
      // Babies are not under surveillance for C. difficile.
      and not stay.isNeonatal
      and not ( stay.isMaternity and Coalesce(AgeInYearsAt(date from moment) < 1, false) )
    return Tuple {
      result: Positive,
      id: Positive.id,
      moment: moment,
      collected: date from moment,
      unit: stay.unit,
      isInpatientUnit: stay.hasBeds,
      isSeparatelyCertified: stay.isSeparatelyCertified
    }

// A positive result is an event unless the same unit had an earlier positive in the last
// 14 days, counting the earlier collection date as day 1. Every positive restarts the
// count, including one that was not itself an event.
define "LabID Events":
  "Positives By Unit" Positive
    where not exists (
      "Positives By Unit" Earlier
        where Earlier.unit = Positive.unit
          and "Comes Before"(Earlier.moment, Earlier.id, Positive.moment, Positive.id)
          and difference in days between Earlier.collected and Positive.collected <= 13
    )

// Collected on or after hospital day 4, where day 1 is the day of admission.
define "Hospital-Onset LabID Events":
  "LabID Events" Event
    where Event.isInpatientUnit
      and exists (
        "Inpatient Periods" Stay
          where Event.collected in Stay
            and difference in days between start of Stay and Event.collected >= 3
      )

// Left out: events in a unit with its own CCN, and events that are not incident. An event is
// incident when no earlier event falls in the last 56 days, counting the earlier collection
// date as day 1, in any inpatient, emergency or observation unit of the hospital.
define "Observed Events Counted In The SIR":
  "Hospital-Onset LabID Events" Event
    where not Event.isSeparatelyCertified
      and Event.collected in Interval[date from start of "Measurement Period", date from end of "Measurement Period"]
      and not exists (
        "LabID Events" Earlier
          where "Comes Before"(Earlier.moment, Earlier.id, Event.moment, Event.id)
            and difference in days between Earlier.collected and Event.collected <= 55
      )

define function "Comes Before"(moment DateTime, id String, otherMoment DateTime, otherId String):
  moment < otherMoment
    or ( moment = otherMoment and id < otherId )
