/*   File: insur\SMAPrint.p
  Purpose: POLSMA Policy Printing
*/
DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF INPUT PARAMETER cGenCond    AS CHAR NO-UNDO.
DEF INPUT PARAMETER cDocType    AS CHAR NO-UNDO.
DEF INPUT PARAMETER iSubSerNo   AS INT  NO-UNDO.
DEF INPUT PARAMETER iPageWidth  AS INT  NO-UNDO.

{incl\sysvar.i}
{incl\GetProg.i}

DEF SHARED TEMP-TABLE T-DOCDET  NO-UNDO LIKE DOCDET.

DEF VAR LC_PrintMode        AS CHAR NO-UNDO.

DEF VAR LC_DocType          AS CHAR NO-UNDO.
DEF VAR LI_SubSerNo         AS INT  NO-UNDO.
DEF VAR LI_PageWidth        AS INT  NO-UNDO.
DEF VAR LC_Program          AS CHAR NO-UNDO.
DEF VAR LC_Section          AS CHAR NO-UNDO.
DEF VAR LC_Format           AS CHAR NO-UNDO.
DEF VAR LI_Len              AS INT  NO-UNDO.
DEF VAR LI_NbrSAR           AS INT  NO-UNDO.
DEF VAR LD_GlobalSAR        AS DEC  NO-UNDO.
DEF VAR LL_Work             AS LOG  NO-UNDO.
DEF VAR LC_Work             AS CHAR NO-UNDO.

DEF VAR LC_DedPerClaim      AS CHAR     NO-UNDO.  /* ", Deductible/Claim: " */
DEF VAR LC_DedEEClaim       AS CHAR     NO-UNDO.  /* " of E&E Claim" */
DEF VAR LC_DedofSumInsured  AS CHAR     NO-UNDO.  /* " of Sum Insured" */
DEF VAR LC_DedWithMinimum   AS CHAR     NO-UNDO.  /* ", with a Minimum of: "*/
DEF VAR LC_DedMinPerClaim   AS CHAR     NO-UNDO.  /* ", Minimum Deductible/Claim: " */
DEF VAR LC_DedwithDeductOn  AS CHAR     NO-UNDO.  /* " with Deductible on:" */
DEF VAR LC_AddressHdr       AS CHAR     NO-UNDO.  /* "Address:" */
DEF VAR LC_PlotNo           AS CHAR     NO-UNDO.  /* "Plot no:" */
DEF VAR LC_HSubjectAssured  AS CHAR     NO-UNDO.  /* "I  - SUBJECT ASSURED:" */
DEF VAR LC_HCoverages       AS CHAR     NO-UNDO.  /* "II - COVERAGES:" */
DEF VAR LC_HAsPerGenCond    AS CHAR     NO-UNDO.  /* "as per General..." */
DEF VAR LC_HTotalSumatRisk  AS CHAR     NO-UNDO.  /* "     TOTAL SUM AT RISK:" */
DEF VAR LC_HGlobalSumatRisk AS CHAR     NO-UNDO.  /* "    POLICY SUM AT RISK:" */
DEF VAR LC_Address          AS CHAR     NO-UNDO. 
DEF VAR LC_GenCond          AS CHAR     NO-UNDO. 
DEF VAR LC_PartCond         AS CHAR     NO-UNDO. 
DEF VAR LL_PrintSAR         AS LOG      NO-UNDO. 
DEFINE VARIABLE LI_Work AS INTEGER    NO-UNDO.
DEF STREAM X-STREAM.

RUN SetLanguage.

