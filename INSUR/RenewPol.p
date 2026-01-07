/*   File: insur\RenewPol.p
  Purpose: Same as PolRenew.p but used in Batch Mode.
    Notes: IF PRODUCT.TemplateCode  is Empty then
              THEN No SMA Record Exists
              ELSE RUN insur\prod\XXXXXCPY.p   where
                   XXXXX = TRIM(PRODUCT.TemplateCode).
*/

DEF PARAMETER BUFFER POLCOM  FOR  POLCOM.
DEF PARAMETER BUFFER PRODUCT FOR  PRODUCT.
DEF PARAMETER BUFFER PRODSTR FOR  PRODSTR.
DEF OUTPUT PARAMETER PI_PolSerNo AS INT    NO-UNDO.
DEF VAR LC_Program               AS CHAR   NO-UNDO.
DEF VAR LI_FromSMANo             AS INT    NO-UNDO.
DEF VAR LI_ToSMANo               AS INT    NO-UNDO.
DEF VAR i                        AS INT    NO-UNDO.
DEF VAR LC_Work                  AS CHAR   NO-UNDO.
DEF VAR LI_Work                  AS INT    NO-UNDO.
DEF VAR LL_Work                  AS LOG    NO-UNDO.
DEF VAR LC_Msg                   AS CHAR   NO-UNDO.
DEF VAR LC_NewList               AS CHAR   NO-UNDO.
DEF VAR LC_Cover                 AS CHAR   NO-UNDO.
DEF VAR LD_NewExpiry             AS DATE   NO-UNDO.
DEF VAR LD_NextPremium           AS DATE   NO-UNDO.
DEF VAR LL_Fraction              AS LOG    NO-UNDO.
DEF VAR LI_PathSeq               AS INT    NO-UNDO.
DEF VAR iRepeat                  AS INT    NO-UNDO.

{incl\sysvar.i}
{incl\GetProg.i}

DEF BUFFER S-POLCOM   FOR POLCOM.
DEF BUFFER B-POLCOM   FOR POLCOM.
DEF BUFFER B-POLATM   FOR POLATM.
DEF BUFFER B-POLSPCL  FOR POLSPCL.
DEF BUFFER B-POLSMA   FOR POLSMA.
DEF BUFFER B-POLSDATA FOR POLSDATA.

