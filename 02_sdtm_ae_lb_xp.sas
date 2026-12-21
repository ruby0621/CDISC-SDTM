proc printto log="C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\Log\02_sdtm_ae_lb_xp.txt" new;
run;
%include;
/*******************************************************************************
* Program Name : 02_sdtm_ae_lb_xp.sas
* Purpose      : Map raw demographic data to CDISC SDTM AE, LB,  and XP domains
* Author       : Chun-Ju (Ruby) Yang
* Date         : 2026-12-18
* Input        : ct.labs, ct.pain (synthetic mock dataset)
* Output       : SDTM.AE, SDTM.LB, SDTM.XP
*******************************************************************************/

libname CT "C:\Users\法睧\OneDrive\\Coursera\SAS clinical trial programmer\Part 2\CT_RawData";
libname SDTM "C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\SDTM";
libname QC "C:\Users\法睧\OneDrive\\Coursera\SAS clinical trial programmer\Practice\SDTM";

%let file=C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\SDTM_variables.xlsx;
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

%make_empty_dataset(AE);%make_empty_dataset(LB);%make_empty_dataset(XP);

/*Raw data*/
ods pdf file="C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\raw_data_summary_adverse.pdf" style=sapphire;
proc contents data=ct.adverse varnum;
run;
ods pdf close;

ods pdf file="C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\raw_data_summary_labs.pdf" style=sapphire;
proc contents data=ct.labs varnum;
run;
ods pdf close;

ods pdf file="C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\raw_data_summary_pain.pdf" style=sapphire;
proc contents data=ct.pain varnum;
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

%id_domain(AE, ct.adverse);%id_domain(LB, ct.labs);%id_domain(XP, ct.pain);

/********************************************************SDTM: LB**************************************************************************************/
proc sort data=ae_1 out=ae_sort_1;
by SUBJID;
run;

proc format;
value aesev 1="MILD" 2="MODERATE" 3="SEVERE";
value aeaction 1="DRUG INTERRUPTED" 2="DOSE REDUCED" 3="DOSE INCREASED" 4="DOSE NOT CHANGED" 5="UNKNOWN";
value aerel 1="NOT RELATED" 2="POSSIBLY RELATED" 3="PROBABLY RELATED";
run;

data ae_2;
set ae_sort_1 (rename= (aesev=_aesev aerel=_aerel));
by SUBJID;

if first.SUBJID then AESEQ=0;
AESEQ+1;

AETERM=trim(aetext);
AELLT=trim(llterm);
AELLTCD=input(lltcode, best.);
AEDECOD=trim(prefterm);
AEPTCD=input(ptcode, best.);
AEHLT=trim(hlterm);
AEHLTCD=input(hltcode, best.);
AEHLGT=trim(hlgterm);
AEHLGTCD=input(hlgtcod, best.);
AEBODSYS=trim(bodysys);
AEBDSYCD=input(soccode, best.);
AESOC=trim(bodysys);
AESOCCD=input(soccode, best.);

AESEV=put(_aesev, aesev.);
AESER=trim(serious);
AEACN=put(aeaction, aeaction.);
AEREL=put(_aerel, aerel.);

if AESER="Y" then AESLIFE="Y";
else AESLIFE="N";

if ^missing(aestart) then AESTDTC=put(aestart, yymmdd10.);
else AESTDTC=" ";

if ^missing(aeend) then AEENDTC=put(aeend, yymmdd10.);
else AEENDTC=" " ;
run;

/*RFSTDTC*/
proc sql;
create table ae_3 as
select a.*, b.RFSTDTC
from work.ae_2 as a left join sdtm.dm as b
on a.USUBJID=b.USUBJID
order by SUBJID;
quit;

/*EPOCH AESTDY AEENDY*/
data ae_4 (keep= &AEallvariables);
set empty_ae ae_3;

if ^missing(AESTDTC) and AESTDTC < RFSTDTC then EPOCH="SCREENING";
else EPOCH="TREATMENT";

if ^missing(AESTDTC) and AESTDTC < RFSTDTC then AESTDY=input(AESTDTC, yymmdd10.)-input(RFSTDTC, yymmdd10.);
else if ^missing(AESTDTC) then AESTDY=input(AESTDTC, yymmdd10.)-input(RFSTDTC, yymmdd10.)+1;
else AESTDY=" ";

