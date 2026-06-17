options obs=100 validvarname=v7 nofmterr missing="" ls=100 pageno=1;

/* ------------------------------------------------------------------ *
 * Sample ADSL for the demographics table (T14.1.1) of INO-Ped-ALL-1. *
 * The table summarises continuous baseline characteristics with the  *
 * %mean macro and categorical ones with the %freq macro. This sample *
 * carries the population flags plus the continuous variables the     *
 * %mean calls summarise (AGE, BSA, HEIGHT, WEIGHT, BMI) and the      *
 * recoded sex (SEXN) and age-group (AGEGR1N) the %freq calls count.  *
 * ------------------------------------------------------------------ */
data work.adsl;
  length USUBJID $20 SAFFL FASFL PPSFL DLTFL $1;
  input USUBJID $ SAFFL $ FASFL $ PPSFL $ DLTFL $
        SEXN AGEGR1N AGE BSA HEIGHT WEIGHT BMI;
  datalines;
INO-001 Y Y Y Y 1 1 7  0.85 122 23.1 15.5
INO-002 Y Y Y N 2 1 5  0.72 110 18.4 15.2
INO-003 Y Y Y Y 1 2 9  0.98 135 28.7 15.7
INO-004 Y Y Y N 2 2 12 1.21 150 38.2 17.0
INO-005 Y Y Y Y 1 1 4  0.66 102 16.1 15.5
INO-006 Y Y Y N 2 3 15 1.45 162 49.5 18.9
INO-007 Y Y Y Y 1 2 10 1.08 140 31.0 15.8
INO-008 Y Y Y Y 2 1 6  0.78 116 20.3 15.1
;
run;
