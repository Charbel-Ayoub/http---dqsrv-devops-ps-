/*   File: insur\prod\MedicPrint.p
  Purpose: MEDIC Template Products Policy Printing
*/
DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
DEF INPUT PARAMETER cGenCond    AS CHAR NO-UNDO.
DEF INPUT PARAMETER cDocType    AS CHAR NO-UNDO.
DEF INPUT PARAMETER iSubSerNo   AS INT  NO-UNDO.
DEF INPUT PARAMETER iPageWidth  AS INT  NO-UNDO.

{incl\sysvar.i}
{incl\GetProg.i}

DEF SHARED TEMP-TABLE T-DOCDET  NO-UNDO LIKE DOCDET.

DEF VAR LC_HSubjectAssured  AS CHAR     NO-UNDO.  /* "I  - SUBJECT ASSURED:" */
DEF VAR LC_HInsuredPersons  AS CHAR     NO-UNDO.  /* "I  - INSURED PERSONS:" */
DEF VAR LC_HCoverages       AS CHAR     NO-UNDO.  /* "II - COVERAGES:" */
DEF VAR LC_HInPatient       AS CHAR     NO-UNDO.  /* "IN-PATIENT COVERAGE:" */
DEF VAR LC_HOutPatient      AS CHAR     NO-UNDO.  /* "OUT-PATIENT COVERAGE:" */
DEF VAR LC_HAccident        AS CHAR     NO-UNDO.  /* "ACCIDENT COVERAGE:" */
DEF VAR LC_HWorkAccident    AS CHAR     NO-UNDO.  /* "WORK ACCIDENT COVERAGE:" */
DEF VAR LC_HIPClass         AS CHAR     NO-UNDO.  /* "- IN-PATIENT CLASS:" */
DEF VAR LC_HOPlanDesc       AS CHAR     NO-UNDO.  /* "- OUT-PATIENT PLAN:" */
DEF VAR LC_HCoverCY         AS CHAR     NO-UNDO.  /* "COVERAGES CURRENCY:" */

DEF VAR LC_Section          AS CHAR     NO-UNDO.
DEF VAR LC_InsName          AS CHAR     NO-UNDO.
DEF VAR LC_Relation         AS CHAR     NO-UNDO.
DEF VAR LC_CNSSDesc         AS CHAR     NO-UNDO.
DEF VAR LC_Gender           AS CHAR     NO-UNDO.
DEF VAR LC_IPClassDesc      AS CHAR     NO-UNDO.
DEF VAR LC_IPlanDesc        AS CHAR     NO-UNDO.
DEF VAR LC_OPlanDesc        AS CHAR     NO-UNDO.
DEF VAR LI_Class            AS INT      NO-UNDO.
DEF VAR LC_Value            AS CHAR     NO-UNDO.
DEF VAR LC_PALimitation     AS CHAR     NO-UNDO.
DEF VAR LC_MainInsured      AS CHAR     NO-UNDO.

DEF VAR i               AS INT      NO-UNDO.
DEF VAR CRLF            AS CHAR     NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LI_Work         AS INT      NO-UNDO.
DEF VAR LD_Work         AS DEC      NO-UNDO.
DEF VAR LL_Work         AS LOG      NO-UNDO.
DEF VAR LI_OccupCode    AS INT      NO-UNDO.
DEF VAR LC_OccupDesc    AS CHAR     NO-UNDO.
DEF VAR LC_IPlan        AS CHAR     NO-UNDO.
DEF VAR LC_IClass       AS CHAR     NO-UNDO.
DEF VAR LC_OPlan        AS CHAR     NO-UNDO.
DEF VAR LC_OClass       AS CHAR     NO-UNDO.
DEF VAR LL_OPCover      AS LOG      NO-UNDO.
DEF VAR LL_PACover      AS LOG      NO-UNDO.
DEF VAR LL_WACover      AS LOG      NO-UNDO.

