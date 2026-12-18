# CDISC-SDTM

## Overview
This repository demonstrates end-to-end **CDISC SDTM** domain mapping workflows in **SAS**, focusing on Demographics (`DM`), Supplemental Qualifiers for Demographics (`SUPPDM`), and Exposure (`EX`). Built to showcase clean, reproducible clinical programming logic aligned with regulatory data standards.

## Repository Structure
* `programs/`
  * [`01_sdtm_dm_suppdm_ex.sas`](./01_sdtm_dm_suppdm_ex.sas): Maps raw demographic data into CDISC-compliant `DM`, `SUPPDM`, and `EX` domains.
* `logs/`
  * [`01_sdtm_dm_suppdm_ex.txt`](./01_sdtm_dm_suppdm_ex.txt): Logs of file  `01_sdtm_dm_suppdm_ex.sas`.
* `outputs/`
  * [`raw_data_summary_demographic.pdf`](./raw_data_summary_demographic.pdf): Summary of raw data from file `demographic`.
  * [`raw_data_summary_dosing.pdf`](./raw_data_summary_dosing.pdf): Summary of raw data from file `dosing`.
  * [`compare_dm.pdf`](./compare_dm.pdf): proc compare report for `DM` domain.
  * [`compare_suppdm.pdf`](./compare_suppdm.pdf): proc compare report for `SUPPDM` domain.
  * [`compare_ex.pdf`](./compare_ex.pdf): proc compare report for `EX` domain.

## Key Technical Highlights
* **Standardization & Controlled Terminology:** Generated standardized `USUBJID`, uppercased categorical variables, and enforced strict variable lengths, labels, and ordering using `ATTRIB` statements.
* **ISO 8601 & Study Day Calculations:** Converted raw date strings into ISO 8601 format (`--DTC`) and derived reference dates (`RFSTDTC`, `RFENDTC`) and study days (`--DY`, excluding Day 0).
* **Supplemental Qualifiers (`SUPPDM`):** Separated non-standard protocol-specific variables into `SUPPDM` with proper parent-child traceability (`RDOMAIN`, `USUBJID`, `QNAM`, `QLABEL`, `QVAL`).
* **Exposure Mapping (`EX`):** Processed dosing dates, amounts, units, and route/frequency attributes into structured exposure records.

## Environment & Author
* **Software:** SAS 9.4 / SAS OnDemand for Academics
* **Author:** Chun-Ju (Ruby) Yang
* **Credentials:** SAS Certified Advanced Programmer | SAS Certified Clinical Trials Programmer (Candidate, Jan 2027)
* **LinkedIn:** https://www.linkedin.com/in/chunju-yang-640873253/
