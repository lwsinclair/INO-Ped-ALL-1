**********************************************************************;
* Adapted from program/INO-Ped-ALL-1_RES_T10.1.1.sas                 *
* (INO-Ped-ALL-1, NHO Nagoya Medical Center & NPO-OSCR, MIT).        *
*                                                                    *
* Enrollment-by-site table. The SITEID->SITEIDN recode (SELECT/WHEN  *
* over the four center codes), the %val total count and the %freq    *
* macro (PROC FREQ tables / out= outcum, then a MERGE against a      *
* do-loop "dmy" skeleton so every site appears even at zero count    *
* and counts become n / %) are kept verbatim. Only the LIBNAME/      *
* %INCLUDE, Excel template open and DDE write-out were removed:      *
* libraw.adsl is supplied by autoexec.sas as work.adsl and wk00 is   *
* printed with the site names the table assigns.                     *
**********************************************************************;

data  adsl;
  set  work.adsl;
  select(SITEID);
    when(138616104) SITEIDN=1;
    when(239900631) SITEIDN=2;
    when(279801298) SITEIDN=3;
    when(409919911) SITEIDN=4;
    otherwise;
  end ;
run ;

/***Macro***/
%macro val(var, where, db=adsl, key=USUBJID);
  %global &var.;
  proc sql noprint;
    select count(distinct &key) into: &var.
    from &db.;
  quit;
  %put ************** &var. = &&&var..;
%mend;

%macro freq(no,var,num1,jyoken,flg,db=adsl);
  proc freq data=&db. noprint;
    tables &var./out=out&no. outcum;
    %if &flg.=1 %then %do;
      where &jyoken.;
    %end;
  run;

  data dmy;
    do &var. =  &num1.;
      output;
    end;
  run;

  data out&no.;
    length no line close 8 out1 out2 $50;
    merge dmy(in=x) out&no.;
    by &var.;
    if x;
    no = &no.;
    line = &var.;

    if count = . then count = 0;
    per = count/&cnt.*100;

    out1 = strip(put(round(count,1),8.0)) ;
    out2 = strip(put(round(per,0.1),8.1)) ;

    if &var. = 901 and count = 0 then close = 1 ;
  run;

  proc sort data=out&no.; by no line; run;
%mend;

%VAL(CNT ,);
%FREQ(01 ,SITEIDN , %STR(1 TO 4) , , FLG=0);

data  header;
  length out0 out1 $200.;
  out0="Registration Set";
  out1=strip(put(&CNT,best.));
run ;

data  wk00;
  length out0 out1 $200.;
  set  header
       out01 ;
       if  SITEIDN=1 then OUT0="National Cancer Center Hospital";
       if  SITEIDN=2 then OUT0="National Hospital Organization Nagoya Medical Center";
       if  SITEIDN=3 then OUT0="Osaka City General Hospital";
       if  SITEIDN=4 then OUT0="National Hospital Organization Kyushu Cancer Center";
  keep OUT0 OUT1;
run ;

proc print data=wk00 noobs label;
  label out0="Site" out1="N";
  var out0 out1;
  title "T10.1.1 - Subject Enrollment by Study Site";
run;