COPY-POLICY:
DO TRANSACTION
   ON ERROR  UNDO COPY-POLICY, RETURN "ERROR"
   ON QUIT   UNDO COPY-POLICY, RETURN "ERROR"
   ON ENDKEY UNDO COPY-POLICY, RETURN "ERROR"
   ON STOP   UNDO COPY-POLICY, RETURN "ERROR":
   
   /* For Open Cover Policy we just Copy the First SMA since the 
      rest represents the Certificates */
   ASSIGN LI_FromSMANo = 1
          LI_ToSMANo   = 999999999
          LC_Program = ""
          PI_PolSerNo = -1
          LC_Msg = "".
   
   /**** terry *****/
   IF PRODUCT.ALProduct OR
      (PRODUCT.TemplateCode <> "" AND lookup("no-template", PRODUCT.ProductScope) = 0) THEN DO:
      ASSIGN LC_Program = "insur\prod\" + (IF PRODUCT.ALProduct
                                              THEN "ALP"
                                              ELSE TRIM(PRODUCT.TemplateCode)) + "Cpy.p"
   /*********/
   /*IF PRODUCT.TemplateCode <> "" THEN DO:
      ASSIGN LC_Program = "insur\prod\" + TRIM(PRODUCT.TemplateCode) + "Cpy.p"*/
             LC_Program = GetProgram(LC_Program, GL_Develop).
      IF SEARCH(LC_Program) = ? THEN DO:
         UNDO COPY-POLICY, RETURN "NO-COPYPRG".
      END.
   END.

   CREATE B-POLCOM.
   BUFFER-COPY   POLCOM
            TO B-POLCOM
        ASSIGN B-POLCOM.Pol_SerNo = - ((GI_UserNo * 1000) + INTEGER(GC_Station))
               B-POLCOM.Rec_Type  = "0"
               B-POLCOM.OldSystem = no
               B-POLCOM.Str_No    = PRODUCT.Prod_Str    /* Apply New Strategy */
               LI_Work = INTEGER(SUBSTR(STRING(POLCOM.Policy_Seq,"9999"),1,2)) + 1
               B-POLCOM.Policy_Seq  = LI_Work * 100
               B-POLCOM.Proposal    = POLCOM.Policy_No
               B-POLCOM.PropSigned  = yes
               B-POLCOM.EndPrem     = "*R*"
            /* B-POLCOM.Fac_Share  = 0   Keep Facultative Information???
               B-POLCOM.AB_Ref     = ""
               B-POLCOM.AB_Share   = 0 */
               B-POLCOM.Status_Code = "0"   /* Data Error */
               B-POLCOM.OtherData = STRING(TODAY,"99/99/9999") + "," +
                                    STRING(TIME,"HH:MM") + "," +
                                    GC_Agency + "," +
                                    TRIM(STRING(GI_UserNo)).
   RUN CheckName.
   iRepeat = 0.
   GET-POLSERNO:
   REPEAT:
      FIND LAST S-POLCOM USE-INDEX POLSERNO NO-LOCK NO-ERROR.
      IF AVAILABLE S-POLCOM THEN DO:
         ASSIGN PI_PolSerNo = S-POLCOM.Pol_SerNo + 1.
         ASSIGN B-POLCOM.Pol_SerNo = PI_PolSerNo NO-ERROR.
         IF NOT ERROR-STATUS:ERROR AND
            PI_PolSerNo > 0 THEN LEAVE GET-POLSERNO.
      END.
      iRepeat = iRepeat + 1.
      IF iRepeat > 1000 THEN DO:
         MESSAGE "Something Wrong is taking place!" SKIP(1)
                  "1,000 retries were made to Create" SKIP
                  "a Proposal without Success.!" SKIP(1)
               VIEW-AS ALERT-BOX WARNING
              TITLE "Contention on Policy File".
         PI_PolSerNo = 0.
         UNDO COPY-POLICY, RETURN "CONTENTION".
      END.
   END.      

   FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
   IF AVAILABLE AGENTS THEN DO:
      ASSIGN B-POLCOM.Agt_Area = AGENTS.Agt_Area
             B-POLCOM.Agt_Type = AGENTS.Agt_Type.
      IF B-POLCOM.Agt_Type = "M" THEN DO:
         FIND FIRST AGTPYR WHERE AGTPYR.Agt_Code = POLCOM.Agt_Code
                             AND AGTPYR.Pyr_ID   = PRODSTR.Pyr_ID NO-LOCK NO-ERROR.
         IF AVAILABLE AGTPYR THEN DO:
            ASSIGN B-POLCOM.Level = AGTPYR.Level.
            IF NOT B-POLCOM.Spc_Com OR
               (GC_CoDir <> "SNA" AND POLCOM.OldSystem) THEN DO:
               ASSIGN B-POLCOM.Com1_Rate   = PRODSTR.Com1_Rate 
                      B-POLCOM.Com2_Rate   = PRODSTR.Com2_Rate
                      B-POLCOM.Com2_Period = PRODSTR.Com2_Period
                      B-POLCOM.Com3_Rate   = PRODSTR.Com3_Rate
                      B-POLCOM.Com3_Period = PRODSTR.Com3_Period.
            END.
            ELSE DO:
               IF B-POLCOM.Com1_Rate   = PRODSTR.Com1_Rate AND
                  B-POLCOM.Com2_Rate   = PRODSTR.Com2_Rate AND
                  B-POLCOM.Com2_Period = PRODSTR.Com2_Period AND
                  B-POLCOM.Com3_Rate   = PRODSTR.Com3_Rate AND
                  B-POLCOM.Com3_Period = PRODSTR.Com3_Period THEN
                  ASSIGN B-POLCOM.Spc_Com = no.
            END.
         END.
      END.
      ELSE DO:
         ASSIGN B-POLCOM.Level = "1".
         FIND PYRCATEG WHERE PYRCATEG.Pyr_ID   = PRODSTR.Pyr_ID
                         AND PYRCATEG.Agt_Type = B-POLCOM.Agt_Type NO-LOCK NO-ERROR.
         IF AVAILABLE PYRCATEG THEN DO:
            IF NOT B-POLCOM.Spc_Com OR
               (GC_CoDir <> "SNA" AND POLCOM.OldSystem) THEN DO:
               ASSIGN B-POLCOM.Com1_Rate   = ROUND(PRODSTR.Com1_Rate * PYRCATEG.Com_Pct / 100,2)
                      B-POLCOM.Com2_Rate   = ROUND(PRODSTR.Com2_Rate * PYRCATEG.Com_Pct / 100,2)
                      B-POLCOM.Com2_Period = PRODSTR.Com2_Period
                      B-POLCOM.Com3_Rate   = ROUND(PRODSTR.Com3_Rate * PYRCATEG.Com_Pct / 100,2)
                      B-POLCOM.Com3_Period = PRODSTR.Com3_Period.
            END.
            ELSE DO:
               IF B-POLCOM.Com1_Rate   = ROUND(PRODSTR.Com1_Rate * PYRCATEG.Com_Pct / 100,2) AND
                  B-POLCOM.Com2_Rate   = ROUND(PRODSTR.Com2_Rate * PYRCATEG.Com_Pct / 100,2) AND
                  B-POLCOM.Com2_Period = PRODSTR.Com2_Period AND
                  B-POLCOM.Com3_Rate   = ROUND(PRODSTR.Com3_Rate * PYRCATEG.Com_Pct / 100,2) AND
                  B-POLCOM.Com3_Period = PRODSTR.Com3_Period THEN
                  ASSIGN B-POLCOM.Spc_Com = no.
            END.
         END.
      END.
   END.
   /* Discount */
   IF B-POLCOM.Disc_Type = "2" THEN DO:       /* 1st Year Only on Payment */
      ASSIGN B-POLCOM.Disc_Type = "0"
             B-POLCOM.Disc_Pct = 0
             B-POLCOM.DiscAmt  = 0.
   END.
   ASSIGN LD_NewExpiry = POLCOM.Expiry.
   RUN lib\AddMth.p (INPUT-OUTPUT LD_NewExpiry, 12).
   ASSIGN B-POLCOM.Claim        = no
          B-POLCOM.Inception    = POLCOM.Expiry
          B-POLCOM.Expiry       = LD_NewExpiry
          B-POLCOM.EndInception = POLCOM.Expiry
          B-POLCOM.Endors_No    = 0         /* To be Assigned On Issuance */
          B-POLCOM.Issued       = ?
          B-POLCOM.NbrAmend     = 0
          B-POLCOM.PolicySigned = no
          B-POLCOM.PropSigned   = yes
          B-POLCOM.Status_Date  = TODAY
          B-POLCOM.Und_Yr       = YEAR(POLCOM.Expiry)   /* YEAR(TODAY)*/  /* */
       /* B-POLCOM.User_No      = GI_UserNo     *** Keep Last U/W Info ***
          B-POLCOM.UWLevel      = 0 */
          B-POLCOM.Pay_Frq      = (IF B-POLCOM.Pay_Frq = "S" THEN "Y" ELSE B-POLCOM.Pay_Frq)
          .

   RUN lib\NxtRenew.p (B-POLCOM.Inception, B-POLCOM.Expiry, B-POLCOM.Pay_Frq,
                       OUTPUT LD_NextPremium,
                       OUTPUT LL_Fraction).
   ASSIGN B-POLCOM.Next_Premium = LD_NextPremium.

   /* In case of an OLD SYSTEM Policy, we do not carry over the OLD Covers
      but we create NEW Covers based on the Current Template */
   /*
   IF POLCOM.OldSystem THEN DO:
      RUN CopyFromTemplate.
      IF RETURN-VALUE = "ERROR" THEN
         UNDO COPY-POLICY, RETURN "ERROR".
   END.
   ELSE */ 
   DO:   
      FOR EACH POLATM  WHERE POLATM.Pol_SerNo  = POLCOM.Pol_SerNo 
                         AND POLATM.SMA_No    >= LI_FromSMANo
                         AND POLATM.SMA_No    <= LI_ToSMANo NO-LOCK:
          /* IF Strategy Changed then Check Coverage in NEW TEMPLATE */
          ASSIGN LL_Work = yes.
          IF B-POLCOM.Str_No <> POLCOM.Str_No THEN DO:
             FIND PRODTMPL WHERE PRODTMPL.Product = B-POLCOM.Product
                             AND PRODTMPL.Str_No  = B-POLCOM.Str_No
                             AND PRODTMPL.Cover   = POLATM.Cover NO-LOCK NO-ERROR.
             IF NOT AVAILABLE PRODTMPL THEN DO:
                ASSIGN B-POLCOM.Status_Code = "0".   /* Data Error */
                NEXT.
             END.
          END.
          CREATE B-POLATM.
          BUFFER-COPY   POLATM
                   TO B-POLATM
               ASSIGN B-POLATM.Pol_SerNo  = PI_PolSerNo.

          /********** Check with R/I Path Here **********/
          FIND PRODTMPL WHERE PRODTMPL.Product = B-POLCOM.Product
                          AND PRODTMPL.Str_No  = B-POLCOM.Str_No
                          AND PRODTMPL.Cover   = B-POLATM.Cover NO-LOCK NO-ERROR.
          IF NOT AVAILABLE PRODTMPL THEN DO:
             LC_Msg = LC_Msg + chr(10) +
                      "- TEMPLATE ERROR: Cover [" + B-POLATM.Cover + 
                      "] - Product: " + B-POLCOM.Product + "-" + STRING(B-POLCOM.Str_No,"9999") +
                      " Not Found!".
             NEXT.
          END.
          ELSE DO:
             ASSIGN B-POLATM.Class_Code = PRODTMPL.Class_Code.
                    B-POLATM.Path_Seq   = 0.
          END.    
          RUN insur\GetRISeq.p (PRODTMPL.Class_Code, TODAY, B-POLCOM.Und_Yr, OUTPUT LI_PathSeq).
          IF RETURN-VALUE = "ERROR" THEN DO:
             LC_Msg = LC_Msg + chr(10) +
                      "- NO R/I PATH Found for CoB: " + PRODTMPL.Class_Code.
          END.
          ELSE DO:
             ASSIGN B-POLATM.Class_Code = PRODTMPL.Class_Code
                    B-POLATM.Path_Seq   = LI_PathSeq.
          END.
          /* End of R/I Path Check **********************/
          RUN CoverBasedSpcl (B-POLCOM.Product, B-POLCOM.Pol_SerNo, B-POLATM.Cover).
      END.
      RUN AllwaysIncludeSpcl (B-POLCOM.Product, B-POLCOM.Pol_SerNo).
   END.
   
   FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo 
                      AND POLSPCL.RecType   < "9" NO-LOCK:
       FIND B-POLSPCL WHERE B-POLSPCL.Pol_SerNo = PI_PolSerno /*POLSPCL.Pol_SerNo */
                        AND B-POLSPCL.RecType   = POLSPCL.RecType
                        AND B-POLSPCL.RecNo = POLSPCL.RecNo
                        AND B-POLSPCL.UserDefined = POLSPCL.UserDefined 
                      EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-POLSPCL THEN DO:
          CREATE B-POLSPCL.
          ASSIGN B-POLSPCL.Pol_SerNo = PI_PolSerno /*POLSPCL.Pol_SerNo */
                 B-POLSPCL.RecType   = POLSPCL.RecType
                 B-POLSPCL.RecNo = POLSPCL.RecNo
                 B-POLSPCL.UserDefined = POLSPCL.UserDefined 
                 B-POLSPCL.Details = POLSPCL.Details.
       END.
       /*ELSE DO:
          IF POLSPCL.UserDefined THEN DO:
             BUFFER-COPY   POLSPCL
                      TO B-POLSPCL
                  ASSIGN B-POLSPCL.Pol_SerNo = PI_PolSerNo.
          END.
       END.*/
   END.      

   FOR EACH POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo 
                     AND POLSMA.SMA_No   >= LI_FromSMANo
                     AND POLSMA.SMA_No   <= LI_ToSMANo NO-LOCK:
       CREATE B-POLSMA.
       BUFFER-COPY   POLSMA
                TO B-POLSMA
       ASSIGN B-POLSMA.Pol_SerNo = PI_PolSerNo
              B-POLSMA.TotalLimit = 0
              B-POLSMA.TotalNet   = 0
              B-POLSMA.TotalUsed  = 0
              B-POLSMA.ACardNo    = 0.
       /* Check if All GLOBAL Coverages exist in CURRENT Product Strategy */
       IF B-POLSMA.CoversList <> "" THEN DO:
          ASSIGN LI_Work    = NUM-ENTRIES(B-POLSMA.CoversList, "|")
                 LC_NewList = "".
          DO i = 1 TO LI_Work:
             ASSIGN LC_Work  = ENTRY(i,B-POLSMA.CoversList, "|")
                    LC_Cover = ENTRY(1,LC_Work).
             FIND PRODTMPL WHERE PRODTMPL.Product = PRODUCT.Product
                             AND PRODTMPL.Str_No  = PRODUCT.Prod_Str
                             AND PRODTMPL.Cover   = LC_Cover NO-LOCK NO-ERROR.
             IF AVAILABLE PRODTMPL THEN
                ASSIGN LC_NewList = LC_NewList + "|" + LC_Work.
          END.
          IF LC_NewList <> "" THEN
             ASSIGN B-POLSMA.CoversList = SUBSTR(LC_NewList,2).
       END.
   END.

   FOR EACH POLSDATA WHERE POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo 
                       AND POLSDATA.SMA_No   >= LI_FromSMANo
                       AND POLSDATA.SMA_No   <= LI_ToSMANo NO-LOCK:
       CREATE B-POLSDATA.
       BUFFER-COPY   POLSDATA
                TO B-POLSDATA
       ASSIGN B-POLSDATA.Pol_SerNo = PI_PolSerNo.
   END.      

   IF LC_Program = "" OR POLCOM.Src_of_Bus = "1" THEN DO:
   END.
   ELSE DO:
      RUN VALUE(LC_Program) (POLCOM.Pol_SerNo, PI_PolSerNo, yes).
      IF RETURN-VALUE = "LOCKED" THEN DO:
         LC_Msg = LC_Msg + chr(10) +
                  "- Subject Matter Assured Record was Locked by Another User!".
      END.
      ELSE DO:
         IF RETURN-VALUE = "NOT-FOUND" THEN DO:
            LC_Msg = LC_Msg + chr(10) +
                     "- No Subject Matter Assured Record was Found!".
         END.
      END.
   END.
   
   IF LC_Msg <> "" THEN DO:
      LC_Msg = "RENEWAL ERRORS" + LC_Msg.
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = PI_PolSerNo
                     AND POLSPCL.RecType   = "9"
                     AND POLSPCL.RecNo     = 1 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLSPCL THEN DO:
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo = PI_PolSerNo
                POLSPCL.RecType   = "9"
                POLSPCL.RecNo     = 1
                POLSPCL.UserDefined = yes.
      END.
      ASSIGN POLSPCL.Details = LC_Msg.
             B-POLCOM.Status_Code = "0".

   END.
