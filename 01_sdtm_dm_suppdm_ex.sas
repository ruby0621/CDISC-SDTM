proc printto log="C:\Users\楊淳茹\OneDrive\桌面\Resume\Linkedin 專案\CDISC\Log\01_sdtm_dm_suppdm_ex.txt" new;
run;
%include

/*******************************************************************************
* Program Name : 01_sdtm_dm_suppdm_ex.sas
* Purpose      : Map raw demographic data to CDISC SDTM DM, SUPPDM, and EX domains
* Author       : Chun-Ju (Ruby) Yang
* Date         : 2026-12-18
* Input        : ct.demographic, ct.dosing (synthetic mock dataset)
* Output       : SDTM.DM, SDTM.SUPPDM, SDTM.EX
*******************************************************************************/

libname CT "C:\Users\楊淳茹\OneDrive\桌面\Coursera\SAS clinical trial programmer\Part 2\CT_RawData";
libname SDTM "C:\Users\楊淳茹\OneDrive\桌面\Resume\Linkedin 專案\CDISC\SDTM";
libname QC "C:\Users\楊淳茹\OneDrive\桌面\Coursera\SAS clinical trial programmer\Practice\SDTM";

%let file=C:\Users\楊淳茹\OneDrive\桌面\Resume\Linkedin 專案\CDISC\SDTM_variables.xlsx;
%let sheet=VARIABLE_METADATA;
%let datatype=xlsx;

/*SDTM: empty dataset*/
%macro make_empty_dataset(dataset);

    proc import datafile="&file" out=_temp dbms=&datatype replace;
    sheet="&sheet";
    run;

    proc sort data=_temp;
	where domain = "&dataset";
    by varnum;	  
    run;

    %global &dataset.allvariables;/*list of variables*/
    data _null_;
    set _temp nobs=nobs end=eof;/*nobs: number of variables; eof: last row -> eof=1*/

     if _n_=1 then
        call symput("vars", compress(put(nobs,3.)));
        call symputx('var'    || compress(put(_n_, 3.)), variable);
        call symputx('label'  || compress(put(_n_, 3.)), label);
        call symputx('length' || compress(put(_n_, 3.)), put(length, 3.));

        if upcase(type) in ("INTEGER", "FLOAT") then call symputx('type' || compress(put(_n_, 3.)), "");
        else if upcase(type) in ("TEXT", "DATE", "DATETIME", "TIME") then call symputx('type' || compress(put(_n_, 3.)), "$");
        else put "ERR" "OR: not using a valid ODM type.  " type=;

        length allvariables $ 32767;	 
        retain allvariables;		
        allvariables = compress(allvariables) || "|" || left(variable); 
        if eof then call symputx(upcase(compress("&dataset" || 'ALLVARIABLES')),  left(trim(translate(allvariables," ","|"))));
    run;
     
    data EMPTY_&dataset;
        %do i=1 %to &vars;           
           attrib &&var&i label="&&label&i"  %if "&&length&i" ne "" %then length=&&type&i.&&length&i... ;
           ;
           %if &&type&i=$ %then retain &&var&i '';
           %else retain &&var&i .;
           ;
        %end;
        if 0;
    run;

%mend make_empty_dataset;

%make_empty_dataset(DM);%make_empty_dataset(SUPPDM);%make_empty_dataset(EX);

/*Raw data*/
ods pdf file="C:\Users\楊淳茹\OneDrive\桌面\Resume\Linkedin 專案\CDISC\raw_data_summary_demographic.pdf" style=sapphire;
proc contents data=ct.demographic varnum;
run;
ods pdf close;

ods pdf file="C:\Users\楊淳茹\OneDrive\桌面\Resume\Linkedin 專案\CDISC\raw_data_summary_dosing.pdf" style=sapphire;
proc contents data=ct.dosing varnum;
run;
ods pdf close;



/********************************************************************************************************************************************/

/* STUDYID, DOMAIN (RDOMAIN), SUBJID, SITEID, USUBJID*/
%macro id_domain(dataset, raw_data);
data &dataset._1;
length STUDYID $15 SUBJID $7 SITEID $7 USUBJID $25;
set &raw_data;
_note="&dataset";
STUDYID="XYZ123";

if _note="SUPPDM" then do;
	RDOMAIN="DM";
end;
else do;
	DOMAIN="&dataset";
end;

SUBJID=strip(put(subject, 7.));

if subject>=700 then SITEID="700";
else if 700>subject>=600 then SITEID="600";
else if 600>subject>=500 then SITEID="500";
else if 500>subject>=400 then SITEID="400";
else if 400>subject>=300 then SITEID="300";
else if 300>subject>=200 then SITEID="200";
else if 200>subject>=100 then SITEID="100";
else if missing(subject) then SITEID="NA";

