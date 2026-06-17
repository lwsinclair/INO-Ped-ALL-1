**********************************************************************;
* Adapted from program/INO-Ped-ALL-1_CC_Table1.sas                   *
* (INO-Ped-ALL-1, NHO Nagoya Medical Center & NPO-OSCR, MIT).        *
*                                                                    *
* Case-review listing of early withdrawals. The selection logic is   *
* kept verbatim: from the disposition dataset, keep the WITHDRAW      *
* records whose outcome is not COMPLETED, and flag them (DOSLV=1).    *
* Only the LIBNAME/%INCLUDE, the Excel template open and the DDE      *
* write-out were removed: libraw.adds is supplied by autoexec.sas as  *
* work.adds, and the selected listing is printed with the same        *
* columns CC Table 1 sends to the workbook.                          *
**********************************************************************;

/*** Input ***/
data  wk00;
  set  work.adds;
  if  PARAMCD="WITHDRAW" and AVALC^="COMPLETED";
  DOSLV=1;
run ;

proc sql noprint;
   select count(*) into:obs from wk00;
quit;
%put ************** withdrawals listed = &obs;

proc print data=wk00 noobs label;
  label SUBJID="Subject" DOSLV="Discontinued"
        SITENM="Site" SEX="Sex" AGE="Age"
        ASTDT="Disposition date" ASTDY="Study day"
        AVALC="Reason";
  var SUBJID DOSLV SITENM SEX AGE ASTDT ASTDY AVALC;
  title "CC Table 1 - Subjects who discontinued before completion";
run;