if ^missing(AEENDTC) and AEENDTC < RFSTDTC then AEENDY=input(AEENDTC, yymmdd10.)-input(RFSTDTC, yymmdd10.);
else if ^missing(AEENDTC) then AEENDY=input(AEENDTC, yymmdd10.)-input(RFSTDTC, yymmdd10.)+1;
else AEENDY=" ";
run;

data sdtm.ae;
set work.ae_4;
run;

/************PROC COMPARE: AE*********************************************************/
proc sort data=sdtm.ae out=ae_base;
by USUBJID AESEQ;
run;

proc sort data=qc.ae out=ae_qc;
by USUBJID AESEQ;
run;

ods pdf file="C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\compare_ae.pdf" style=sapphire;
proc compare base=ae_base compare=ae_qc listall criterion=0.0001;
by USUBJID AESEQ;
id USUBJID;
run;
ods pdf close;


/********************************************************SDTM: LB**************************************************************************************/
proc sort data=lb_1 out=lb_sort_1;
by SUBJID;
run;

proc format;
value visit 0="Baseline" 1="Month 3" 2="Month 6";
run;

data lb_2;
length LBTESTCD $8 LBTESTCD $8 LBTEST $40 LBCAT $40 LBNRIND $20;
set lb_sort_1;

if trim(labtest)="ALBUMIN" then do;
	LBTESTCD="ALB";
	LBTEST="Albumin; Microalbumin";
end;
else if trim(labtest)="ALK. PHOS." then do;
	LBTESTCD="ALP";
	LBTEST="Alkaline Phosphatase";
end;
else if trim(labtest)="ALT (SGPT) " then do;
	LBTESTCD="ALT";
	LBTEST="Alanine Aminotransferase; SGPT";
end;
else if trim(labtest)="AST (SGOT)" then do;
	LBTESTCD="AST";
	LBTEST="Aspartate Aminotransferase; SGOT";
end;
else if trim(labtest)="DIRECT BILI" then do;
	LBTESTCD="BILDIR";
	LBTEST="Direct Bilirubin";
end;
else if trim(labtest)="TOTAL BILI" then do;
	LBTESTCD="BILI";
	LBTEST="Bilirubin; Total Bilirubin";
end;
else if trim(labtest)="GGTP" then do;
	LBTESTCD="GGT";
	LBTEST="Gamma Glutamyl Transferase";
end;
else if trim(labtest)="HEMATOCRIT" then do;
	LBTESTCD="HCT";
	LBTEST="Hematocrit";
end;
else if trim(labtest)="HEMOGLOBIN" then do;
	LBTESTCD="HGB";
	LBTEST="Hemoglobin";
end;
else if trim(labtest)="TOTAL PROT" then do;
	LBTESTCD="PROT";
	LBTEST="Protein";
end;
else if trim(labtest)="GLUCOSE" then do;
	LBTESTCD="GLUC";
	LBTEST="Glucose";
end;

LBCAT=trim(labcat);

LBORRES=put(nresult, best.);
LBORRESU=trim(colunits);
LBORNRLO=put(lownorm, best.);
LBORNRHI=put(highnorm, best.);
LBSTRESC=put(nresult, best.);
LBSTRESN = nresult;
LBSTRESU = colunits;
LBSTNRLO = lownorm;
LBSTNRHI = highnorm;

if lbtestcd = 'GLUC' and lbcat = 'URINALYSIS' and lborres = 'POSITIVE' then LBNRIND = 'HIGH';
else if lbtestcd = 'GLUC' and lbcat = 'URINALYSIS' and lborres = 'NEGATIVE' then LBNRIND = 'NORMAL';
else if lbstnrlo ne . and lbstresn ne . and round(lbstresn,.0000001) < round(lbstnrlo,.0000001) then LBNRIND = 'LOW';
else if lbstnrhi ne . and lbstresn ne . and round(lbstresn,.0000001) > round(lbstnrhi,.0000001) then LBNRIND = 'HIGH';
else if lbstnrhi ne . and lbstresn ne . then LBNRIND = 'NORMAL';

LBLOBXFL="";

if month=0 then LBBLFL="Y";

VISITNUM=month;
VISIT=put(month, visit.);

if ^missing(labdate) then LBDTC=put(labdate, yymmdd10.);
else LBDTC="";
run;

