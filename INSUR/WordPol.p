/* Program: insur\WordPol.p 
   Purpose: Generate Word String for Policy Common Record
*/

DEF PARAMETER BUFFER POLCOM         FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT        FOR PRODUCT.
DEF INPUT  PARAMETER  PL_Proposal   AS LOG     NO-UNDO.
DEF INPUT  PARAMETER  PL_Amendment  AS LOG     NO-UNDO.
DEF INPUT  PARAMETER  PC_Lang       AS CHAR    NO-UNDO.
DEF INPUT  PARAMETER  PC_PremOption AS CHAR    NO-UNDO.
DEF OUTPUT PARAMETER  PC_WordRec    AS CHAR    NO-UNDO.

DEF SHARED VAR GL_Develop AS LOG    NO-UNDO.

DEF VAR i               AS INT      NO-UNDO.
DEF VAR cQ              AS CHAR     NO-UNDO.
DEF VAR cQma            AS CHAR     NO-UNDO.
DEF VAR cSQ             AS CHAR     NO-UNDO.
DEF VAR CRLF            AS CHAR     NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.
DEF VAR LI_Work         AS INT      NO-UNDO.
DEF VAR LD_Work         AS DEC      NO-UNDO.
DEF VAR LL_Work         AS LOG      NO-UNDO.
DEF VAR LI_NbrCLauses   AS INT      NO-UNDO.
DEF VAR LC_Clause       AS CHAR     NO-UNDO.

DEF VAR LC_Reference    AS CHAR     NO-UNDO.
DEF VAR LC_PremOption   AS CHAR     NO-UNDO.
DEF VAR LC_InTitle      AS CHAR     NO-UNDO.
DEF VAR LI_InPIN        AS INT      NO-UNDO.
DEF VAR LC_InName       AS CHAR     NO-UNDO.
DEF VAR LC_InSex        AS CHAR     NO-UNDO.
DEF VAR LC_InsDOB       AS CHAR     NO-UNDO.
DEF VAR LC_InAge        AS CHAR     NO-UNDO.
DEF VAR LC_InOcc        AS CHAR     NO-UNDO.
DEF VAR LC_InDOB        AS CHAR     NO-UNDO.
DEF VAR LC_ProdName     AS CHAR     NO-UNDO.
DEF VAR LC_PolNo        AS CHAR     NO-UNDO.
DEF VAR LC_EndNo        AS CHAR     NO-UNDO.
DEF VAR LC_Proposal     AS CHAR     NO-UNDO.
DEF VAR LC_PolAdr       AS CHAR     NO-UNDO.
DEF VAR LC_PolTrm       AS CHAR     NO-UNDO.
DEF VAR LC_PolExp       AS CHAR     NO-UNDO.
DEF VAR LC_EndInc       AS CHAR     NO-UNDO.
DEF VAR LC_Issued       AS CHAR     NO-UNDO.
DEF VAR LC_PolFrq       AS CHAR     NO-UNDO.
DEF VAR LC_CyShrt       AS CHAR     NO-UNDO.
DEF VAR LC_CyFull       AS CHAR     NO-UNDO.
DEF VAR LC_nCpy         AS CHAR     NO-UNDO.
DEF VAR LC_NetPrm       AS CHAR     NO-UNDO.
DEF VAR LC_Chrges       AS CHAR     NO-UNDO.
DEF VAR LC_Cost         AS CHAR     NO-UNDO.
DEF VAR LC_Taxble       AS CHAR     NO-UNDO.
DEF VAR LC_FxdStp       AS CHAR     NO-UNDO.
DEF VAR LC_PrpStp       AS CHAR     NO-UNDO.
DEF VAR LC_Tax          AS CHAR     NO-UNDO.
DEF VAR LC_TotPrm       AS CHAR     NO-UNDO.
DEF VAR LC_NTotPrm      AS CHAR     NO-UNDO.
DEF VAR LC_Beneficiary  AS CHAR     NO-UNDO.
DEF VAR LC_GCRef        AS CHAR     NO-UNDO.
DEF VAR LC_Attached     AS CHAR     NO-UNDO.
DEF VAR LC_SpcNotes     AS CHAR     NO-UNDO.

