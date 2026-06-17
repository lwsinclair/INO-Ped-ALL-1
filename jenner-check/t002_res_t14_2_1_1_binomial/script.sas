**********************************************************************;
* Adapted from program/INO-Ped-ALL-1_RES_T14.2.1.1.sas               *
* (INO-Ped-ALL-1, NHO Nagoya Medical Center & NPO-OSCR, MIT).        *
*                                                                    *
* The complete-response (CR/CRi) binomial response-rate logic is     *
* kept verbatim: the `base` derivation that flags AVALC1/2/3 and the *
* `%bin` macro that runs PROC FREQ with binomial(level="Y") to get   *
* the rate and its exact confidence limits. Only the LIBNAME/%INCLUDE,*
* the Excel/DDE template open, and the DDE write-out were removed -   *
* libraw.adrs is supplied by autoexec.sas as work.adrs, and the      *
* computed wk01-wk03 results are printed instead of pushed to Excel.  *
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
%read(adrs,PPSFLN);

data  base;
  set  adrs;
  if  PARAMCD="BESTRESP";
  if  AVALC in("CR","CRi") then AVALC1="Y";
  else AVALC1="N";
  if  AVALC in("CR") then AVALC2="Y";
  else AVALC2="N";
  if  AVALC in("CRi") then AVALC3="Y";
  else AVALC3="N";
run ;

%macro bin(val,outf);
  proc freq data=base noprint;
    tables &val. / binomial(level="Y");
    output out=&outf. binomial;
  run;

  data  &outf.;
    set  &outf.;
    OUT1=strip(put(N,best.));
    OUT2=strip(put(_BIN_*N,best.));
    OUT3=strip(put(_BIN_*100,8.2));
    OUT4=strip(put(round(XL_BIN*100,0.01),8.2));
    OUT5=strip(put(round(XU_BIN*100,0.01),8.2));
    keep OUT1-OUT5;
  run ;
%mend;
%bin(AVALC1,wk01);
%bin(AVALC2,wk02);
%bin(AVALC3,wk03);

/* Response-rate summary that T14.2.1.1 would write to the template:
   N, responders, rate %, and exact lower/upper 95% confidence limits.  */
data resp_rate;
  length endpoint $24;
  set wk01(in=a) wk02(in=b) wk03(in=c);
  if a then endpoint="CR + CRi (best response)";
  else if b then endpoint="CR";
  else if c then endpoint="CRi";
run;

proc print data=resp_rate noobs label;
  label OUT1="N" OUT2="Responders" OUT3="Rate pct";
  var endpoint OUT1 OUT2 OUT3;
  title "T14.2.1.1 - Complete Response Rate (CR / CRi, PPS)";
run;