DO:
   ASSIGN LL_Work = no
          LD_GlobalSAR = 0
          LI_NbrSAR    = 0
          LC_DocType   = cDocType
          LI_SubSerNo  = iSubSerNo
          LI_PageWidth = iPageWidth.

   {insur\SeekProdStr.i}

   IF PRODUCT.Template = "" THEN DO:
      IF PRODUCT.Print_Program <> "" THEN
         ASSIGN LC_Program   = "insur\" + PRODUCT.Print_Program
                LC_PrintMode = "0".
      ELSE DO:
         IF CAN-FIND(FIRST POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK) THEN
            ASSIGN LC_Program   = ""
                   LC_PrintMode = "1".
         ELSE
            ASSIGN LC_Program   = ""
                   LC_PrintMode = "2".
      END.
   END.
   ELSE DO:
      ASSIGN LC_Program   = "insur\prod\" + TRIM(PRODUCT.TemplateCode) + "Print.p"
             LC_PrintMode = "3".
   END.
   IF LC_Program <> "" THEN DO:
      ASSIGN LC_Program = GetProgram(LC_Program, GL_Develop).
      IF SEARCH(LC_Program) = ? THEN DO:
         /*
         MESSAGE "Policy Printing Program for" SKIP
                 "Product: " + PRODUCT.Prod_Desc "is not Coded yet!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION IN WINDOW ACTIVE-WINDOW.
         RETURN "ERROR". */
         lc_printmode = "2".
      END.
   END.
   
   CASE LC_PrintMode:
        WHEN "0" THEN DO:
             RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER PRODUCT, BUFFER PRODSTR,
                                   cGenCond, LC_DocType, LI_SubSerNo, 0).
         END.
        WHEN "1" THEN DO:
             RUN PolSMAPrint.
         END.
        WHEN "2" THEN DO:
             RUN CoverPrint.
         END.
        WHEN "3" THEN DO:
             RUN CleanDocDet.
             RUN VALUE(LC_Program) (BUFFER POLCOM, BUFFER PRODUCT, BUFFER PRODSTR,
                                    cGenCond, LC_DocType, LI_SubSerNo, 0).
         END.
   END CASE.
   
   IF LI_NbrSAR > 1 THEN DO:
      RUN lib\GetFull.p ("_PRINTING","MULTIRISKS", POLCOM.Lang, no, OUTPUT LC_Work).
      LC_Work = REPLACE(LC_Work, "%n", TRIM(STRING(POLCOM.Nbr_Risks,">>>>>9"))).
   /* RUN CreateDocDet ("S0000", "B", 0,"","","","","",""). */
      RUN CreateDocDet ("S0000", "Txt", 1,LC_Work,"","","","","").
   /* RUN CreateDocDet ("S0000", "B", 2,"","","","","",""). */
      LC_Section = "S9999-GSAR".
   /* RUN CreateDocDet (LC_Section, "B", 0,"","","","","",""). */
      IF LL_PrintSAR THEN
         RUN CreateDocDet (LC_Section, "SAR", 1,
                           LC_HGlobalSumatRisk,
                           TRIM(STRING(LD_GlobalSAR,">>>,>>>,>>>,>>9")),
                           "","","","").
   /* RUN CreateDocDet (LC_Section, "B", 2,"","","","","",""). */
   END.

   /* Build Attachements */
   LC_Program = GetProgram("insur\Attachmt.p", GL_Develop).
   RUN VALUE(LC_Program) (BUFFER POLCOM, LC_DocType, LI_SubSerNo,
                          LI_PageWidth, yes, no, OUTPUT LC_Work).

   IF LC_PrintMode = "2" THEN DO:   /* Adjust Field #1 of ATTACHEMENTS */
      FIND T-DOCDET WHERE T-DOCDET.DocType     = LC_DocType
                      AND T-DOCDET.Pol_SerNo   = POLCOM.Pol_SerNo
                      AND T-DOCDET.Sub_SerNo   = LI_SubSerNo
                      AND T-DOCDET.Det_Section = "X"
                      AND T-DOCDET.Det_Seq     = 0 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE T-DOCDET THEN DO:
         ASSIGN T-DOCDET.Det_Fld1 = "II".
         FIND T-DOCDET WHERE T-DOCDET.DocType     = LC_DocType
                         AND T-DOCDET.Pol_SerNo   = POLCOM.Pol_SerNo
                         AND T-DOCDET.Sub_SerNo   = LI_SubSerNo
                         AND T-DOCDET.Det_Section = "X"
                         AND T-DOCDET.Det_Seq     = 0 NO-LOCK NO-ERROR.
      END.
          
   END.

   IF POLCOM.Product = "MDI" THEN DO:
       /*Adding IP Plan and Policy discount to tht prem section of the report */
       FIND FIRST MSMADEP WHERE MSMADEP.Product   = POLCOM.Product 
                            AND MSMADEP.Policy_No = POLCOM.Pol_SerNo
                            AND MSMADEP.Dep_No    = 0 NO-LOCK NO-ERROR.
       IF NOT AVAILABLE MSMADEP THEN RETURN "ERROR".

       LC_Work = SUBSTR(MSMADEP.IP_Class,1,1). /* IP Class */
       RUN lib\GetFull.p ("_$" + PRODUCT.templateCode,"B10-" + LC_work, POLCOM.Lang, no, OUTPUT LC_work).
        
       FIND T-DOCDET WHERE T-DOCDET.DocType     = LC_DocType
                       AND T-DOCDET.Pol_SerNo   = POLCOM.Pol_SerNo
                       AND T-DOCDET.Sub_SerNo   = LI_SubSerNo
                       AND T-DOCDET.Det_Section = "A01"
                       AND T-DOCDET.Det_Seq     = 1 
                       AND T-DOCDET.Det_Type    = "Prm" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF AVAIL T-DOCDET THEN DO:
            T-DOCDET.Det_Fld7 = LC_Work + "|".

            LI_Work = 0.
            FOR EACH MSMADEP WHERE MSMADEP.Product = POLCOM.Product
                               AND MSMADEP.Policy_no = POLCOM.Pol_serno
                               AND MSMADEP.recType <> "3"
                               AND NOT MSMADEP.CANCELLED NO-LOCK:
                LI_Work = LI_Work + 1.
            END.
            FIND CODES WHERE CODES.Tbl_name = "_(_$" + PRODUCT.templateCode + ")" + PRODUCT.Product + "-" + string(PRODSTR.Str_no,"9999") 
                         AND CODES.CODE = "A01" NO-LOCK NO-ERROR.
            IF AVAIL CODES THEN DO:

                IF LOOKUP("\AFDP", CODES.Eng_full) > 0 AND 
                   INT(ENTRY(LOOKUP("\AFDP", CODES.Eng_full) + 1,CODES.Eng_full)) <= LI_Work THEN DO:
                    /* Priniting value for logical true */
                    RUN lib\GetFull.p ("_PRINTING","WITH-CNSS"   , POLCOM.Lang, no, OUTPUT LC_Work).
                END.
                ELSE DO:
                    /* Priniting value for logical false */
                    RUN lib\GetFull.p ("_PRINTING","WITHOUT-CNSS", POLCOM.Lang, no, OUTPUT LC_Work).
                END.
                T-DOCDET.Det_Fld7 = T-DOCDET.Det_Fld7 + LC_Work. 
            END.
       END.
   END. /* end if MDI */

   ASSIGN LC_GenCond = cGenCond
          LC_PartCond = "*** ERROR *** Missing Particular Conditions Text!".
   RUN lib\PrintSAR.p (POLCOM.Product, POLCOM.Inception, OUTPUT LL_PrintSAR).
   IF LC_GenCond = "" THEN DO:
      RUN lib\GetGCond.p (POLCOM.Product, POLCOM.Inception, OUTPUT LC_GenCond).
   END.
   FIND GENCOND WHERE GENCOND.RecType  = "0"
                  AND GENCOND.GCondRef = LC_GenCond NO-LOCK NO-ERROR.
   IF AVAILABLE GENCOND THEN DO:
      CASE POLCOM.Lang:
           WHEN "0" THEN ASSIGN LC_PartCond = (IF GENCOND.EngDetails <> "" 
                                                  THEN GENCOND.EngDetails
                                                  ELSE LC_PartCond).
           WHEN "1" THEN ASSIGN LC_PartCond = (IF GENCOND.FrnDetails <> "" 
                                                  THEN GENCOND.FrnDetails
                                                  ELSE LC_PartCond).
           WHEN "2" THEN ASSIGN LC_PartCond = (IF GENCOND.ArbDetails <> "" 
                                                  THEN GENCOND.ArbDetails
                                                  ELSE LC_PartCond).
      END CASE.
   END.
   LC_GenCond = (IF PRODUCT.Category = "M" THEN "" ELSE LC_GenCond).
   IF LC_PrintMode <> "0" THEN DO:
   RUN CreateDocDet ("A02", "Gen", 1, 
                     LC_GenCond, 
                     LC_PartCond, "", "", "", "").
   END.

   /* DUMP FOR TESTING */
   IF GL_Develop THEN DO:
      OUTPUT STREAM X-STREAM TO VALUE(GC_Dir + "DocDetT.d").
      FOR EACH T-DOCDET NO-LOCK:
          EXPORT STREAM X-STREAM T-DOCDET.
      END.
      OUTPUT STREAM X-STREAM CLOSE.
   END.