DEF VAR LC_IPPlan       AS CHAR     NO-UNDO.
DEF VAR LC_IPClass      AS CHAR     NO-UNDO.
DEF VAR LD_IPSI         AS DEC      NO-UNDO.
DEF VAR LC_IPDeduct     AS CHAR     NO-UNDO.
DEF VAR LC_IPLiab       AS CHAR     NO-UNDO.
DEF VAR LC_CNSS         AS CHAR     NO-UNDO.
DEF VAR LC_OPPlan       AS CHAR     NO-UNDO.
DEF VAR LC_OPClass      AS CHAR     NO-UNDO.
DEF VAR LD_OPSI         AS DEC      NO-UNDO.
DEF VAR LC_OPDeduct     AS CHAR     NO-UNDO.
DEF VAR LC_OPLiab       AS CHAR     NO-UNDO.
DEF VAR LD_PASI         AS DEC      NO-UNDO.
DEF VAR LC_WACC         AS CHAR     NO-UNDO.
DEF VAR LC_Parameters   AS CHAR     NO-UNDO.
DEF VAR LC_DOB          AS CHAR     NO-UNDO.
DEF VAR LI_NbrIns       AS INT      NO-UNDO.
DEF VAR LC_PlanCY       AS CHAR     NO-UNDO.
DEF VAR LC_CoverCY      AS CHAR     NO-UNDO.
DEF VAR LC_CoverCYShort AS CHAR     NO-UNDO.
DEF VAR LC_CoverCYDesc  AS CHAR     NO-UNDO.
DEF VAR LD_CYRate       AS DEC      NO-UNDO.
DEF VAR LD_OCYRate      AS DEC      NO-UNDO.
DEF VAR LD_Limit        AS DEC      NO-UNDO.
DEF VAR LC_Values       AS CHAR     NO-UNDO.

/* PRODUCT SPECIFIC CODE STARTS HERE */
RUN lib\GetFull.p ("_(_$MEDIC)" + PRODSTR.Product + "-" + STRING(PRODSTR.Str_no,"9999"),
                   "A01" + LC_OPlan, "0", no, OUTPUT LC_Parameters).
ASSIGN LC_PlanCY = ENTRY(2,LC_Parameters)
       LC_Values = "XC,LC,LP,LD,LL".
IF LC_PlanCY = POLCOM.Cur_Code THEN DO:
   LD_CYRate = 1.
END.
ELSE DO:
   RUN lib\GetCYRat.p ((IF cDocType = "00" THEN TODAY ELSE POLCOM.Issued), 
                       LC_PlanCY,
                       OUTPUT LD_CYRate).
   IF LC_PlanCY = "01" THEN
      LD_CYRate = 1 / LD_CYRate.
   ELSE DO:
      IF POLCOM.Cur_Code <> "01" THEN DO:
         RUN lib\GetCYRat.p ((IF cDocType = "00" THEN TODAY ELSE POLCOM.Issued), 
                              POLCOM.Cur_Code,
                              OUTPUT LD_OCYRate).
         LD_CYRate = LD_CYRate / LD_OCYRate.
      END.
   END.
END.
RUN lib\GetCYDes.p (POLCOM.Cur_Code + POLCOM.Lang, no, OUTPUT LC_Work).
ASSIGN LC_CoverCYDesc  = ENTRY(1,LC_Work)
       LC_CoverCYShort = ENTRY(2,LC_Work).
FIND FIRST MSMADEP WHERE MSMADEP.Product   = POLCOM.Product 
                     AND MSMADEP.Policy_No = POLCOM.Pol_SerNo
                     AND MSMADEP.Dep_No    = 0 NO-LOCK NO-ERROR.
  IF NOT AVAILABLE MSMADEP THEN RETURN "ERROR".
/*
MESSAGE "CoIns:"   MSMADEP.CoIns SKIP
        "OPCover:" MSMADEP.OP_Cover SKIP
        "PACover:" MSMADEP.PACover SKIP
        "WACover:" MSMADEP.WACover SKIP
        "OCClass:" MSMADEP.OCClass SKIP
        "OPCode:"  MSMADEP.OPCode  SKIP
        "IPCNSS:"  MSMADEP.IP_CNSS SKIP
        "DepName:" MSMADEP.DepName. */
ASSIGN LC_IPlan     = SUBSTR(MSMADEP.IP_Class,1,1)
       LC_IClass    = SUBSTR(MSMADEP.IP_Class,2,1)
       LC_OPlan     = SUBSTR(MSMADEP.OPCode,1,1)
       LC_OClass    = SUBSTR(MSMADEP.OPCode,2,1)
       LL_OPCover   = (MSMADEP.OP_Cover = "1") /* (MSMADEP.OCClass > "0") */
       LL_PACover   = MSMADEP.PACover
       LL_WACover   = MSMADEP.WACover.

