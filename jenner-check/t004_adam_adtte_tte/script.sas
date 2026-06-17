**********************************************************************;
* Adapted from program/INO-Ped-ALL-1_ADaM_ADTTE.sas                  *
* (INO-Ped-ALL-1, NHO Nagoya Medical Center & NPO-OSCR, MIT).        *
*                                                                    *
* ADTTE builds the time-to-event analysis dataset. The core is kept  *
* verbatim: the prior-HSCT flag (wk10 / AHSCT merge), the Overall    *
* Survival and Non-Relapse Mortality parameter derivations (sort to  *
* last record per subject, set CNSR per AVALC), the union (wk40) and *
* the time-to-event arithmetic against TRTSDT                        *
*   if ADT>=TRTSDT>. then AVAL=ADT-TRTSDT+1;                          *
*   if .<ADT < TRTSDT then AVAL=ADT-TRTSDT;                           *
* and the PROC SQL CREATE TABLE that labels/formats the BDS columns.  *
* Only the LIBNAME/%INCLUDE and the libout output write were removed: *
* libout.adsl / libout.adds / libraw.pr are supplied by autoexec.sas *
* as work datasets and the result is printed.                        *
**********************************************************************;
%let file = adtte;

/*** Data Reading ***/
%macro read(filename);
  data  work.&filename.;
    set work.&filename.;
    informat _all_;
    format _all_;
  run ;
%mend;
%read(pr);

data  adsl;
  set work.adsl ;
  keep STUDYID USUBJID TRTSDT SITEID SITENM ;
run ;

data  adds;
  set work.adds ;
run ;

/*** PR ***/
data  wk10;
  set  pr;
  if PRSPID="HSCT";
  keep USUBJID;
run ;

data  adsl;
  length AHSCT $200.;
  merge  adsl wk10(in=a);
  by  USUBJID;
  if a=1 then AHSCT="Y";
  else AHSCT="N";
run ;

/*** ADDS ***/
*** Overall Survival;
proc sort data=adds out=wk20; by USUBJID descending ASTDY; run ;
proc sort data=wk20 nodupkey ; by USUBJID ; run ;

data  wk20;
  length USUBJID PARAM PARAMCD  $200.;
  set  wk20(keep=USUBJID AVALC ASTDT);
  PARAM="Overall Survival";
  PARAMCD="OS";
  if  AVALC="COMPLETED" then do;
    CNSR=1;
    ADT=ASTDT;
  end;
  else if AVALC^="" then do;
    CNSR=0;
    ADT=ASTDT;
  end ;
  drop AVALC ASTDT;
run ;

*** Non-Relapse Mortality;
proc sort data=adds out=wk30; by USUBJID descending ASTDY; run ;
proc sort data=wk30 nodupkey ; by USUBJID ; run ;

data  wk30;
  length USUBJID PARAM PARAMCD  $200.;
  set  wk30(keep=USUBJID AVALC ASTDT);
  PARAM="Non-Relapse Mortality";
  PARAMCD="NONR";
  if  AVALC="COMPLETED" then do;
    CNSR=1;
    ADT=ASTDT;
  end;
  else do;
    CNSR=2;
    ADT=ASTDT;
  end ;
  drop AVALC ASTDT;
run ;

data  wk40;
  set  wk20 wk30;
run;

/* adsl */
proc sort data=wk40; by USUBJID; run ;

data  wk00;
  merge  wk40(in=a) adsl;
  by  USUBJID;
  if a;
  if ADT>=TRTSDT>. then AVAL=ADT-TRTSDT+1;
  if .<ADT < TRTSDT then AVAL=ADT-TRTSDT;
  STARTDT=TRTSDT;
  if AVAL=. then delete;
run ;

/* output */
proc sql ;
   create table &file as
   select
      STUDYID  LENGTH=200    LABEL="Study Identifier",
      USUBJID  LENGTH=200    LABEL="Unique Subject Identifier",
      TRTSDT  LENGTH=8  FORMAT=YYMMDD10.  LABEL="Date of First Exposure to Treatment",
      SITEID  LENGTH=8    LABEL="Study Site Identifier",
      SITENM  LENGTH=200    LABEL="Study Site Name",
      AHSCT  LENGTH=200    LABEL="After HSCT",
      PARAM  LENGTH=200    LABEL="Parameter",
      PARAMCD  LENGTH=200    LABEL="Parameter Code",
      STARTDT  LENGTH=8  FORMAT=YYMMDD10.  LABEL="Time to Event Origin Date for Subject",
      AVAL  LENGTH=8    LABEL="Analysis Value",
      ADT  LENGTH=8  FORMAT=YYMMDD10.  LABEL="Analysis Date",
      CNSR      LABEL="Censor"
   from wk00;
quit ;

proc sort data = &file out = adtte_final nodupkey dupout=aaa;
  by USUBJID PARAMCD ;
run;

proc print data=adtte_final noobs label;
  var USUBJID PARAMCD PARAM STARTDT ADT AVAL CNSR AHSCT;
  title "ADTTE - Time-to-Event Analysis Values (AVAL = ADT - TRTSDT, +1 when on/after origin)";
run;
