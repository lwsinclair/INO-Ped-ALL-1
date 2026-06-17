options obs=100 validvarname=v7 nofmterr missing="" ls=100 pageno=1;

/* ------------------------------------------------------------------ *
 * Sample ADRS (Analysis Dataset - Response) for INO-Ped-ALL-1        *
 * T14.2.1.1 reads libraw.adrs and keeps PARAMCD="BESTRESP".          *
 * The study's ADRS is held in an external library; this bundle ships *
 * a small, shape-faithful sample (PPSFL / SAFFL / FASFL / DLTFL      *
 * population flags + PARAMCD + AVALC best-response) so the table's   *
 * binomial response-rate logic runs end to end.                      *
 * ------------------------------------------------------------------ */
data work.adrs;
  length USUBJID $20 PARAMCD $8 AVALC $8
         SAFFL FASFL PPSFL DLTFL $1;
  input USUBJID $ PARAMCD $ AVALC $ SAFFL $ FASFL $ PPSFL $ DLTFL $;
  datalines;
INO-001 BESTRESP CR  Y Y Y Y
INO-002 BESTRESP CRi Y Y Y N
INO-003 BESTRESP CR  Y Y Y Y
INO-004 BESTRESP PD  Y Y Y N
INO-005 BESTRESP CR  Y Y Y Y
INO-006 BESTRESP SD  Y Y Y N
INO-007 BESTRESP CRi Y Y Y Y
INO-008 BESTRESP CR  Y Y Y Y
INO-009 BESTRESP PR  Y Y Y N
INO-010 BESTRESP CR  Y Y Y Y
INO-011 BESTRESP NE  Y Y N N
INO-012 BESTRESP CR  Y Y Y Y
;
run;