END.
RETURN "".

PROCEDURE CoverPrint:
DEF VAR i               AS INT   NO-UNDO.
DEF VAR LD_SumAtRisk    AS DEC   NO-UNDO.
DEF VAR LC_CSection     AS CHAR  NO-UNDO.
DEF VAR LI_DocSeq       AS INT   NO-UNDO.
DEF VAR LI_CoverNo      AS INT   NO-UNDO.
DEF VAR LC_CvrName      AS CHAR  NO-UNDO.
DEF VAR LC_Deductible   AS CHAR  NO-UNDO.
DEF VAR LC_CurCode      AS CHAR  NO-UNDO.
DEF VAR LC_CvrRef       AS CHAR  NO-UNDO.
DEF VAR LC_AsPer        AS CHAR  NO-UNDO.

  RUN CleanDocDet.
  RUN lib\GetCYDes.p ((POLCOM.Cur_Code + POLCOM.Lang), no, OUTPUT LC_CurCode).
  ASSIGN LC_CurCode = ENTRY(2, LC_CurCode)
         LD_GlobalSAR = 0.

  DO i = 1 TO POLCOM.Nbr_Risks:
     ASSIGN LD_SumAtRisk = 0
            LI_DocSeq    = 0
            LI_CoverNo   = 0
            LC_Section   = "S" + TRIM(STRING(i,"9999")) + "-H"
            LC_AsPer = (IF PRODUCT.Category = "M" THEN "" ELSE LC_HAsPerGenCond).
     RUN CreateDocDet (LC_Section, "HDR", 0,
                       "I", LC_HCoverages, 
                       LC_AsPer,
                       "","","").
  /* RUN CreateDocDet (LC_Section, "B", 1,"","","","","",""). */
     RUN CreateDocDet (LC_Section + "A", "CVH", 1,"","","","","","").
     LC_Section   = "S" + TRIM(STRING(i,"9999")) + "-J-".
     /*celine*/
     
     FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                       AND POLATM.SMA_No    = i NO-LOCK,
         EACH COVERAGE WHERE COVERAGE.Cover = POLATM.Cover NO-LOCK,
         EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                         AND PRODTMPL.Str_No  = POLCOM.Str_No
                         AND PRODTMPL.Cover   = POLATM.Cover NO-LOCK
           BY PRODTMPL.Order:
         IF PRODTMPL.SAR_Formula = "0" THEN
            ASSIGN LD_SumAtRisk = LD_SumAtRisk + POLATM.SI_Amt.
         ASSIGN LC_CSection = LC_Section + PRODTMPL.Order
                LI_DocSeq   = LI_DocSeq  + 1
                LI_CoverNo  = LI_CoverNo + 1
                LC_CvrName  = (IF POLCOM.Lang = "0" THEN COVERAGE.Eng_Desc 
                                  ELSE (IF POLCOM.Lang = "1" THEN COVERAGE.Frn_Desc 
                                           ELSE COVERAGE.Arb_Desc))
                LC_CvrName  = (IF LC_CvrName = "" THEN COVERAGE.Eng_Desc ELSE LC_CvrName)
                LC_Deductible = "".

         CASE PRODTMPL.AsPerCode:
              WHEN "0" THEN ASSIGN LC_CvrRef = "".
              WHEN "1" THEN ASSIGN LC_CvrRef = (IF POLCOM.Lang = "0" 
                                                   THEN PRODTMPL.AsPerEng
                                                   ELSE (IF POLCOM.Lang = "1"
                                                            THEN PRODTMPL.AsPerFrn
                                                            ELSE PRODTMPL.AsPerArb)).
              WHEN "2" THEN ASSIGN LC_CvrRef = PRODTMPL.AsPerEng.
         END CASE.
         
         IF POLATM.Deduct_Pct > 0 THEN DO:
             ASSIGN LC_Deductible = LC_DedPerClaim +
                                    TRIM(STRING(POLATM.Deduct_Pct, ">9%")) + 
                                    (IF POLATM.Deduct_Mode = "1" 
                                        THEN LC_DedEEClaim 
                                        ELSE LC_DedofSumInsured) + 
                                    (IF POLATM.Deduct_Min > 0 
                                        THEN (LC_DedWithMinimum + LC_CurCode + " " + 
                                              TRIM(String(POLATM.Deduct_Min,">>>,>>>,>>>,>>9")) + ".-")
                                        ELSE (".")).
         END.
         ELSE DO:
             IF POLATM.Deduct_Mode <> "0" AND
                POLATM.Deduct_Min > 0 THEN
                ASSIGN LC_Deductible = LC_DedMinPerClaim +
                                       LC_CurCode + " " + 
                                       TRIM(String(POLATM.Deduct_Min,">>>,>>>,>>>,>>9")) + ".-".
         END.

         RUN CreateDocDet (LC_CSection, "4C", LI_DocSeq,
                           TRIM(STRING(LI_CoverNo,">>9")),
                           (LC_CvrName /* + ":" */),
                           TRIM(String(POLATM.SI_Amt,">>>,>>>,>>>,>>9")),
                           POLATM.SMAData,
                           LC_CvrRef,"").
         
         IF LC_Deductible <> "" THEN DO:
            LI_DocSeq = LI_DocSeq + 1.
            RUN CreateDocDet (LC_CSection, "SUB", LI_DocSeq,
                              LC_Deductible,
                              "","","","","").
         END.
     END.
     ASSIGN LC_CSection = LC_Section + "SAR"
            LI_DocSeq = LI_DocSeq + 1.
  /* RUN CreateDocDet (LC_CSection, "B", LI_DocSeq,"","","","","",""). */
     IF LL_PrintSAR THEN
        RUN CreateDocDet (LC_CSection, "SAR", 0,
                          LC_HTotalSumatRisk,
                          TRIM(STRING(LD_SumAtRisk,">>>,>>>,>>>,>>9")),
                          "","","","").
     
  /* RUN CreateDocDet (LC_Section, "B", 1,"","","","","",""). */
  END.
  LI_NbrSAR = POLCOM.Nbr_Risks.