/* Check Policy Status */
IF PL_Proposal THEN DO:
   IF INDEX("29", POLCOM.Status_Code) = 0 THEN DO:
      MESSAGE "Proposal must be Ready to Issue," SKIP
              "   in order to Print an Offer!"
         VIEW-AS ALERT-BOX INFORMATION.
      IF NOT GL_Develop THEN RETURN "ERROR".
   END.
END.
ELSE DO:
   IF INDEX("ACIX", POLCOM.Status_Code) = 0 THEN DO:
      MESSAGE "Policy must be have been Issued," SKIP
              "in order to Print/Reprint Policy!"
         VIEW-AS ALERT-BOX INFORMATION.
      IF NOT GL_Develop THEN RETURN "ERROR".
   END.
END.

ASSIGN cQ        = '"'
       cQma      = '",'
       cQma      = '"~t'
       cSQ       = "'"
       CRLF      = CHR(13) + CHR(10)
       LC_PolAdr = ""
       LC_PolFrq = ""
       LC_EndInc = ""
       LC_Beneficiary = ""
       LC_Attached = ""
       LC_SpcNotes = ""
       LC_Reference = "".

IF POLCOM.InsPIN = 0 
   THEN LI_InPIN = POLCOM.PIN.
   ELSE LI_InPIN = POLCOM.InsPIN.
FIND PERSONS WHERE PERSONS.PIN = LI_InPIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
IF POLCOM.PIN = POLCOM.InsPIN THEN 
   ASSIGN LC_InTitle = ""
          LC_InName  = REPLACE(POLCOM.PolicyName, cQ, cSQ).
ELSE DO:
   RUN lib\GetFull.p ("TITLES", PERSONS.Per_Title, PC_Lang, no, OUTPUT LC_InTitle).
   ASSIGN LC_InTitle = REPLACE(LC_InTitle,        cQ, cSQ)
          LC_InName  = REPLACE({incl\FullName.i}, cQ, cSQ).
END.
IF INDEX("MF",PERSONS.Gender) > 0 THEN DO:
   RUN lib\GetProf.p  (PERSONS.Prof_Code, no, OUTPUT LC_InOcc).
   IF RETURN-VALUE = "ERROR" 
      THEN LC_InOcc = "".
      ELSE LC_InOcc = REPLACE(ENTRY(1, LC_InOcc), cQ, cSQ).
END.
ELSE DO:
   LC_InOcc = "".
END.
RUN lib\GetCYDes.p (POLCOM.Cur_Code + PC_Lang, no, OUTPUT LC_Work).
ASSIGN LC_CyFull = ENTRY(1, LC_Work)
       LC_CyShrt = ENTRY(2, LC_Work)
       LC_InOcc  = REPLACE(LC_InOcc, cQ, cSQ)
       LI_Work   = INDEX("YHQM", POLCOM.Pay_Frq).
IF LI_Work > 0 THEN
   RUN lib\GetFull.p ("Frq_Code", STRING(LI_Work,"9"), PC_Lang, no, OUTPUT LC_PolFrq).
IF RETURN-VALUE = "ERROR" 
   THEN LC_PolFrq = "".
   ELSE LC_PolFrq = REPLACE(ENTRY(1, LC_PolFrq), cQ, cSQ).

ASSIGN LC_InSex  = PERSONS.Gender
       LC_InAge  = ""
       LC_InsDOB = ((IF PERSONS.DOB_Day   > 0 THEN STRING(PERSONS.DOB_Day,   "99/") ELSE "") +
                    (IF PERSONS.DOB_Month > 0 THEN STRING(PERSONS.DOB_Month, "99/") ELSE "") +
                    (IF PERSONS.DOB_Year  > 0 THEN STRING(PERSONS.DOB_Year, "9999") ELSE ""))
       .
CASE PC_Lang:
     WHEN "0" THEN DO:
          ASSIGN LC_ProdName = PRODUCT.Prod_Desc.
      END.
     WHEN "1" THEN DO:
          ASSIGN LC_ProdName = PRODUCT.Frn_Desc.
      END.
     WHEN "2" THEN DO:
          ASSIGN LC_ProdName = PRODUCT.Arab_Desc.
      END.
END.
ASSIGN LC_ProdName = REPLACE(LC_ProdName, cQ, cSQ).

IF POLCOM.Adr_Seq <> 0 THEN DO:
   RUN lib\GetAddr.p (POLCOM.PIN, POLCOM.Adr_Seq, no, OUTPUT LC_PolAdr).
   IF RETURN-VALUE = "ERROR" THEN LC_PolAdr = "".
   ASSIGN LC_PolAdr = REPLACE(LC_PolAdr, cQ, cSQ).