USUBJID=cats(STUDYID, SITEID, SUBJID);
drop _note;
run;
%mend id_domain;

%id_domain(DM, ct.demographic);%id_domain(SUPPDM, ct.demographic);%id_domain(EX, ct.dosing);

/********************************************************SDTM: DM**************************************************************************************/
/*Format: SEX, RACE, ARM, ARMCD*/
proc format;
value sex 1="M" 2="F" .="U";
value race 1="White" 2="Black or African American" 3="Asian";
value arm 0="Placebo" 1="Analgezia HCL 30 mg";
value armcd 0="PLACEBO" 1="ALG123";
run;

proc sort data=ex_1 out=ex_sort_1;
by SUBJID;
run;

data ex_date_1;
set ex_sort_1;
by SUBJID;

if ^missing(startdt) then _date=put(startdt, yymmdd10.);
else if missing(startdt) and ^missing(startyy) and ^missing(startmm) and ^missing(startdd) then do;
	_date=input(catx("-", put(startyy, 4.), put(startmm, z2.), put(startdd, z2.)), yymmdd10.);
end;
else if missing(startdt) and ^missing(startyy) and ^missing(startmm) and missing(startdd) then do;
	_date=input(catx("-", put(startyy, 4.), put(startmm, z2.)), yymmdd10.);
end;
else if missing(startdt) and ^missing(startyy) and missing(startmm) and missing(startdd) then do;
	_date=input(put(startyy, 4.), yymmdd10.);
end;


if ^missing(enddt) then _date1=put(enddt, yymmdd10.);
else if missing(enddt) and ^missing(endyy) and ^missing(endmm) and ^missing(enddd) then do;
	_date1=catx("-", put(endyy, 4.),  put(endmm, z2.),  put(enddd, z2.));
end;
else if missing(enddt) and ^missing(endyy) and ^missing(endmm) and missing(enddd) then do;
	_date1=catx("-", put(endyy, 4.), put(endmm, z2.));
end;
else if missing(enddt) and ^missing(endyy) and missing(endmm) and missing(enddd) then do;
	_date1=put(endyy, 4.);
end;
run;

proc sql;
create table ex_date_2 as 
select SUBJID, min(_date) as startdose, max(_date1) as enddose
from ex_date_1
group by SUBJID;
quit;

proc sort data=dm_1 out=dm_sort_1;
by SUBJID;
run;

data dm_2;
merge dm_sort_1 (in=a) ex_date_2 (in=b);
by SUBJID;
if a;
run;

data dm_3 (keep=&DMallvariables);
set empty_dm dm_2 (rename= (race=_race));

RFSTDTC=put(randdt, yymmdd10.);

/*DM.RFENDTC: RFENDTC is the last date of dosing from the source dosing dataset*/
RFENDTC=enddose;

RFXSTDTC=startdose;
RFXENDTC=enddose;

RFICDTC=put(icdate, yymmdd10.);

RFPENDTC=put(lastdoc, yymmdd10.);
/*
DM.DTHDTC: DTHDTC is set to null as no subjects died
DM.DTHFL: DTHFL=' ' since no subjects died
*/
DTHDTC="";
DTHFL="";

BRTHDTC=put(dob, yymmdd10.);
/*
DM.AGE: integer value of ( RFSTDTC-BRTHDTC)/365.25
DM.AGEU: Hardcoded to YEARS
*/
if length(RFSTDTC)=10 then AGE=floor((input(RFSTDTC, yymmdd10.)-input(BRTHDTC, yymmdd10.))/365.25);
else AGE=floor(input(substr(RFSTDTC, 1, 4), yymmdd10.)-input(substr(BRTHDTC, 1, 4), yymmdd10.));
AGEU="YEARS";

SEX=put(gender, sex.);
RACE=put(_race, race.);
ARMCD=put(trt, armcd.);
ARM=put(trt, arm.);
ACTARMCD=put(trt, armcd.);
ACTARM=put(trt, arm.);
ARMNRS="";
ACTARMUD="";

/*DM.COUNTRY: Hardcoded to USA*/
COUNTRY="USA";
run;

data sdtm.dm;
set dm_3;
run;

/***********PROC COMPARE: DM************************/
proc sort data=sdtm.dm out=dm_base;
by STUDYID USUBJID;
run;

proc sort data=qc.dm out=dm_qc;
by STUDYID USUBJID;
run;

ods pdf file="C:\Users\楊淳茹\OneDrive\桌面\Resume\Linkedin 專案\CDISC\compare_dm.pdf" style=sapphire;
proc compare base=dm_base compare=dm_qc listall criterion=0.0001;
by STUDYID USUBJID;
id SUBJID;
run;
ods pdf close;

/********************************************************SDTM: SUPPDM**************************************************************************************/
data suppdm_2 (keep= &SUPPDMallvariables);
set empty_suppdm suppdm_1;
IDVAR="";
IDVARVAL="";
QORIG="CRF";

