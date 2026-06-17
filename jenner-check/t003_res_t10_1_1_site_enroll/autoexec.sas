options obs=100 validvarname=v7 nofmterr missing="" ls=100 pageno=1;

/* ------------------------------------------------------------------ *
 * Sample ADSL (Subject-Level Analysis Dataset) for INO-Ped-ALL-1     *
 * T10.1.1 reads libraw.adsl and tabulates enrollment by study site.  *
 * SITEID values are the four real four-digit center codes the table  *
 * maps to site names; this sample supplies USUBJID + SITEID so the   *
 * site-frequency logic runs end to end.                              *
 * ------------------------------------------------------------------ */
data work.adsl;
  length USUBJID $20;
  input USUBJID $ SITEID;
  datalines;
INO-001 138616104
INO-002 138616104
INO-003 138616104
INO-004 239900631
INO-005 239900631
INO-006 279801298
INO-007 409919911
INO-008 409919911
INO-009 409919911
INO-010 409919911
;
run;