RETURN "".
END PROCEDURE.

PROCEDURE PolSMAPrint:
   OUTPUT STREAM X-STREAM TO VALUE(GC_Dir + "DocDetA.d").
   FOR EACH POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
       IF POLSMA.ExtraData = "" THEN DO:
          LL_Work = yes.
          LEAVE.
       END.
       ASSIGN LI_NbrSAR    = LI_NbrSAR + 1
              LD_GlobalSAR = LD_GlobalSAR + POLSMA.SumAtRisk
              LI_Len = LENGTH(POLSMA.ExtraData)
              LC_Format = "X(" + TRIM(STRING(LI_Len,">>>>>9")) + ")".
       PUT STREAM X-STREAM UNFORMATTED POLSMA.ExtraData FORMAT LC_Format.
   END.
   OUTPUT STREAM X-STREAM CLOSE.
   IF LL_Work THEN DO:
      MESSAGE "This Policy was Created Prior to Printing Module!" SKIP
              "   Please, Enter Subject Assured then Retry." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION  IN WINDOW ACTIVE-WINDOW.
      RETURN "ERROR".
   END.
   RUN CleanDocDet.
   INPUT STREAM X-STREAM FROM VALUE(GC_Dir + "DocDetA.d").
   LL_Work = no.
   REPEAT:
      CREATE T-DOCDET.
      IMPORT STREAM X-STREAM T-DOCDET NO-ERROR.
      IF ERROR-STATUS:ERROR THEN DO:
         LL_Work = yes.
         LEAVE.
      END.
      ASSIGN T-DOCDET.Pol_SerNo = POLCOM.Pol_SerNo.
   END.
   INPUT STREAM X-STREAM CLOSE.
   IF LL_Work THEN DO:
      MESSAGE "An Error Occured While Printing Policy!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   FOR EACH T-DOCDET WHERE T-DOCDET.DocType = "":
       DELETE T-DOCDET.
   END.
   FOR EACH T-DOCDET WHERE T-DOCDET.Sub_SerNo = 0:
       ASSIGN T-DOCDET.DocType   = LC_DocType
              T-DOCDET.Sub_SerNo = LI_SubSerNo.
   END.
   
