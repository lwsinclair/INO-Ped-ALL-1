options obs=100 validvarname=v7 nofmterr missing="" ls=100 pageno=1;

/* ------------------------------------------------------------------ *
 * Sample inputs for the ADTTE (time-to-event ADaM) derivation of     *
 * INO-Ped-ALL-1. The driver reads three external libraries:          *
 *   libout.adsl  - subject-level dates (we keep the columns the      *
 *                  time-to-event step actually uses)                  *
 *   libout.adds  - disposition events with analysis date / day       *
 *   libraw.pr    - procedures, used to flag prior HSCT               *
 * Dates are SAS date values (YYMMDD10. shown for readability).        *
 * ------------------------------------------------------------------ */

/* ADSL: one row per subject, with first-treatment date TRTSDT */
data work.adsl;
  length USUBJID $20 STUDYID $20 SITENM $40;
  input USUBJID $ STUDYID $ TRTSDT :yymmdd10. SITEID SITENM & $40.;
  format TRTSDT yymmdd10.;
  datalines;
INO-001 INO-PED-ALL-1 2021-01-04 138616104 National Cancer Center Hospital
INO-002 INO-PED-ALL-1 2021-01-18 239900631 NHO Nagoya Medical Center
INO-003 INO-PED-ALL-1 2021-02-01 279801298 Osaka City General Hospital
INO-004 INO-PED-ALL-1 2021-02-15 409919911 NHO Kyushu Cancer Center
;
run;

/* ADDS: disposition / survival records, latest ASTDY per subject is used */
data work.adds;
  length USUBJID $20 AVALC $12;
  input USUBJID $ ASTDY ASTDT :yymmdd10. AVALC & $12.;
  format ASTDT yymmdd10.;
  datalines;
INO-001 120 2021-05-04 COMPLETED
INO-002 90  2021-04-18 ONGOING
INO-003 200 2021-08-20 COMPLETED
INO-004 45  2021-04-01 DEATH
;
run;

/* PR: procedures; PRSPID="HSCT" marks a prior stem-cell transplant */
data work.pr;
  length USUBJID $20 PRSPID $12;
  input USUBJID $ PRSPID $;
  datalines;
INO-001 HSCT
INO-003 HSCT
INO-002 CVAD
;
run;