END.
RETURN "".

PROCEDURE CopyFromTemplate:
DEF VAR LC_Work     AS CHAR     NO-UNDO.

   /* Create POLATM MAIN-Covers */
   CREATE-COVERS:
   FOR EACH PRODTMPL WHERE PRODTMPL.Product = B-POLCOM.Product
                       AND PRODTMPL.Str_No  = PRODUCT.Prod_Str
                       AND PRODTMPL.Main_Cover NO-LOCK:
       RUN insur\GetRISeq.p (PRODTMPL.Class_Code, TODAY, B-POLCOM.Und_Yr, OUTPUT LI_PathSeq).
       IF RETURN-VALUE = "ERROR" THEN DO:
          LC_Msg = LC_Msg + chr(10) + 
                   "- NO R/I PATH Found for CoB: " + PRODTMPL.Class_Code.
          NEXT.
       END.
       
       DO i = 1 TO B-POLCOM.Nbr_Risks:
          CREATE POLATM.
          ASSIGN POLATM.Pol_SerNo  = B-POLCOM.Pol_SerNo
                 POLATM.Cover      = PRODTMPL.Cover
                 POLATM.SMA_No     = i
                 POLATM.Class_Code = PRODTMPL.Class_Code
                 POLATM.Path_Seq   = LI_PathSeq.
       END.
       RUN CoverBasedSpcl (B-POLCOM.Product, B-POLCOM.Pol_SerNo, PRODTMPL.Cover).
       
   END.
      
   RUN AllwaysIncludeSpcl (B-POLCOM.Product, B-POLCOM.Pol_SerNo).
   