if ^missing(ORACE) then do;
	QNAM="ORACE";
	QLABEL="Other Race";
	QVAL=trim(orace);
	output;
end;

if ^missing(RANDDT) then do;
	QNAM="RANDDTC";
	QLABEL="Randomization Date";
	QVAL=put(randdt, yymmdd10.);
	output;
end;
run;

data sdtm.suppdm;
set suppdm_2;
run;


/***********************PROC COMPARE: SUPPDM*****************************/
proc sort data=sdtm.suppdm out=suppdm_base;
by USUBJID QNAM;
run;

proc sort data=qc.suppdm out=suppdm_qc;
by USUBJID QNAM;
run;

ods pdf file="C:\Users\楊淳茹\OneDrive\桌面\Resume\Linkedin 專案\CDISC\compare_suppdm.pdf" style=sapphire;
proc compare base=suppdm_base compare=suppdm_qc listall criterion=0.0001;
by USUBJID QNAM;
id USUBJID;
run;
ods pdf close;

/********************************************************SDTM: EX**************************************************************************************/
data ex_2;
length EXSEQ 8 EXDOSU $40 EXDOSFRM $80 EPOCH $40;
set ex_sort_1;

/*EX.EXSEQ: Unique sequence based on sort order of studyid usubjid extrt exstdtc*/
if first.SUBJID then EXSEQ=0;
EXSEQ+1;

/*
EX.EXDOSU: Hardcoded to mg
EX.EXDOSFRM: Hardcoded to TABLET, COATED
EX.EPOCH: Hardcoded to TREATMENT
*/
EXDOSU="mg";
EXDOSFRM="TABLET, COATED";
EPOCH="TREATMENT";

if ^missing(startdt) then EXSTDTC=put(startdt, yymmdd10.);
else if missing(startdt) and ^missing(startyy) and ^missing(startmm) and ^missing(startdd) then EXSTDTC=catx("-", put(startyy, 4.), put(startmm, z2.), put(startdd, z2.));
else if missing(startdt) and ^missing(startyy) and ^missing(startmm) and missing(startdd) then EXSTDTC=catx("-", put(startyy, 4.), put(startmm, z2.));
else if missing(startdt) and ^missing(startyy) and missing(startmm) and missing(startdd) then EXSTDTC=put(startyy, 4.);
else EXSTDTC="";

if ^missing(enddt) then EXENDTC=put(enddt, yymmdd10.);
else if missing(enddt) and ^missing(endyy) and ^missing(endmm) and ^missing(enddd) then EXENDTC=catx("-", put(endyy, 4.), put(endmm, z2.), put(enddd, z2.));
else if missing(enddt) and ^missing(endyy) and ^missing(endmm) and missing(enddd) then EXENDTC=catx("-", put(endyy, 4.), put(endmm, z2.));
else if missing(enddt) and ^missing(endyy) and missing(endmm) and missing(enddd) then EXENDTC=put(endyy, 4.);
else EXENDTC="";
run;

proc sql;
create table ex_3 as 
select a.*, b.RFSTDTC, b.ACTARM, 
	case when length(EXSTDTC)=10 then input(a.EXSTDTC, yymmdd10.)-input(b.RFSTDTC, yymmdd10.)+1 end as EXSTDY,
	case when length(EXENDTC)=10 then input(a.EXENDTC, yymmdd10.)-input(b.RFSTDTC, yymmdd10.)+1 end as EXENDY
from ex_2 as a left join sdtm_dm as b on a.USUBJID=b.USUBJID;
quit;

data ex_4 (keep= &EXallvariables);
set empty_ex ex_3;
/*EX.EXTRT: All subjects were dosed with what they were randomized to, so EXTRT=DM.ACTARM(only treatment name)*/
if trim(ACTARM)="Analgezia HCL 30 mg" then do;
	EXTRT="Analgezia HCL";
	EXDOSE=dailydose*30;
end;
else do;
	EXTRT="PLACEBO";
	EXDOSE=dailydose*0;
end;
run;

data sdtm.ex;
set ex_4;
run;

/*******************PROC COMPARE: EX***************************************************/
/*EX*/
proc sort data=sdtm.ex out=ex_base;
by USUBJID EXSEQ;
run;

proc sort data=qc.ex out=ex_qc;
by USUBJID EXSEQ;
run;

ods pdf file="C:\Users\楊淳茹\OneDrive\桌面\Resume\Linkedin 專案\CDISC\compare_ex.pdf" style=sapphire;
proc compare base=ex_base compare=ex_qc listall criterion=0.0001;
by USUBJID EXSEQ;
id  USUBJID EXSEQ;
run;
ods pdf close;

;
proc printto log=unclear;
run;
