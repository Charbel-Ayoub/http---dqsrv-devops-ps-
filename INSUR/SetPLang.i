/*   File: insur\SetPLang.i
  Purpose: Set Policy Printing Constants based on Policy Language
*/
  
  RUN lib\GetFull.p ("_PRINTING","DedPerClaim",     POLCOM.Lang, no, OUTPUT LC_DedPerClaim).
  RUN lib\GetFull.p ("_PRINTING","DedEEClaim",      POLCOM.Lang, no, OUTPUT LC_DedEEClaim).
  RUN lib\GetFull.p ("_PRINTING","DedofSumInsured", POLCOM.Lang, no, OUTPUT LC_DedofSumInsured).
  RUN lib\GetFull.p ("_PRINTING","DedWithMinimum",  POLCOM.Lang, no, OUTPUT LC_DedWithMinimum).
  RUN lib\GetFull.p ("_PRINTING","DedMinPerClaim",  POLCOM.Lang, no, OUTPUT LC_DedMinPerClaim).
  RUN lib\GetFull.p ("_PRINTING","DedWithDeductOn", POLCOM.Lang, no, OUTPUT LC_DedWithDeductOn).
  RUN lib\GetFull.p ("_PRINTING","AddressHdr",      POLCOM.Lang, no, OUTPUT LC_AddressHdr).
  RUN lib\GetFull.p ("_PRINTING","PlotNo",          POLCOM.Lang, no, OUTPUT LC_PlotNo).
  RUN lib\GetFull.p ("_PRINTING","HSubjectAssured", POLCOM.Lang, no, OUTPUT LC_HSubjectAssured).
  RUN lib\GetFull.p ("_PRINTING","HCoverages",      POLCOM.Lang, no, OUTPUT LC_HCoverages).
  RUN lib\GetFull.p ("_PRINTING","HAsPerGenCond",   POLCOM.Lang, no, OUTPUT LC_HAsPerGenCond).
  RUN lib\GetFull.p ("_PRINTING","HTotalSumAtRisk", POLCOM.Lang, no, OUTPUT LC_HTotalSumAtRisk).
  RUN lib\GetFull.p ("_PRINTING","HGlobalSumAtRisk",POLCOM.Lang, no, OUTPUT LC_HGlobalSumAtRisk).
  CASE POLCOM.Lang:
     WHEN "2"  THEN ASSIGN LC_DedPerClaim     = LC_DedPerClaim + " "
                           LC_DedEEClaim      = " " + LC_DedEEClaim
                           LC_DedofSumInsured = " " + LC_DedofSumInsured
                           LC_DedWithMinimum  = LC_DedWithMinimum + " "
                           LC_DedMinPerClaim  = LC_DedMinPerClaim + " "
                           LC_DedwithDeductOn = " " + LC_DedwithDeductOn
                           LC_PlotNo          = LC_PlotNo + " ".
     OTHERWISE      ASSIGN LC_DedPerClaim     = LC_DedPerClaim + " "
                           LC_DedEEClaim      = " " + LC_DedEEClaim
                           LC_DedofSumInsured = " " + LC_DedofSumInsured
                           LC_DedWithMinimum  = LC_DedWithMinimum + " "
                           LC_DedMinPerClaim  = LC_DedMinPerClaim + " "
                           LC_DedwithDeductOn = " " + LC_DedwithDeductOn
                           LC_PlotNo          = LC_PlotNo + " ".
  END CASE.   
