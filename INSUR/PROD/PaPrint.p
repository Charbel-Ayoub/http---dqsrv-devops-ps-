/*   File: insur\prod\PAPrint.p
  Purpose: PA Template Products Policy Printing
*/
DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
DEF INPUT PARAMETER cGenCond    AS CHAR NO-UNDO.
DEF INPUT PARAMETER cDocType    AS CHAR NO-UNDO.
DEF INPUT PARAMETER iSubSerNo   AS INT  NO-UNDO.
DEF INPUT PARAMETER iPageWidth  AS INT  NO-UNDO.

/* DISABLED CODE ********************************/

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

DEF VAR i               AS INT      NO-UNDO.
DEF VAR CRLF            AS CHAR     NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LI_Work         AS INT      NO-UNDO.
DEF VAR LD_Work         AS DEC      NO-UNDO.
DEF VAR LL_Work         AS LOG      NO-UNDO.
DEF VAR LC_CurDesc      AS CHAR     NO-UNDO.
DEF VAR LC_TotalDesc    AS CHAR     NO-UNDO.

/* PRODUCT SPECIFIC CODE STARTS HERE */

/********************* */

RUN lib\GetCYDes.p (POLCOM.Cur_Code + POLCOM.Lang, no, OUTPUT LC_Work). 
ASSIGN LC_CurDesc = ENTRY(2,LC_Work).

FIND FIRST SMAPA WHERE SMAPA.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
IF AVAILABLE SMAPA THEN DO:
   CASE POLCOM.Lang:
      WHEN "0" THEN DO:
           RUN lib\DecToWrd.p (ABSOLUTE(SMAPA.SumInsured), OUTPUT LC_Work).
       END.
      WHEN "1" THEN DO:
           RUN lib\DecTFWrd.p (ABSOLUTE(SMAPA.SumInsured), OUTPUT LC_Work).
       END.
      WHEN "2" THEN DO:
           RUN lib\DecTaWrd.p (ABSOLUTE(SMAPA.SumInsured), OUTPUT LC_Work).
           LC_WORK = REPLACE(LC_Work, "#", "").
       END.
   END CASE.
   assign LC_TotalDesc = lc_work.
   RUN lib\GetFull.p ("_PRINTING","Only",POLCOM.Lang, no, OUTPUT LC_Work).
   ASSIGN LC_TotalDesc = LC_Work + " " + LC_TotalDesc + " " + LC_CurDesc + (IF POLCOM.Lang = "2" THEN " " ELSE ".").
   RUN CreateDocDet ("S0000", "PA", 1,
                      LC_TotalDesc, "", "", "", "","").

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
