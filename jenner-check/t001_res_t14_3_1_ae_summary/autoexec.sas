options obs=100 validvarname=v7 nofmterr missing="" ls=100 pageno=1;

/* ------------------------------------------------------------------ *
 * Sample ADAE (Analysis Dataset - Adverse Events) for INO-Ped-ALL-1  *
 * T14.3.1 reads libraw.adae. This bundle ships a small, shape-       *
 * faithful sample carrying the columns the table actually uses:      *
 *   population flags (SAFFL/FASFL/PPSFL/DLTFL), USUBJID, AESEQ,       *
 *   relationship (AERELN), seriousness (AESER), toxicity grade       *
 *   (AETOXGR) and action taken (AEACN). The AE-overview counting     *
 *   logic then runs against work.adae unchanged.                     *
 * ------------------------------------------------------------------ */
data work.adae;
  length USUBJID $20 SAFFL FASFL PPSFL DLTFL AESER $1 AEACN $20;
  input USUBJID $ AESEQ AERELN AESER $ AETOXGR AEACN & $20.
        SAFFL $ FASFL $ PPSFL $ DLTFL $;
  datalines;
INO-001 1 1 Y 3 DRUG WITHDRAWN     Y Y Y Y
INO-001 2 1 N 2 DOSE REDUCED       Y Y Y Y
INO-002 1 0 N 1 DRUG INTERRUPTED   Y Y Y N
INO-002 2 1 Y 4 DOSE REDUCED       Y Y Y N
INO-003 1 1 N 2 NONE               Y Y Y Y
INO-004 1 1 Y 5 DRUG WITHDRAWN     Y Y Y N
INO-005 1 0 N 3 DRUG INTERRUPTED   Y Y Y Y
INO-005 2 1 Y 4 DOSE REDUCED       Y Y Y Y
INO-006 1 1 N 1 NONE               Y Y Y N
INO-007 1 1 Y 3 DOSE REDUCED       Y Y Y Y
INO-007 2 0 N 2 DRUG INTERRUPTED   Y Y Y Y
INO-008 1 1 N 5 DRUG WITHDRAWN     Y Y Y Y
;
run;
