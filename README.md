# CDISC-SDTM

## Overview
This repository demonstrates end-to-end **CDISC SDTM** domain mapping workflows in **SAS**, covering Demographics (`DM`), Supplemental Qualifiers for Demographics (`SUPPDM`), Exposure (`EX`), Adverse Events (`AE`), Laboratory Test Results (`LB`), and a protocol-specific custom domain (`XP`). Built to showcase clean, reproducible clinical programming logic aligned with regulatory data standards.

Example: a double-blind, multi-center, placebo-controlled, randomized clinical trial for the treatment (Analgesia HCL 30 mg) of chronic pain.
* Randomized into 2 groups: Analgesia HCL 30 mg vs. placebo

## Repository Structure
* `programs/`
  * [`01_sdtm_dm_suppdm_ex.sas`](./01_sdtm_dm_suppdm_ex.sas): Maps raw data into CDISC-compliant `DM`, `SUPPDM`, and `EX` domains.
  * [`02_sdtm_ae_lb_xp.sas`](./02_sdtm_ae_lb_xp.sas): Maps raw data into CDISC-compliant `AE`, `LB`, and `XP` (pain) domains.
* `logs/`
  * [`01_sdtm_dm_suppdm_ex.txt`](./01_sdtm_dm_suppdm_ex.txt): Logs of file  `01_sdtm_dm_suppdm_ex.sas`.
  * [`02_sdtm_ae_lb_xp.txt`](./02_sdtm_ae_lb_xp.txt): Logs of file  `02_sdtm_ae_lb_xp.sas`.
* `outputs/`
  * [`raw_data_summary_demographic.pdf`](./raw_data_summary_demographic.pdf): Summary of raw data from file `demographic`.
  * [`raw_data_summary_dosing.pdf`](./raw_data_summary_dosing.pdf): Summary of raw data from file `dosing`.
  * [`raw_data_summary_adverse.pdf`](./raw_data_summary_adverse.pdf): Summary of raw data from file `adverse`.
  * [`raw_data_summary_labs.pdf`](./raw_data_summary_labs.pdf): Summary of raw data from file `labs`.
  * [`raw_data_summary_pain.pdf`](./raw_data_summary_pain.pdf): Summary of raw data from file `pain`.
  * [`compare_dm.pdf`](./compare_dm.pdf): proc compare report for `DM` domain.
  * [`compare_suppdm.pdf`](./compare_suppdm.pdf): proc compare report for `SUPPDM` domain.
  * [`compare_ex.pdf`](./compare_ex.pdf): proc compare report for `EX` domain.
  * [`compare_ae.pdf`](./compare_ae.pdf): proc compare report for `AE` domain.
  * [`compare_lb.pdf`](./compare_lb.pdf): proc compare report for `LB` domain.
  * [`compare_XP.pdf`](./compare_dm.pdf): proc compare report for `XP` domain.

## Key Technical Highlights
- **Standardization & Controlled Terminology:** Generated standardized `USUBJID`, uppercased categorical variables, and enforced strict variable lengths, labels, and ordering using `ATTRIB` statements.
- **ISO 8601 & Study Day Calculations:** Converted raw date strings into ISO 8601 format (`--DTC`) and derived reference dates (`RFSTDTC`, `RFENDTC`) and study days (`--DY`, excluding Day 0).
- **Supplemental Qualifiers (`SUPPDM`):** Separated non-standard protocol-specific variables into `SUPPDM` with proper parent-child traceability (`RDOMAIN`, `USUBJID`, `QNAM`, `QLABEL`, `QVAL`).
- **Exposure Mapping (`EX`):** Processed dosing dates, amounts, units, and route/frequency attributes into structured exposure records.
- **Adverse Events Mapping (`AE`):** Mapped raw adverse event records into standardized Events structure, including verbatim and dictionary-derived terms (`AETERM`, `AEDECOD`), severity/seriousness flags, causality, action taken, outcome, and start/end study days (`AESTDY`, `AEENDY`).
- **Laboratory Test Results (`LB`):** Standardized Findings-class lab data with original and standardized numeric/character results (`LBORRES`, `LBSTRESC`, `LBSTRESN`), units, reference ranges, and baseline/normal range indicators (`LBNRIND`).
- **Custom Domain (`XP`):** Designed and implemented a protocol-specific custom domain (`XP`) following CDISC SDTM IG conventions, maintaining consistent key identifiers (`STUDYID`, `DOMAIN`, `USUBJID`, `--SEQ`), variable metadata, and ISO 8601 timing variables.

## Environment & Author
* **Software:** SAS 9.4 / SAS OnDemand for Academics
* **Author:** Chun-Ju (Ruby) Yang
* **Credentials:** SAS Certified Advanced Programmer | SAS Certified Clinical Trials Programmer (Candidate, Jan 2027)
* **LinkedIn:** https://www.linkedin.com/in/chunju-yang-640873253/