proc sql;
create table lb_3 as 
select a.*, b.RFSTDTC 
from work.lb_2 as a left join sdtm.dm as b
on a.USUBJID=b.USUBJID;
quit;

proc sort data=lb_3 out=lb_3_sort;
by studyid usubjid lbcat lbtestcd visitnum;
run;

/*EPOCH LBDY*/
data lb_4 (keep= &LBallvariables);
set empty_lb lb_3_sort;
by studyid usubjid lbcat lbtestcd;

if first.lbtestcd then LBSEQ=0;
LBSEQ+1;

if ^missing(LBDTC) and LBDTC < RFSTDTC then do;
	EPOCH="SCREENING";
	LBDY=input(LBDTC, yymmdd10.)-input(RFSTDTC, yymmdd10.);
end;
else if ^missing(LBDTC) then do;
	EPOCH="TREATMENT";
	LBDY=input(LBDTC, yymmdd10.)-input(RFSTDTC, yymmdd10.)+1;
end;
else do;
	EPOCH="";
	LBDY="";
end;
run;

data sdtm.lb;
set work.lb_4;
run;


/************PROC COMPARE: LB*********************************************************/
proc sort data=sdtm.lb out=lb_base;
by USUBJID LBSEQ LBCAT;
run;

proc sort data=qc.lb out=lb_qc;
by USUBJID LBSEQ LBCAT;
run;

ods pdf file="C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\compare_lb.pdf" style=sapphire;
proc compare base=lb_base compare=lb_qc listall criterion=0.0001;
by USUBJID LBSEQ LBCAT;
id USUBJID LBSEQ LBCAT;
run;
ods pdf close;

/********************************************************SDTM: XP**************************************************************************************/
data xp_2;
set xp_1;

array date[3] randomizedt month3dt month6dt;
array score[3] painbase pain3mo pain6mo;

do i=1 to 3;
	visitnum=i-1;
	_date=put(date[i], yymmdd10.);
	_score=score[i];
	output;
end;
drop i;
run;

proc format;
value pain 0="None" 1="Mild" 2="Moderate" 3="Severe";
value visit 0="Baseline" 1="Month 3" 2="Month 6";
run;

data xp_3;
set xp_2;

XPTESTCD="XPAIN";
XPTEST="Pain Score";
XPORRES=put(_score, best.);
XPSTRESC=put(_score, pain.);
XPSTRESN=_score;

VISIT=put(visitnum, visit.);

if visitnum=0 then XPBLFL="Y";

XPDTC=_date;
run;

proc sql;
create table xp_4 as
select a.*, b.RFSTDTC
from work.xp_3 as a left join sdtm.dm as b
on a.USUBJID=b.USUBJID;
quit;

/*XPSEQ(studyid usubjid xptestcd visitnum) EPOCH XPDY*/
proc sort data=xp_4 out=xp_4_sort;
by studyid usubjid xptestcd visitnum;
run;

data xp_5 (keep= &XPallvariables);
set empty_xp xp_4_sort;
by studyid usubjid xptestcd;

if first.xptestcd then XPSEQ=0;
XPSEQ+1;

if ^missing(xpdtc) and xpdtc < RFSTDTC then do;
	EPOCH="SCREENING";
	XPDY=input(xpdtc, yymmdd10.)-input(RFSTDTC, yymmdd10.);
end;
else if ^missing(xpdtc) then do;
	EPOCH="TREATMENT";
	XPDY=input(xpdtc, yymmdd10.)-input(RFSTDTC, yymmdd10.)+1;
end;
else  do;
	EPOCH="";
	XPDY="";
end;
run;

data sdtm.xp;
set work.xp_5;
run;


/************PROC COMPARE: XP*********************************************************/
proc sort data=sdtm.xp out=xp_base;
by USUBJID XPSEQ;
run;

proc sort data=qc.xp out=xp_qc;
by USUBJID XPSEQ;
run;

ods pdf file="C:\Users\法睧\OneDrive\\Resume\Linkedin 盡\CDISC\compare_xp.pdf" style=sapphire;
proc compare base=xp_base compare=xp_qc listall criterion=0.0001;
by USUBJID XPSEQ;
id USUBJID XPSEQ;
run;
ods pdf close;

proc printto log=unclear;
run;
