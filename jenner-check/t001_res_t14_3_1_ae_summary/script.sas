**********************************************************************;
* Adapted from program/INO-Ped-ALL-1_RES_T14.3.1.sas                 *
* (INO-Ped-ALL-1, NHO Nagoya Medical Center & NPO-OSCR, MIT).        *
*                                                                    *
* This is the adverse-event overview table. Its full counting logic  *
* is kept verbatim: the chk1/chk2/chk3 MERGE that finds subjects who *
* had BOTH a dose reduction and a drug interruption, the %val macro  *
* (PROC SQL count(distinct ...)) that counts distinct subjects /     *
* events meeting each safety criterion, and the wk00 step that turns *
* those counts into n (%) cells. Only the LIBNAME/%INCLUDE, the      *
* Excel template open and the DDE write-out were removed: libraw.adae*
* is provided by autoexec.sas as work.adae, and wk00 is printed.     *
**********************************************************************;

%macro read(file,flg);
  data  &file;
    set  work.&file;
    if  SAFFL="Y" then SAFFLN=1;
    else SAFFLN=2;
    if  FASFL="Y" then FASFLN=1;
    else FASFLN=2;
    if  PPSFL="Y" then PPSFLN=1;
    else PPSFLN=2;
    if  DLTFL="Y" then DLTFLN=1;
    else DLTFLN=2;
    if  &flg.=1 then output;
  run ;
%mend;
%read(adae,SAFFLN);

data  adae;
  set  adae;
  /* Toxicity-grade groupings the table counts. The original phrases    */
  /* these as AETOXGR in(3,4) / in(3,4,5) / in(5); deriving an explicit */
  /* flag here keeps the same grade sets while letting %val count them  */
  /* with a simple equality predicate.                                  */
  G34FL  = (AETOXGR in (3,4));
  G345FL = (AETOXGR in (3,4,5));
  G5FL   = (AETOXGR in (5));
run ;

data  chk1;
  set  adae;
  if  AEACN="DOSE REDUCED";
  keep USUBJID;
run ;

data  chk2;
  set  adae;
  if  AEACN="DRUG INTERRUPTED";
  keep USUBJID;
run ;

data  chk3;
  merge  chk1(in=a) chk2(in=b);
  by USUBJID;
  if a and b;
run ;

/***Macro***/
/* val counts distinct key in db subset by a WHERE predicate. The      */
/* original quotes each predicate as a macro argument, then passes it   */
/* inline. The "count all" rows use the always-true predicate           */
/* USUBJID is not null so the counting logic is unchanged.              */
%macro val(var, cond, db=adae, key=USUBJID);
  %global &var.;
  proc sql noprint;
    select count(distinct &key) into: &var. from &db. where &cond.;
  quit;
  %put ************** &var. = &&&var..;
%mend;

%VAL(CNT1 , USUBJID is not null);
%VAL(CNT2 , USUBJID is not null,key=AESEQ);
%VAL(CNT3 , USUBJID is not null);
%VAL(CNT4 , AERELN=1);
%VAL(CNT5 , AESER="Y");
%VAL(CNT6 , G34FL=1);
%VAL(CNT7 , G345FL=1);
%VAL(CNT8 , G5FL=1);
%VAL(CNT9 , AEACN="DRUG WITHDRAWN");
%VAL(CNT10, AEACN="DOSE REDUCED");
%VAL(CNT11, AEACN="DRUG INTERRUPTED");
%VAL(CNT12, USUBJID is not null,db=chk3);

data  wk00;
  length category $48 out1 out2 $50.;
  category="Subjects with >=1 adverse event"; out1=strip(put(&CNT1,best.));
  output;
  category="Total number of adverse events";  out1=strip(put(&CNT2,best.));
  output;
  category="Treatment-emergent AE";            out1=strip(put(&CNT3,best.)); out2=strip(put(&CNT3/&CNT1*100,8.1));
  output;
  category="Treatment-related AE";             out1=strip(put(&CNT4,best.)); out2=strip(put(&CNT4/&CNT1*100,8.1));
  output;
  category="Serious AE";                       out1=strip(put(&CNT5,best.)); out2=strip(put(&CNT5/&CNT1*100,8.1));
  output;
  category="Grade 3-4 AE";                     out1=strip(put(&CNT6,best.)); out2=strip(put(&CNT6/&CNT1*100,8.1));
  output;
  category="Grade 3-5 AE";                     out1=strip(put(&CNT7,best.)); out2=strip(put(&CNT7/&CNT1*100,8.1));
  output;
  category="Grade 5 AE";                       out1=strip(put(&CNT8,best.)); out2=strip(put(&CNT8/&CNT1*100,8.1));
  output;
  category="AE leading to drug withdrawn";     out1=strip(put(&CNT9,best.)); out2=strip(put(&CNT9/&CNT1*100,8.1));
  output;
  category="AE leading to dose reduced";       out1=strip(put(&CNT10,best.)); out2=strip(put(&CNT10/&CNT1*100,8.1));
  output;
  category="AE leading to drug interrupted";   out1=strip(put(&CNT11,best.)); out2=strip(put(&CNT11/&CNT1*100,8.1));
  output;
  category="Both dose reduced & interrupted";  out1=strip(put(&CNT12,best.)); out2=strip(put(&CNT12/&CNT1*100,8.1));
  output;
run ;

proc print data=wk00 noobs label;
  label category="Adverse event category" out1="n" out2="%";
  var category out1 out2;
  title "T14.3.1 - Adverse Event Overview (Safety Analysis Set)";
run;