END.

IF PL_Proposal THEN DO:
   ASSIGN LC_PolNo  = POLCOM.Product + "/" + TRIM(STRING(POLCOM.Proposal,">>>>>>>>9"))
          LC_EndNo  = "One Month."
          LC_Issued = STRING(TODAY, "99/99/9999").
   RUN util\InpChar.w ("Offer Validity (in " + 
                       ENTRY(INTEGER(PC_Lang) + 1, "English,French,Arabic") + ")",
                       "Set Offer Validity Period",
                       "X(40)",
                       "What Validity Period would you like to Give " +
                       LC_InName + " for this Insurance Offer? (i.e 15 days, One month etc)",
                       INPUT-OUTPUT LC_EndNo, 
                       INPUT-OUTPUT LL_Work).
   IF LL_Work THEN RETURN "ERROR".
   LC_EndNo = REPLACE(LC_EndNo, cQ, cSQ).
END.
ELSE DO:
   ASSIGN LC_PolNo  = POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No,">>>>>>>9"))
          LC_EndNo  = (IF POLCOM.Endors_No = 0 
                          THEN ""
                          ELSE (POLCOM.Product + "/" + TRIM(STRING(POLCOM.Endors_No,">>>>>>>9"))))
          LC_Issued = STRING(POLCOM.Issued, "99/99/9999")
          LC_Proposal = (IF POLCOM.Proposal > 8000000 
                            THEN "" 
                            ELSE (POLCOM.Product + "/" + TRIM(STRING(POLCOM.Proposal,">>>>>>>9")))).
END.       
IF PL_Amendment THEN DO:
   ASSIGN LC_EndInc = STRING(POLCOM.EndInception,"99/99/9999").
   IF NOT PL_Proposal THEN DO:
      FIND FIRST SUBFYL WHERE SUBFYL.Product = POLCOM.Product
                          AND SUBFYL.Policy_No = POLCOM.Policy_No
                          AND SUBFYL.Endors_No = POLCOM.Endors_No NO-LOCK NO-ERROR.
      IF NOT AVAILABLE SUBFYL THEN RETURN "ERROR".
      ASSIGN LC_Reference = TRIM(STRING(SUBFYL.FC_Total, "->>>,>>>,>>>,>>9.99<")).
   END.
END.

ASSIGN LC_PolTrm = TRIM(STRING(YEAR(POLCOM.Expiry) - YEAR(POLCOM.Inception), ">9"))
       LC_PolTrm = (IF LC_PolTrm = "1" THEN "" ELSE LC_PolTrm)
       LC_nCpy   = TRIM(STRING(POLCOM.Nbr_Copies, ">9"))
       LC_PremOption = POLCOM.PremFormat
       LC_PolExp = (IF POLCOM.Expiry <> ? 
                       THEN STRING(POLCOM.Expiry,"99/99/9999")
                       ELSE "").

