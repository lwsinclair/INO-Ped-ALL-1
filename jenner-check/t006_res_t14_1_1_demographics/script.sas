**********************************************************************;
* Adapted from program/INO-Ped-ALL-1_RES_T14.1.1.sas                 *
* (INO-Ped-ALL-1, NHO Nagoya Medical Center & NPO-OSCR, MIT).        *
*                                                                    *
* Baseline demographics. Two of the table's summary engines are kept *
* verbatim:                                                          *
*   %mean - PROC MEANS (n / mean / std / median / min / max), then a *
*           DATA step that formats mean+/-SD, median and min~max cells*
*           and PROC TRANSPOSE to lay the four lines out per row;     *
*   %freq - PROC FREQ (tables / out= outcum) merged against a do-loop *
*           skeleton so every level appears, with n and % cells.      *
* Only the LIBNAME/%INCLUDE, the Excel template open and the DDE      *
* write-out were removed: libraw.adsl is supplied by autoexec.sas as  *
* work.adsl, and the per-statistic results are printed.              *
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
%read(adsl,SAFFLN);

/* total N (distinct subjects in the safety set) */
proc sql noprint;
  select count(distinct USUBJID) into: cnt from adsl;
quit;
%put ************** CNT = &cnt;

%macro mean(no,val,med_len,med_put,sd_len,sd_put,min_len,min_put);
  proc means data = adsl nway noprint ;
    var   &val ;
    output out = _out&no. n=n mean=mean std=std median=median min=min max=max;
  run ;

  data _out&no.;
    length wk1-wk4 $50.;
    set _out&no.;
    if ^missing(n)      then wk1 =strip(put(n,best.));
    if ^missing(mean)   then wk2 =trim(left(put(round(mean,&med_len.),&med_put.)));
    else                     wk2 ="-";
    if ^missing(std)    then wk2 =trim(left(wk2))||" +/- "||trim(left(put(round(std,&sd_len.),&sd_put.)));
    else                     wk2 =trim(left(wk2))||" +/- -";
    if n(mean,std)=0    then wk2 ="-";

    if ^missing(median) then wk3 = trim(left(put(round(median,&med_len.),&med_put.)));
    else                     wk3 = "-";

    if ^missing(min)    then wk4 =trim(left(put(round(min,&min_len.),&min_put.)));
    else                     wk4 ="-";
    wk4 = trim(left(wk4));
    if ^missing(max)    then wk4 =trim(left(wk4))||" - "||trim(left(put(round(max,&min_len.),&min_put.)));
    else                     wk4 =trim(left(wk4))||" -";
    variable = "&val";
  run;

  proc transpose data=_out&no. out=out&no. prefix=out;
    var wk1 wk2 wk3 wk4;
  run;

  data  out&no.;
    length no line 8 stat $12 out1 $50;
    set  out&no.;
    no = &no.;
    line = input(compress(_name_,"wk"),best.);
    select(line);
      when(1) stat="N";
      when(2) stat="Mean +/- SD";
      when(3) stat="Median";
      when(4) stat="Min - Max";
      otherwise;
    end;
  run ;
%mend ;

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
    length no line 8 out1 out2 $50;
    merge dmy(in=x) out&no.;
    by &var.;
    if x;
    no = &no.;
    line = &var.;

    if count = . then count = 0;
    per = count/&cnt.*100;

    out1 = strip(put(round(count,1),8.0)) ;
    out2 = strip(put(round(per,0.1),8.1)) ;
  run;

  proc sort data=out&no.; by no line; run;
%mend;

%MEAN(02 ,AGE      ,0.1,8.1,0.01,8.2,1.,8.) ;
%MEAN(04 ,BSA      ,0.001,8.3,0.0001,8.4,0.01,8.2) ;
%MEAN(05 ,HEIGHT   ,0.1,8.1,0.01,8.2,1.,8.) ;
%MEAN(06 ,WEIGHT   ,0.01,8.2,0.001,8.3,0.1,8.1) ;
%MEAN(07 ,BMI      ,0.001,8.3,0.0001,8.4,0.01,8.2) ;
%FREQ(01 ,SEXN     , %STR(1 TO 2) , , FLG=0);
%FREQ(03 ,AGEGR1N  , %STR(1 TO 3) , , FLG=0);

/* continuous baseline characteristics */
data continuous;
  length characteristic $10;
  set out02 out04 out05 out06 out07;
  select(no);
    when(2) characteristic="Age (yr)";
    when(4) characteristic="BSA (m2)";
    when(5) characteristic="Height";
    when(6) characteristic="Weight";
    when(7) characteristic="BMI";
    otherwise;
  end;
  keep characteristic stat out1;
run;

proc print data=continuous noobs label;
  label characteristic="Characteristic" stat="Statistic" out1="Value";
  var characteristic stat out1;
  title "T14.1.1 - Baseline continuous characteristics (PROC MEANS engine)";
run;

/* categorical baseline characteristics: sex and age group */
data categorical;
  length characteristic $10;
  set out01(in=a) out03(in=b);
  if a then characteristic="Sex";
  else characteristic="Age group";
  keep characteristic line out1 out2;
run;

proc print data=categorical noobs label;
  label characteristic="Characteristic" line="Level"
        out1="n" out2="%";
  var characteristic line out1 out2;
  title "T14.1.1 - Baseline categorical characteristics (PROC FREQ engine)";
run;