IF MSMADEP.DepName <> "" THEN
   ASSIGN LI_OccupCode = INTEGER(ENTRY( 1, MSMADEP.DepName, "|"))
       LC_IPPlan    =         ENTRY( 2, MSMADEP.DepName, "|")
       LC_IPClass   =         ENTRY( 3, MSMADEP.DepName, "|")
       LD_IPSI      = DECIMAL(ENTRY( 4, MSMADEP.DepName, "|"))
       LC_IPDeduct  =         ENTRY( 5, MSMADEP.DepName, "|")
       LC_IPLiab    =         ENTRY( 6, MSMADEP.DepName, "|")
       LC_CNSS      =         ENTRY( 7, MSMADEP.DepName, "|")
       LC_OPPlan    =         ENTRY( 8, MSMADEP.DepName, "|")
       LC_OPClass   =         ENTRY( 9, MSMADEP.DepName, "|")
       LD_OPSI      = DECIMAL(ENTRY(10, MSMADEP.DepName, "|"))
       LC_OPDeduct  =         ENTRY(11, MSMADEP.DepName, "|")
       LC_OPLiab    =         ENTRY(12, MSMADEP.DepName, "|")
       LD_PASI      = DECIMAL(ENTRY(13, MSMADEP.DepName, "|"))
       LC_WACC      =         ENTRY(14, MSMADEP.DepName, "|").

ASSIGN CRLF      = CHR(13) + CHR(10)
       LC_Section = "S0000-A".

/* PRODUCT SPECIFIC DATA - Build Policy Data */
RUN lib\GetProf.p  (LI_OccupCode, no, OUTPUT LC_OccupDesc).
IF RETURN-VALUE = "ERROR" 
   THEN LC_OccupDesc = "".

RUN lib\GetFull.p ("_PRINTING","HInsuredPersons", POLCOM.Lang, no, OUTPUT LC_HInsuredPersons).
RUN CreateDocDet (LC_Section, "HDR", 0,
                  "I", LC_HInsuredPersons, "","","","").
LC_MainInsured = "".
FOR EACH MSMADEP WHERE MSMADEP.Product   = POLCOM.Product 
                   AND MSMADEP.Policy_No = POLCOM.Pol_SerNo
                   AND MSMADEP.Dep_No    >= 0 NO-LOCK:
    IF MSMADEP.PIN > 0 THEN DO:
       FIND PERSONS WHERE PERSONS.PIN = MSMADEP.PIN NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PERSONS THEN
          ASSIGN LC_InsName = "** Dependant PIN: " + TRIM(STRING(MSMADEP.PIN,">>>>>>>9")) + " Not Found!".
       ELSE
          ASSIGN LC_InsName = {incl\FullName.i}.
    END.
    ELSE DO:
       ASSIGN LC_InsName = ENTRY(1,MSMADEP.DepName,"|") + " " +
                           (ENTRY(2,MSMADEP.DepName,"|") + " ") +
                            ENTRY(3,MSMADEP.DepName,"|") + 
                           (IF ENTRY(4,MSMADEP.DepName,"|") <> "" 
                               THEN " (" + ENTRY(4,MSMADEP.DepName,"|") + ")" ELSE "").
    END.
    ASSIGN LI_NbrIns = LI_NbrIns + 1
           LC_DOB      = (IF MSMADEP.DOB_Day   > 0 THEN STRING(MSMADEP.DOB_Day,   "99/") ELSE "") +
                         (IF MSMADEP.DOB_Month > 0 THEN STRING(MSMADEP.DOB_Month, "99/") ELSE "") +
                         STRING(MSMADEP.DOB_Year, "9999").
    IF MSMADEP.DepRelation = "0" THEN LC_MainInsured = LC_InsName.
    RUN lib\GetFull.p ("_PRINTING","Relation-" + MSMADEP.DepRelation, POLCOM.Lang, no, OUTPUT LC_Relation).
    RUN lib\GetFull.p ("_PRINTING",String(MSMADEP.IP_CNSS,"With-CNSS/Without-CNSS"), POLCOM.Lang, no, OUTPUT LC_CNSSDesc).
    RUN lib\GetFull.p ("_PRINTING","Gender-" + MSMADEP.Gender, POLCOM.Lang, no, OUTPUT LC_Gender).
    RUN CreateDocDet (LC_Section, "INS", LI_NbrIns,
                      LC_InsName, LC_Gender, LC_Dob, LC_Relation, LC_CNSSDesc,"").
END.
ASSIGN LC_Section = "S0000-B"
       LI_Work    = 2.