CASE LC_PremOption:
     WHEN "3" THEN 
          ASSIGN LC_NetPrm  = ""
                 LC_Chrges  = ""
                 LC_Cost    = ""
                 LC_Taxble  = ""
                 LC_FxdStp  = ""
                 LC_PrpStp  = ""
                 LC_Tax     = ""
                 LC_TotPrm  = (IF PC_Lang = "0" 
                                  THEN "AS AGREED" 
                                  ELSE (IF PC_Lang = "1" 
                                           THEN "Comme Convenu"
                                           ELSE "-----"))
                 LC_NTotPrm = "".
     WHEN "2" THEN DO:
          ASSIGN LC_NetPrm  = ""
                 LC_Chrges  = ""
                 LC_Cost    = ""
                 LC_Taxble  = ""
                 LC_FxdStp  = ""
                 LC_PrpStp  = ""
                 LC_Tax     = ""
                 LC_TotPrm  = (IF POLCOM.Total_Premium = 0 THEN "" ELSE TRIM(STRING(POLCOM.Total_Premium, ">>>,>>>,>>>,>>9.99<")))
                 LC_NTotPrm = "".
          IF POLCOM.Total_Premium > 0 THEN DO:
             CASE PC_Lang:
                  WHEN "0" THEN RUN lib\DecTOWrd.p (POLCOM.Total_Premium, OUTPUT LC_NTotPrm).
                  WHEN "1" THEN RUN lib\DecTFWrd.p (POLCOM.Total_Premium, OUTPUT LC_NTotPrm).
                  WHEN "2" THEN RUN lib\DecTAWrd.p (POLCOM.Total_Premium, OUTPUT LC_NTotPrm).
             END CASE.
          END.
      END.
     OTHERWISE DO:
          ASSIGN LC_NetPrm  = TRIM(STRING(POLCOM.Net_Premium, ">>>,>>>,>>>,>>9.99<"))
                 LC_Chrges  = (IF POLCOM.Charges     = 0   THEN "" ELSE TRIM(STRING(POLCOM.Charges,       ">>>,>>>,>>>,>>9.99<")))
                 LC_Cost    = (IF POLCOM.Policy_Cost = 0   THEN "" ELSE TRIM(STRING(POLCOM.Policy_Cost,   ">>>,>>>,>>>,>>9.99<")))
                 LD_Work    = POLCOM.Net_Premium + POLCOM.Charges + POLCOM.Policy_Cost
                 LC_Taxble  = (IF LD_Work = 0              THEN "" ELSE TRIM(STRING(LD_Work ,             ">>>,>>>,>>>,>>9.99<")))
                 LC_FxdStp  = (IF POLCOM.Fixed_Stamps = 0  THEN "" ELSE TRIM(STRING(POLCOM.Fixed_Stamps,  ">>>,>>>,>>>,>>9.99<")))
                 LC_PrpStp  = (IF POLCOM.Stamps = 0        THEN "" ELSE TRIM(STRING(POLCOM.Stamps,        ">>>,>>>,>>>,>>9.99<")))
                 LC_Tax     = (IF POLCOM.Tax = 0           THEN "" ELSE TRIM(STRING(POLCOM.Tax,           ">>>,>>>,>>>,>>9.99<")))
                 LC_TotPrm  = (IF POLCOM.Total_Premium = 0 THEN "" ELSE TRIM(STRING(POLCOM.Total_Premium, ">>>,>>>,>>>,>>9.99<")))
                 LC_NTotPrm = "".
          IF POLCOM.Total_Premium > 0 THEN DO:
             CASE PC_Lang:
                  WHEN "0" THEN RUN lib\DecTOWrd.p (POLCOM.Total_Premium, OUTPUT LC_NTotPrm).
                  WHEN "1" THEN RUN lib\DecTFWrd.p (POLCOM.Total_Premium, OUTPUT LC_NTotPrm).
                  WHEN "2" THEN RUN lib\DecTAWrd.p (POLCOM.Total_Premium, OUTPUT LC_NTotPrm).
             END CASE.
          END.
     END.
END CASE.
RUN lib\GetGCond.p (POLCOM.Product, POLCOM.Inception, OUTPUT LC_GCRef).

FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo 
                   AND INDEX("12378",POLSPCL.RecType) > 0 NO-LOCK:
    CASE POLSPCL.RecType: 
         WHEN "7" THEN LC_SpcNotes    = LC_SpcNotes + chr(13) +
                                        " - " + REPLACE(POLSPCL.Details, cQ, cSQ).
         WHEN "8" THEN LC_Beneficiary = " " + REPLACE(POLSPCL.Details, cQ, cSQ).
         
         OTHERWISE DO:
                IF POLSPCL.UserDefined THEN
                   ASSIGN LC_Attached = LC_Attached + chr(13) + 
                                        " - " + REPLACE(POLSPCL.Details, cQ, cSQ).
                ELSE DO:
                   ASSIGN LI_NbrClauses = NUM-ENTRIES(POLSPCL.Details).
                   DO i = 1 TO LI_NbrClauses:
                      ASSIGN LI_Work = LI_Work + 1
                             LC_Work = ENTRY(i, POLSPCL.Details).
                      FIND GENCOND WHERE GENCOND.RecType  = POLSPCL.RecType
                                     AND GENCOND.GCondRef = LC_Work NO-LOCK NO-ERROR.
                      IF NOT AVAILABLE GENCOND THEN NEXT.
                      IF PC_Lang = "0" THEN LC_Clause = GENCOND.EngName +
                                             (IF GENCOND.EngDetails <> "" THEN (chr(13) + GENCOND.EngDetails) ELSE "").
                         ELSE IF PC_Lang = "1" THEN LC_Clause = GENCOND.FrnName +
                                             (IF GENCOND.FrnDetails <> "" THEN (chr(13) + GENCOND.FrnDetails) ELSE "").
                                 ELSE LC_Clause = GENCOND.ArbName +
                                             (IF GENCOND.ArbDetails <> "" THEN (chr(13) + GENCOND.ArbDetails) ELSE "").
                      ASSIGN LC_Attached = LC_Attached + chr(13) + /* " " + CAPS(LC_Work) + */ " - " + LC_Clause.
                   END.
                END.
                IF SUBSTR(LC_Attached,1,1) = chr(13) THEN
                   LC_Attached = SUBSTR(LC_Attached,2).
             END.
    END CASE.