RETURN "".
END PROCEDURE.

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
   ASSIGN T-DOCDET.DocType     = LC_DocType
          T-DOCDET.Pol_SerNo   = POLCOM.Pol_SerNo
          T-DOCDET.Sub_SerNo   = LI_SubSerNo
          T-DOCDET.Det_Section = PC_Section
          T-DOCDET.Det_Seq     = PI_SeqNo
          T-DOCDET.Det_Type    = PC_DetType
          T-DOCDET.Det_Fld1    = PC_Field1
          T-DOCDET.Det_Fld2    = PC_Field2
          T-DOCDET.Det_Fld3    = PC_Field3
          T-DOCDET.Det_Fld4    = PC_Field4
          T-DOCDET.Det_Fld5    = PC_Field5
          T-DOCDET.Det_Fld6    = PC_Field6.

  /* MESSAGE  "T-DOCDET.Det_Section"  T-DOCDET.Det_Section SKIP 
            "T-DOCDET.Det_Type" T-DOCDET.Det_Type SKIP 
            "T-DOCDET.Det_Seq " T-DOCDET.Det_Seq  SKIP 
            "1" T-DOCDET.Det_Fld1 SKIP 
            "2" T-DOCDET.Det_Fld2 SKIP 
            "3 SI" T-DOCDET.Det_Fld3 SKIP 
            "4" T-DOCDET.Det_Fld4 SKIP 
            "5" T-DOCDET.Det_Fld5 SKIP  
            "6" T-DOCDET.Det_Fld6.*/

RETURN "".
END PROCEDURE.

PROCEDURE CleanDocDet:
   FOR EACH T-DOCDET:
       DELETE T-DOCDET.
   END.
RETURN "".
END PROCEDURE.

PROCEDURE SetLanguage:

  {insur\SetPLang.i}
RETURN "".
END PROCEDURE.