RUN lib\GetFull.p ("_PRINTING","HCoverages", POLCOM.Lang, no, OUTPUT LC_HCoverages).
RUN CreateDocDet (LC_Section, "HDR", 0, "II", LC_HCoverages, "","","","").
RUN lib\GetFull.p ("_PRINTING","Coverages-Currency", POLCOM.Lang, no, OUTPUT LC_HCoverCY).
LC_Work = "Note: ".
IF POLCOM.Lang  = "2" THEN LC_Work = "." + LC_HCoverCY.
   ELSE LC_Work = lc_work + LC_HCoverCY + " " + LC_CoverCYDesc + ".".
RUN CreateDocDet (LC_Section, "TXT", 1, (lc_work /* by ck 13/10/2004 lc_work + LC_HCoverCY + " " + LC_CoverCYDesc + "."*/), "", "","","","").

/* IN-PATIENT COVERAGE: */
RUN lib\GetFull.p ("_PRINTING","IN-PATIENT", POLCOM.Lang, no, OUTPUT LC_HInPatient).
RUN CreateDocDet (LC_Section, "SUB", 1, (IF POLCOM.Lang = "2" THEN "Ç" ELSE "A"), LC_HInPatient, "","","","").
RUN lib\GetFull.p ("_PRINTING","IP-CLASS-HDR", POLCOM.Lang, no, OUTPUT LC_HIPClass).
RUN lib\GetFull.p ("_PRINTING","IP-CLASS-" + LC_IClass, POLCOM.Lang, no, OUTPUT LC_IPClassDesc).
RUN lib\GetFull.p ("_$MEDIC","B10-" + LC_IPlan, POLCOM.Lang, no, OUTPUT LC_IPlanDesc).
RUN CreateDocDet (LC_Section, "4C", LI_Work, ("- " + LC_HIPClass), LC_IPClassDesc, LC_IPlanDesc,"","","").

FOR EACH CODES WHERE CODES.Tbl_Name  =  "_MED-IDATA" 
                 AND CODES.Frn_Short <> "NoPrint" NO-LOCK,
    EACH PRODTRF WHERE PRODTRF.Product = "L-" + PRODSTR.Product
                   AND PRODTRF.Str_No  = PRODSTR.Str_No
                   AND PRODTRF.YValue  = CODES.Code 
                   AND PRODTRF.ZValue  = "I" + LC_IPlan NO-LOCK:
    LC_Work = CODES.Eng_Full.
    IF POLCOM.Lang = "1" 
       THEN LC_Work = CODES.Frn_Full.
       ELSE IF POLCOM.Lang = "2" THEN LC_Work = CODES.Arb_Full.
    ASSIGN LC_Work  = (IF POLCOM.Lang <> "2" then "- " else "  " ) + 
                      (IF LC_Work = "" THEN CODES.Eng_Full ELSE LC_Work) + 
                      (IF POLCOM.Lang <> "2" then ":" else " " )
           LI_Work  = LI_Work + 1
           LI_Class = INTEGER(LC_IClass)
           LD_Limit = ROUND(PRODTRF.XValue[LI_Class] *
                            (IF LOOKUP(CODES.Repl_With,LC_Values) > 0
                                THEN LD_CYRate ELSE 1), 0)
           LC_Value = TRIM(STRING(LD_Limit,">>>,>>>,>>>,>>9")) +
                      (IF POLCOM.Lang = "2" 
                          THEN " " 
                          ELSE (IF INDEX(LC_Work, "%") > 0 THEN "%" ELSE "")).

    RUN CreateDocDet (LC_Section, "4C", LI_Work, LC_Work, LC_Value,
                      (IF LOOKUP(CODES.Repl_With,LC_Values) > 0 THEN LC_CoverCYShort ELSE ""), 
                      "","","").
END.