END.
IF SUBSTR(LC_SpcNotes,1,1) = chr(13) THEN
   ASSIGN LC_SpcNotes = SUBSTR(LC_SpcNotes,2).

ASSIGN LC_Attached = (IF LC_Attached = "" THEN " None" ELSE LC_Attached)
       LC_SpcNotes = (IF LC_SpcNotes = "" THEN " None" ELSE LC_SpcNotes).
       

ASSIGN PC_WordRec = 
    cQ + "X" + cQma +                                     /* HdrLst */
    cQ + LC_Reference + cQma +                            /* SecLst */
    cQ + STRING(PL_Proposal,"yes/") + cQma +              /* IsOffer */
    cQ + TRIM(STRING(POLCOM.PIN, ">>>>>>>9")) + cQma +    /* PhPIN */
    cQ + LC_Proposal + cQma +                             /* PhTitle -- NOTE: Used for Proposal no*/
    cQ + REPLACE(POLCOM.PolicyName, cQ, cSQ)  + cQma +    /* PhTitle */
    cQ + TRIM(STRING(LI_InPIN, ">>>>>>>9")) + cQma +      /* InPIN */
    cQ + LC_InTitle + cQma +                              /* InTitle */
    cQ + LC_InName  + cQma +                              /* InName */
    cQ + LC_InSex   + cQma +                              /* InSex */
    cQ + LC_InAge   + cQma +                              /* InAge */
    cQ + LC_InsDOB  + cQma +                              /* InsDOB */
    cQ + LC_InOcc   + cQma +                              /* InOcc */
    cQ + LC_ProdName + cQma +                             /* ProdName */
    cQ + LC_PolNo   + cQma +                              /* PolNo */
    cQ + LC_EndNo   + cQma +                              /* EndNo */
    cQ + LC_PolAdr  + cQma +                              /* PolAdr */
    cQ + STRING(POLCOM.Inception,"99/99/9999") + cQma +   /* PolInc */
    cQ + LC_PolTrm  + cQma +                              /* PolTrm */
    cQ + LC_PolExp  + cQma +                              /* PolExp */
    cQ + LC_Issued  + cQma +                              /* Issued */
    cQ + LC_PolFrq  + cQma +                              /* PolFrq */
    cQ + LC_EndInc  + cQma +                              /* EndInc */
    cQ + LC_CyShrt  + cQma +                              /* CyShrt */
    cQ + LC_CyFull  + cQma +                              /* CyFull */
    cQ + LC_NetPrm  + cQma +                              /* NetPrm */
    cQ + LC_Chrges  + cQma +                              /* Chrges */
    cQ + LC_Cost    + cQma +                              /* Cost */
    cQ + LC_Taxble  + cQma +                              /* Taxble */
    cQ + LC_nCpy    + cQma +                              /* nCpy */
    cQ + LC_FxdStp  + cQma +                              /* FxdStop */
    cQ + LC_PrpStp  + cQma +                              /* PrpStp */
    cQ + LC_Tax     + cQma +                              /* Tax */
    cQ + LC_TotPrm  + cQma +                              /* TotPrm */
    cQ + LC_NTotPrm + cQma +                              /* NTotPrm */
    cQ + LC_Beneficiary + cQma +                          /* Beneficiary */
    cQ + LC_GCRef   + cQma +                              /* GCRef */
    cQ + LC_Attached + cQma +                             /* Attached */
    cQ + LC_SpcNotes + cQma.                              /* SpcNotes */
RETURN "".

/* eof insur\WordPol.p */
