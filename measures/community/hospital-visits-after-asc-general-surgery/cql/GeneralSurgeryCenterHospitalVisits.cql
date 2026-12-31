library GeneralSurgeryCenterHospitalVisits version '0.1.0'

// Computed from Medicare claims. HospitalVisitsAfterProcedure finds the procedures and the hospital
// visits, and holds the rules that the five CMS measures of this kind share.
using FHIR version '4.0.1'

include FHIRHelpers version '4.4.000' called FHIRHelpers
include HospitalVisitsAfterProcedure version '0.1.0' called Visits

parameter "Measurement Period" Interval<DateTime>

context Patient

// ---- Populations. Each one is a list of procedures, one professional claim for each date. ----

define "Initial Population":
  "Qualifying Procedures" Claim
    where "Procedure Date"(Claim) in "Performance Period"

define "Denominator":
  "Initial Population"

define "Denominator Exclusions":
  "Initial Population" Claim
    where "Is Excluded"("Procedure Date"(Claim))

define "Numerator":
  ("Initial Population" except "Denominator Exclusions") Claim
    where Visits."Had Unplanned Visit"(
      "Procedure Date"(Claim),
      Visits."Follow-Up"("Procedure Date"(Claim), "Index Procedure Dates"),
      'surgery'
    )

define "Performance Period":
  Interval[date from start of "Measurement Period", date from end of "Measurement Period"]

// ---- Procedures ----

// Also those outside the performance period, because the next procedure ends the follow-up of the one before.
define "Qualifying Procedures":
  Visits."Surgical Center Procedures"("General Surgery Procedures")

// Only these share the hospital visits between them. An excluded procedure takes no visit from another.
define "Index Procedure Dates":
  "Qualifying Procedures" Claim
    where not "Is Excluded"("Procedure Date"(Claim))
    return "Procedure Date"(Claim)

define function "Procedure Date"(claim FHIR.ExplanationOfBenefit):
  Visits."Surgical Center Date"(claim, "General Surgery Procedures")

// A patient who died before day 7 is kept without the full 7 days of enrollment.
define function "Is Excluded"(procedureDate Date):
  not Visits."Was Fee-For-Service After"(procedureDate)
    and not Visits."Died Within Seven Days"(procedureDate)

// ---- Code list: the data dictionary for payment year 2027, table 1. 409 CPT codes. ----

define "General Surgery Procedures":
  ' 10040 10060 10061 10080 10081 10120 10121 10140 10160 10180 11010 11200 11400 11401 11402 11403 11404 
 11406 11420 11421 11422 11423 11424 11426 11440 11441 11442 11443 11444 11446 11450 11451 11462 11463 
 11470 11471 11600 11601 11602 11603 11604 11606 11620 11621 11622 11623 11624 11626 11640 11641 11642 
 11643 11644 11646 11750 11760 11762 11765 11770 11771 11772 11960 11970 11971 12020 12021 12031 12032 
 12034 12035 12036 12037 12041 12042 12044 12045 12046 12047 12051 12052 12053 12054 12055 12056 12057 
 13100 13101 13120 13121 13131 13132 13160 14000 14001 14020 14021 14040 14041 14060 14061 14301 14350 
 15050 15100 15110 15115 15120 15130 15135 15150 15155 15200 15220 15240 15260 15570 15572 15574 15576 
 15600 15610 15620 15630 15650 15730 15731 15733 15734 15736 15738 15740 15750 15760 15769 15770 15771 
 15773 15780 15781 15782 15783 15786 15788 15789 15792 15793 15819 15830 15832 15833 15834 15835 15836 
 15837 15838 15839 15840 15841 15842 15845 15931 15934 15936 15940 15944 15950 15952 15956 17000 17004 
 17106 17107 17108 17110 17111 17260 17261 17262 17263 17264 17266 17270 17271 17272 17273 17274 17276 
 17280 17281 17282 17283 17284 17286 17340 17360 19020 19101 19110 19112 19120 19125 19300 19301 19302 
 19303 19307 19316 19318 19325 19328 19330 19340 19342 19350 19355 19357 19370 19371 19380 20103 21011 
 21012 21501 21552 21555 21931 22902 22903 23071 23075 23330 24071 24075 24200 25071 25075 26010 26011 
 26111 26115 26560 26561 26562 26596 27043 27047 27086 27327 27337 27618 27632 28039 28043 28190 28280 
 29893 30120 30124 31830 37700 37718 37722 37735 37760 37761 37765 37766 37780 37785 38300 38305 38308 
 38500 38510 38520 38525 38530 38531 38542 38550 38555 38570 38571 38572 38573 38700 38740 38745 38760 
 38794 40818 43130 43284 43285 43653 43774 43870 43886 43887 43888 44312 44340 45000 45005 45020 45100 
 45108 45150 45160 45171 45172 45190 45500 45505 45541 45900 45905 45910 45915 46040 46045 46050 46060 
 46070 46080 46083 46200 46220 46221 46230 46250 46255 46257 46258 46260 46261 46262 46270 46275 46280 
 46285 46288 46320 46500 46505 46700 46706 46707 46750 46753 46754 46760 46761 46900 46910 46916 46917 
 46922 46924 46930 46940 46942 46945 46946 46947 46948 47382 47383 47562 47563 47564 48102 49250 49320 
 49321 49322 49324 49325 49402 49419 49426 49429 49436 49440 49441 49442 49495 49496 49500 49501 49505 
 49507 49520 49521 49525 49540 49550 49553 49555 49557 49600 49650 49651 55540 61215 61885 61886 61888 
 69222 '