/* OUT-PATIENT COVERAGE: */
IF LL_OPCover THEN DO:
   LI_Work = LI_Work + 1.
   RUN lib\GetFull.p ("_PRINTING","OUT-PATIENT", POLCOM.Lang, no, OUTPUT LC_HOutPatient).
   RUN CreateDocDet (LC_Section, "SUB", LI_Work, (IF POLCOM.Lang = "2" THEN "È" ELSE "B"), LC_HOutPatient, "","","","").
   RUN lib\GetFull.p ("_PRINTING","OP-PLAN-HDR", POLCOM.Lang, no, OUTPUT LC_HOPlanDesc).
   RUN lib\GetFull.p ("_$MEDIC","C01-" + LC_OPlan, POLCOM.Lang, no, OUTPUT LC_OPlanDesc).
   RUN CreateDocDet (LC_Section, "4C", LI_Work, ("- " + LC_HOPlanDesc), LC_OPlanDesc,"", "","","").

   FOR EACH CODES WHERE CODES.Tbl_Name = "_MED-ODATA"
                    AND CODES.Frn_Short <> "NoPrint" NO-LOCK,
       EACH PRODTRF WHERE PRODTRF.Product = "L-" + PRODSTR.Product
                      AND PRODTRF.Str_No  = PRODSTR.Str_No
                      AND PRODTRF.YValue  = CODES.Code 
                      AND PRODTRF.ZValue  = "O" + LC_OPlan NO-LOCK:
       LC_Work = CODES.Eng_Full.
       IF POLCOM.Lang = "1" 
          THEN LC_Work = CODES.Frn_Full.
          ELSE IF POLCOM.Lang = "2" THEN LC_Work = CODES.Arb_Full.
       ASSIGN LC_Work  = (IF POLCOM.Lang <> "2" then "- " else "  " ) + 
                      (IF LC_Work = "" THEN CODES.Eng_Full ELSE LC_Work) + 
                      (IF POLCOM.Lang <> "2" then ":" else " " )            
             LI_Work  = LI_Work + 1
             LI_Class = INTEGER(LC_OClass)
             LD_Limit = ROUND(PRODTRF.XValue[LI_Class] *
                              (IF LOOKUP(CODES.Repl_With,LC_Values) > 0 
                                  THEN LD_CYRate ELSE 1), 0)
             LC_Value = TRIM(STRING(LD_Limit,">>>,>>>,>>>,>>9")) +
                        (IF INDEX(LC_Work, "%") > 0 THEN "%" ELSE "").
       RUN CreateDocDet (LC_Section, "4C", LI_Work, LC_Work, LC_Value,
                         (IF LOOKUP(CODES.Repl_With,LC_Values) > 0 THEN LC_CoverCYShort ELSE ""),
                         "","","").
   END.
END.

/* ACCIDENT COVERAGE: */
IF LL_PACover AND 
   LC_MainInsured <> "" THEN DO:
   LI_Work = LI_Work + 1.
   RUN lib\GetFull.p ("_PRINTING","PERS-ACCIDENT", POLCOM.Lang, no, OUTPUT LC_HAccident).
   RUN CreateDocDet (LC_Section, "SUB", LI_Work, (IF LL_OPCover THEN "C" ELSE "B"), LC_HAccident, "","","","").
   ASSIGN LC_Work  = "- Accidental Death Sum Insured:"
          LI_Work  = LI_Work + 1
          LC_Value = TRIM(STRING(LD_PASI,">>>,>>>,>>>,>>9")).
   RUN CreateDocDet (LC_Section, "4C", LI_Work, LC_Work, LC_Value,
                     LC_CoverCYShort,
                     "","","").
   LI_Work = LI_Work + 1.
   RUN lib\GetFull.p ("_PRINTING","PA-LIMITATION", POLCOM.Lang, no, OUTPUT LC_PALimitation).
   ASSIGN LC_PALimitation = "- " + REPLACE(LC_PALimitation, "%MI%", LC_MainInsured).
   RUN CreateDocDet (LC_Section, "TXT", LI_Work, LC_PALimitation, "","","","","").
END.

/* WORK-ACCIDENT COVERAGE: */
IF LL_WACover AND 
   LC_MainInsured <> "" THEN DO:
   LI_Work = LI_Work + 1.
END.

RETURN "".


PROCEDURE CreateDocDet:
DEF INPUT  PARAMETER PC_Section  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_DetType  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_SeqNo    AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Field1   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field2   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field3   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field4   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field5   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field6   AS CHAR NO-UNDO.

   CREATE T-DOCDET.
   ASSIGN T-DOCDET.DocType     = cDocType
          T-DOCDET.Pol_SerNo   = POLCOM.Pol_SerNo
          T-DOCDET.Sub_SerNo   = iSubSerNo
          T-DOCDET.Det_Section = PC_Section
          T-DOCDET.Det_Seq     = PI_SeqNo
          T-DOCDET.Det_Type    = PC_DetType
          T-DOCDET.Det_Fld1    = PC_Field1
          T-DOCDET.Det_Fld2    = PC_Field2
          T-DOCDET.Det_Fld3    = PC_Field3
          T-DOCDET.Det_Fld4    = PC_Field4
          T-DOCDET.Det_Fld5    = PC_Field5
          T-DOCDET.Det_Fld6    = PC_Field6.
RETURN "".
END PROCEDURE.