RETURN "".
END PROCEDURE.

/* Create POLSPCL with Cover Based  PRODSPCL.IncludeRef = "2" */
PROCEDURE CoverBasedSpcl :
DEF INPUT  PARAMETER PC_Product  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_PolSerNo AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Cover    AS CHAR NO-UNDO.
DEF VAR    LC_Work               AS CHAR NO-UNDO.

FOR EACH PRODSPCL WHERE PRODSPCL.Product = PC_Product 
                    AND PRODSPCL.IncludeRef = "2"  /* Cover Based */
                    AND LOOKUP(PC_Cover, PRODSPCL.CoversList) > 0 NO-LOCK
    BREAK BY PRODSPCL.RecType:
    IF FIRST-OF (PRODSPCL.RecType) THEN DO:
       FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = PI_PolSerNo
                      AND POLSPCL.RecType     = PRODSPCL.RecType
                      AND POLSPCL.RecNo       = 1 
                      AND POLSPCL.UserDefined = no NO-LOCK NO-ERROR.
       LC_WORK = (IF AVAILABLE POLSPCL THEN POLSPCL.Details ELSE "").
    END.
    IF LOOKUP(PRODSPCL.GCondRef, LC_Work) = 0 THEN
       LC_WORK = LC_WORK + "," + PRODSPCL.GCondRef.
    IF LAST-OF (PRODSPCL.RecType) THEN DO:
       FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = PI_PolSerNo
                      AND POLSPCL.RecType     = PRODSPCL.RecType
                      AND POLSPCL.RecNo       = 1 
                      AND POLSPCL.UserDefined = no EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE POLSPCL THEN DO:
          CREATE POLSPCL.
          ASSIGN POLSPCL.Pol_SerNo   = PI_PolSerNo
                 POLSPCL.RecType     = PRODSPCL.RecType
                 POLSPCL.RecNo       = 1
                 POLSPCL.UserDefined = no
                 POLSPCL.Details     = "".
       END.
       ASSIGN POLSPCL.Details = (IF SUBSTR(LC_Work,1,1) = "," THEN SUBSTR(LC_WORK,2) ELSE LC_Work).
    END.
