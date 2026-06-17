options obs=100 validvarname=v7 nofmterr missing="" ls=100 pageno=1;

/* ------------------------------------------------------------------ *
 * Sample ADDS (disposition analysis dataset) for INO-Ped-ALL-1       *
 * CC Table 1 (case-review material). The table reads libraw.adds and *
 * lists subjects whose WITHDRAW disposition record is not COMPLETED. *
 * This sample carries the columns the listing prints: SUBJID, site,  *
 * sex, age, the analysis start date/day and the disposition value.   *
 * ------------------------------------------------------------------ */
data work.adds;
  length USUBJID $20 SUBJID $12 SITENM $40 SEX $1 PARAMCD $12 AVALC $16;
  input USUBJID $ SUBJID $ SITENM & $30. SEX $ AGE
        ASTDT :yymmdd10. ASTDY PARAMCD $ AVALC & $16.;
  format ASTDT yymmdd10.;
  datalines;
INO-001 001-001 National Cancer Center Hospital M 7 2021-05-04 120 WITHDRAW ADVERSE EVENT
INO-002 002-001 NHO Nagoya Medical Center       F 5 2021-04-18 90  WITHDRAW COMPLETED
INO-003 003-001 Osaka City General Hospital     M 9 2021-08-20 200 WITHDRAW WITHDRAWAL BY SUBJECT
INO-004 004-001 NHO Kyushu Cancer Center        F 4 2021-04-01 45  WITHDRAW PROGRESSIVE DISEASE
INO-005 002-002 NHO Nagoya Medical Center       M 6 2021-06-10 140 WITHDRAW COMPLETED
;
run;
