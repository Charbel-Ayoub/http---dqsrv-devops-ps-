/*   File: insur\prod\TLAPrint.p
  Purpose: Term Life Template Products Policy Printing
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

DEF VAR LC_Section          AS CHAR     NO-UNDO.
DEF VAR LC_InsName          AS CHAR     NO-UNDO.
DEF VAR LC_Gender           AS CHAR     NO-UNDO.

DEF VAR i               AS INT      NO-UNDO.
DEF VAR CRLF            AS CHAR     NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LI_Work         AS INT      NO-UNDO.
DEF VAR LD_Work         AS DEC      NO-UNDO.
DEF VAR LL_Work         AS LOG      NO-UNDO.

/* PRODUCT SPECIFIC CODE STARTS HERE */
DEF VAR LI_Lang         AS INT      NO-UNDO.
DEF VAR LC_WarSI        AS CHAR     NO-UNDO.
DEF VAR LC_AccSI        AS CHAR     NO-UNDO.
DEF VAR LC_PTDSI        AS CHAR     NO-UNDO.
DEF VAR LC_DeathCover   AS CHAR     NO-UNDO.
DEF VAR LC_Occup        AS CHAR     NO-UNDO.
DEF VAR LC_Payable      AS CHAR     NO-UNDO.
DEF VAR LI_PayFrq       AS INT      NO-UNDO.
DEF VAR LI_NbrMth       AS INT      NO-UNDO.
DEF VAR LD_LastPay      AS DATE     NO-UNDO.

FIND SMALIFE WHERE SMALIFE.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SMALIFE THEN RETURN "ERROR".

/* PRODUCT SPECIFIC DATA - Build Policy Data 
   InsDOB,PayTerm,PolTerm,Profession,DeathCover,DeathSI,PTDSI,AccCover,AccSI,AccPTDSI,
   WarCover,WarSI,WarPTDSI,WoPCover,Substandard */

RUN lib\GetProf.p  (SMALIFE.Prof_Code, no, OUTPUT LC_Occup).
IF RETURN-VALUE = "ERROR" 
   THEN LC_Occup = "".
   ELSE LC_Occup = ENTRY(1, LC_Occup).
ASSIGN LC_PTDSI   = TRIM(STRING(ROUND(SMALIFE.DeathSI * SMALIFE.PTDPctSI / 100,0),">>>,>>>,>>>,>>>"))
       LC_AccSI   = TRIM(STRING(SMALIFE.AccSI, ">>>,>>>,>>>,>>>"))
       LC_WarSI   = TRIM(STRING(SMALIFE.WarSI, ">>>,>>>,>>>,>>>")).
       LC_Payable = "".
IF POLCOM.Pay_Frq <> "S" THEN DO:
   ASSIGN LI_PayFrq  = INDEX("YHQM", POLCOM.Pay_Frq)
          LI_PayFrq  = INTEGER(ENTRY(LI_PayFrq,"12,6,3,1"))
          LI_NbrMth  = (SMALIFE.PayTerm * LI_PayFrq) - LI_PayFrq
          LD_LastPay = SMALIFE.Inception.
   RUN lib\AddMth.p (INPUT-OUTPUT LD_LastPay, LI_NbrMth).
   LC_Payable = " during " + TRIM(STRING(SMALIFE.PayTerm,">>9")) + 
                " Years, with the Last Payment due on " +
                STRING(LD_LastPay, "99/99/9999").
END.
/*
ASSIGN 
  PC_ProdWord = cQ + STRING(SMALIFE.InsDOB, "99/99/9999")  + cQma +
                cQ + LC_Payable                            + cQma +
                cQ + STRING(SMALIFE.PolTerm, ">>>")        + cQma +
                cQ + LC_Occup                              + cQma +
                cQ + SMALIFE.DeathCover                    + cQma +
                cQ + TRIM(STRING(SMALIFE.DeathSI, ">>>,>>>,>>>,>>9")) + cQma +
                cQ + (IF SMALIFE.DeathCover > "1" THEN LC_PTDSI ELSE "------") + cQma +
                cQ + SMALIFE.AccCover                      + cQma +
                cQ + (IF SMALIFE.AccCover > "0" THEN LC_AccSI ELSE "------") + cQma +
                cQ + (IF SMALIFE.AccCover > "1" THEN LC_AccSI ELSE "------") + cQma +
                cQ + SMALIFE.WarCover                      + cQma +
                cQ + (IF SMALIFE.WarCover > "0" THEN LC_WarSI ELSE "------") + cQma +
                cQ + (IF SMALIFE.WarCover > "1" THEN LC_WarSI ELSE "------") + cQma +
                cQ + (IF SMALIFE.WoPCover    THEN "YES" ELSE "")        + cQma +
                cQ + (IF SMALIFE.Substandard THEN "YES" ELSE "") + cQ.
*/

/*----------------------------------*/
ASSIGN CRLF       = CHR(13) + CHR(10)
       LC_Section = "S0000-A".

/* PRODUCT SPECIFIC DATA - Build Policy Data */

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