END.

RETURN "".
END PROCEDURE.

PROCEDURE AllwaysIncludeSpcl :
DEF INPUT  PARAMETER PC_Product  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_PolSerNo AS INT  NO-UNDO.
DEF VAR    LC_Work               AS CHAR NO-UNDO.

FOR EACH PRODSPCL WHERE PRODSPCL.Product = PC_Product 
                    AND PRODSPCL.IncludeRef = "1" NO-LOCK
    BREAK BY PRODSPCL.RecType:
    IF FIRST-OF (PRODSPCL.RecType) THEN DO:
       LC_WORK = "".
    END.
    LC_WORK = LC_WORK + "," + PRODSPCL.GCondRef.
    IF LAST-OF (PRODSPCL.RecType) THEN DO:
       FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = PI_PolSerNo
                      AND POLSPCL.RecType     = PRODSPCL.RecType
                      AND POLSPCL.RecNo       = 1 
                      AND POLSPCL.UserDefined = no 
                    EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE POLSPCL THEN DO:
          CREATE POLSPCL.
          ASSIGN POLSPCL.Pol_SerNo   = PI_PolSerNo
                 POLSPCL.RecType     = PRODSPCL.RecType
                 POLSPCL.RecNo       = 1
                 POLSPCL.UserDefined = no
                 POLSPCL.Details     = "".
       END.
       ASSIGN POLSPCL.Details = (IF POLSPCL.Details <> "" THEN "," ELSE "") +
                                SUBSTR(LC_WORK,2).
    END.
END.

RETURN "".
END PROCEDURE.

PROCEDURE CheckName:

    DEF VAR LC_PName     AS CHAR NO-UNDO.
    DEF VAR LC_Title    AS CHAR NO-UNDO.
    
    FIND Persons WHERE Persons.Pin = B-Polcom.Pin NO-LOCK NO-ERROR.
    IF NOT AVAIL Persons THEN RETURN "Error".

    RUN lib\GetShort.p("TITLE",Persons.Per_title,Persons.Cor_Lang,NO,OUTPUT LC_Title).
    IF RETURN-VALUE = "ERROR" THEN LC_Title = "".

    ASSIGN LC_PName = LC_Title + " " + {incl\FullName.i}.
    
    IF TRIM(LC_PName) <> TRIM(B-Polcom.PolicyName) AND SUBSTR(B-Polcom.PolicyName,LENGTH(B-Polcom.PolicyName),1) <> CHR(32) THEN DO :
        ASSIGN B-Polcom.PolicyName = TRIM(LC_PName) .
    END.

RETURN "".

END PROCEDURE.

/* eof insur\RenewPol.p */
