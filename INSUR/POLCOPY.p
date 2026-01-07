/*   File: insur\PolCopy.p
  Purpose: Copy Policy Tree
    Notes: IF PRODUCT.TemplateCode  is Empty then
              THEN No SMA Record Exists
              ELSE RUN insur\prod\XXXXXCPY.p   where
                   XXXXX = TRIM(PRODUCT.TemplateCode).
*/

DEF PARAMETER BUFFER POLCOM FOR  POLCOM.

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
DEF VAR LI_PathSeq               AS INT    NO-UNDO.
DEF VAR iRepeat                  AS INT    NO-UNDO.
DEF VAR cnt                      AS INT    NO-UNDO.

{incl\sysvar.i}
{incl\GetProg.i}

DEF BUFFER S-POLCOM   FOR POLCOM.
DEF BUFFER B-POLCOM   FOR POLCOM.
DEF BUFFER B-POLATM   FOR POLATM.
DEF BUFFER B-POLSPCL  FOR POLSPCL.
DEF BUFFER B-POLSMA   FOR POLSMA.
DEF BUFFER B-POLSDATA FOR POLSDATA.


DEF BUFFER B-FLEETDET FOR FLEETDET.
DEF BUFFER B-FLEETPOL FOR FLEETPOL.
DEF BUFFER B-PRODSTR  FOR PRODSTR.
DEF BUFFER S-PRODSTR  FOR PRODSTR.
DEF BUFFER B-PRODTRF  FOR PRODTRF.

COPY-POLICY:
DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR 1"
   ON QUIT   UNDO, RETURN "ERROR 2"
   ON ENDKEY UNDO, RETURN "ERROR 3"
   ON STOP   UNDO, RETURN "ERROR 4":
 
   FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".

   /* For Open Cover Policy we just Copy the First SMA since the 
      rest represents the Certificates */
   ASSIGN LI_FromSMANo = 1
          LI_ToSMANo   = (IF PRODUCT.Open_Cover THEN 1 ELSE 999999999)
          LC_Program = "".
   IF PRODUCT.ALProduct OR
      (PRODUCT.TemplateCode <> "" AND lookup("no-template", PRODUCT.ProductScope) = 0) THEN DO:
      ASSIGN LC_Program = "insur\prod\" + (IF PRODUCT.ALProduct
                                              THEN "ALP"
                                              ELSE TRIM(PRODUCT.TemplateCode)) + "Cpy.p"
             LC_Program = GetProgram(LC_Program, GL_Develop).
      /*IF SEARCH(LC_Program) = ? THEN DO:
         MESSAGE "Copy Program for Product SMA" SKIP
                 "is Not Found - Cannot Copy Policy"
            VIEW-AS ALERT-BOX ERROR.
         UNDO COPY-POLICY, RETURN "NO-COPYPRG".
      END.*/
   END.

   CREATE B-POLCOM.
   BUFFER-COPY   POLCOM
            TO B-POLCOM 
   
        ASSIGN B-POLCOM.Pol_SerNo = - ((GI_UserNo * 1000) + INTEGER(GC_Station))
               B-POLCOM.Rec_Type  = "0"
               B-POLCOM.Policy_Seq = POLCOM.Policy_Seq + (IF PRODUCT.ALProduct THEN 1 ELSE 0)
               B-POLCOM.OldSystem = no
               B-POLCOM.Fac_Share = (IF NOT product.alproduct THEN 0 ELSE POLCOM.Fac_Share)
               /* B-POLCOM.AB_Ref    = ""
               B-POLCOM.AB_Share  = 0 */      
               B-POLCOM.Str_No    = (IF (POLCOM.OldSystem AND LC_Program = "" AND NOT PRODUCT.Long_Term)
                                        THEN PRODUCT.Prod_Str
                                        ELSE POLCOM.Str_No).

   RUN CheckName. /*celine*/
   IF NUM-ENTRIES(B-polcom.uwreq,",") > 1 AND POLCOM.Status_Code = "A" THEN  do:
       cnt = LENGTH(ENTRY(1,B-POLCOM.UWREQ,",")).
       ENTRY(2,B-POLCOM.UWREQ,",") = FILL("N",cnt).
   END.
   IF NUM-ENTRIES(B-polcom.uwreq,",") > 2 AND POLCOM.Status_Code = "A" THEN  do:
       cnt = LENGTH(ENTRY(3,B-POLCOM.UWREQ,",")).
       ENTRY(4,B-POLCOM.UWREQ,",") = FILL("N",cnt).
   END.
   IF POLCOM.Status_Code = "A" AND B-POLCOM.UWREQ = "" THEN DO:
      ASSIGN B-POLCOM.UWREQ = ",,,".
   END.
   IF POLCOM.CancelReason = "Simulation" THEN DO:
       ASSIGN B-POLCOM.Pol_SerNo = - ((GI_UserNo * 10000) + INTEGER(GC_Station))
              PI_PolSerNo = B-POLCOM.Pol_SerNo.
              /*B-POLCOM.POLICY_NO = 90000000 + B-POLCOM.POLICY_NO.*/
   END.
   ELSE DO:
       iRepeat = 0.
       GET-POLSERNO:
       REPEAT:
          FIND LAST S-POLCOM USE-INDEX POLSERNO NO-LOCK NO-ERROR.
          IF AVAILABLE S-POLCOM THEN DO:
             ASSIGN PI_PolSerNo  = S-POLCOM.Pol_SerNo + 1.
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
   END.

   IF POLCOM.Src_of_Bus = "0" THEN DO:
      IF (POLCOM.OldSystem OR 
         (PRODUCT.Prod_Str <> B-POLCOM.Str_No AND 
          NOT PRODUCT.Long_Term AND POLCOM.STATUS_CODE <> "A")) AND /*ELIE*/
          LC_Program = "" THEN DO:
         ASSIGN B-POLCOM.Str_No = PRODUCT.Prod_Str.
         FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
         IF NOT AVAILABLE AGENTS THEN UNDO, RETURN "NO-AGENT".
         ASSIGN B-POLCOM.Agt_Area = AGENTS.Agt_Area
                B-POLCOM.Agt_Type = AGENTS.Agt_Type.
         IF B-POLCOM.Agt_Type = "M" THEN DO:
           FIND FIRST AGTPYR WHERE AGTPYR.Agt_Code = POLCOM.Agt_Code
                               AND AGTPYR.Pyr_ID   = PRODSTR.Pyr_ID NO-LOCK NO-ERROR.
           /* IF NOT AVAILABLE AGTPYR THEN UNDO, RETURN "NO-PYRAMID". */
           IF NOT AVAILABLE AGTPYR THEN DO:
              MESSAGE "Agent Not Found in Pyramid:" PRODSTR.Pyr_ID SKIP(1)
                      "Special Commission was Applied."
                 VIEW-AS ALERT-BOX INFORMATION.
              ASSIGN B-POLCOM.Spc_Com = yes.
           END.
           ELSE DO:
              ASSIGN B-POLCOM.Level = AGTPYR.Level.
              IF NOT B-POLCOM.Spc_Com OR
                 POLCOM.OldSystem THEN
                 ASSIGN B-POLCOM.Com1_Rate   = PRODSTR.Com1_Rate 
                        B-POLCOM.Com2_Rate   = PRODSTR.Com2_Rate
                        B-POLCOM.Com2_Period = PRODSTR.Com2_Period
                        B-POLCOM.Com3_Rate   = PRODSTR.Com3_Rate
                        B-POLCOM.Com3_Period = PRODSTR.Com3_Period.
              END.
         END.
         ELSE DO:
           ASSIGN B-POLCOM.Level = "1".
           FIND PYRCATEG WHERE PYRCATEG.Pyr_ID   = PRODSTR.Pyr_ID
                           AND PYRCATEG.Agt_Type = B-POLCOM.Agt_Type NO-LOCK NO-ERROR.
           IF NOT AVAILABLE PYRCATEG THEN UNDO, RETURN "NO-PYRKTEG".
           IF NOT B-POLCOM.Spc_Com OR
              POLCOM.OldSystem THEN
              ASSIGN B-POLCOM.Com1_Rate   = ROUND(PRODSTR.Com1_Rate * PYRCATEG.Com_Pct / 100, 2)
                     B-POLCOM.Com2_Rate   = ROUND(PRODSTR.Com2_Rate * PYRCATEG.Com_Pct / 100, 2)
                     B-POLCOM.Com2_Period = PRODSTR.Com2_Period
                     B-POLCOM.Com3_Rate   = ROUND(PRODSTR.Com3_Rate * PYRCATEG.Com_Pct / 100, 2)
                     B-POLCOM.Com3_Period = PRODSTR.Com3_Period.
         END.
      END.
   END.

   /* Is it a Fleet Member */
   FIND FLEETDET WHERE FLEETDET.Rec_Type  = POLCOM.Rec_Type
                   AND FLEETDET.Product   = POLCOM.Product
                   AND FLEETDET.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF AVAILABLE FLEETDET THEN DO:
      FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = FLEETDET.Pol_SerNo 
                      AND FLEETPOL.FleetSeq  = FLEETDET.FleetSeq NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETPOL THEN 
         UNDO COPY-POLICY, RETURN "MAIN-FLEET-MISSING".
      IF FLEETPOL.PIN <> 1 THEN DO:
         FIND S-POLCOM WHERE S-POLCOM.Rec_Type = "1"
                         AND S-POLCOM.Product = FLEETPOL.Product
                         AND S-POLCOM.Policy_No = FLEETPOL.Policy_No NO-LOCK NO-ERROR.
         IF NOT AVAILABLE S-POLCOM THEN 
            UNDO COPY-POLICY, RETURN "MAIN-FLEET-NO-POLCOM".
      END.
      CREATE B-FLEETDET.
      BUFFER-COPY   FLEETDET
               TO B-FLEETDET
           ASSIGN B-FLEETDET.Rec_Type  = "0".  /* Proposal */
      ASSIGN B-POLCOM.Str_No = POLCOM.Str_No.
   END.

   /* In case of an OLD SYSTEM Policy, we do not carry over the OLD Covers
      but we create NEW Covers based on the Current Template 
      UNLESS IT IS AN OLD LONG TERM CONTRACT */
   IF POLCOM.OldSystem AND 
      NOT PRODUCT.Long_Term THEN DO:
      RUN CopyFromTemplate.
      IF RETURN-VALUE = "ERROR" THEN
         UNDO COPY-POLICY, RETURN "ERROR 5".
   END.
   ELSE DO:
      FOR EACH POLATM  WHERE POLATM.Pol_SerNo  = POLCOM.Pol_SerNo 
                         AND POLATM.SMA_No    >= LI_FromSMANo
                         AND POLATM.SMA_No    <= LI_ToSMANo NO-LOCK:
          /* IF Strategy Changed then Check Coverage in NEW TEMPLATE */
          ASSIGN LL_Work = yes.
          IF B-POLCOM.Str_No <> POLCOM.Str_No THEN DO:
             FIND PRODTMPL WHERE PRODTMPL.Product = B-POLCOM.Product
                             AND PRODTMPL.Str_No  = B-POLCOM.Str_No
                             AND PRODTMPL.Cover   = POLATM.Cover NO-LOCK NO-ERROR.
             LL_Work = (AVAILABLE PRODTMPL).
          END.
          IF LL_Work THEN DO:
             CREATE B-POLATM.
             BUFFER-COPY   POLATM
                      TO B-POLATM
                  ASSIGN B-POLATM.Pol_SerNo = PI_PolSerNo.
          END.
          ELSE DO:
             NEXT.
          END.
          /********** Check with R/I Path Here **********/
          FIND PRODTMPL WHERE PRODTMPL.Product = B-POLCOM.Product
                          AND PRODTMPL.Str_No  = B-POLCOM.Str_No
                          AND PRODTMPL.Cover   = B-POLATM.Cover NO-LOCK NO-ERROR.
          IF NOT AVAILABLE PRODTMPL THEN DO:
             LC_Msg = "*** TEMPLATE ERROR - Cover [" + B-POLATM.Cover + 
                      "] - Product: " + B-POLCOM.Product + "-" + STRING(B-POLCOM.Str_No,"9999") +
                      " Not Found! ***".
             RUN SysLog IN DQ-LIB1 (LC_Msg).
             MESSAGE LC_Msg SKIP(1)
                     "Cannot Proceed - Check with Products Administrator." SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             UNDO COPY-POLICY, RETURN "ERROR 6".          
          END.
          RUN insur\GetRISeq.p (PRODTMPL.Class_Code, TODAY, B-POLCOM.Und_Yr, OUTPUT LI_PathSeq).
          IF RETURN-VALUE = "ERROR" THEN DO:
             LC_Msg = "*** AMENDMENT ERROR - NO R/I PATH Found for CoB [" + PRODTMPL.Class_Code + 
                      "] - PIN: " + TRIM(String(B-POLCOM.PIN,">>>>>>>9")) + " Policy: " + B-POLCOM.Product +
                      "/" + TRIM(STRING(B-POLCOM.Policy_No,">>>>>>>>")) + " ***".
             RUN SysLog IN DQ-LIB1 (LC_Msg).
             MESSAGE "No R/I Path was Found for Class [" + PRODTMPL.Class_Code + "]" SKIP(1)
                     "Cannot Proceed - Check with Products Administrator." SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             IF GL_Develop THEN NEXT.
             ELSE 
                UNDO COPY-POLICY, RETURN "ERROR 7".
          END.
          ASSIGN B-POLATM.Class_Code = PRODTMPL.Class_Code
                 B-POLATM.Path_Seq   = LI_PathSeq.
          /* End of R/I Path Check **********************/
          RUN CoverBasedSpcl (B-POLCOM.Product, B-POLCOM.Pol_SerNo, B-POLATM.Cover).
      END.
      RUN AllwaysIncludeSpcl (B-POLCOM.Product, B-POLCOM.Pol_SerNo).
   END.

   /* Copy User-Defined Records Only */
   FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo 
                      AND POLSPCL.RecType   < "9" NO-LOCK:
       FIND B-POLSPCL WHERE B-POLSPCL.Pol_SerNo = PI_PolSerNo 
                        AND B-POLSPCL.RecType   = POLSPCL.RecType
                        AND B-POLSPCL.RecNo     = POLSPCL.RecNo
                        AND B-POLSPCL.UserDefined = POLSPCL.UserDefined NO-LOCK NO-ERROR.
       IF NOT AVAILABLE B-POLSPCL THEN DO:
       CREATE B-POLSPCL.
       BUFFER-COPY   POLSPCL
                TO B-POLSPCL
       ASSIGN B-POLSPCL.Pol_SerNo = PI_PolSerNo.
   END.      
   END.      

   RUN ManuallyIncludedSpcl (B-POLCOM.Product, B-POLCOM.Pol_SerNo).
   FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo 
                      AND POLSPCL.RecType   = "T" NO-LOCK:
       FIND B-POLSPCL WHERE B-POLSPCL.Pol_SerNo = PI_PolSerNo 
                        AND B-POLSPCL.RecType   = POLSPCL.RecType
                        AND B-POLSPCL.RecNo     = POLSPCL.RecNo
                        AND B-POLSPCL.UserDefined = POLSPCL.UserDefined NO-LOCK NO-ERROR.
       IF NOT AVAILABLE B-POLSPCL THEN DO:
           CREATE B-POLSPCL.
           BUFFER-COPY   POLSPCL
                    TO B-POLSPCL
           ASSIGN B-POLSPCL.Pol_SerNo = PI_PolSerNo.
       END.      
   END.      
   FOR EACH POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo 
                     AND POLSMA.SMA_No   >= LI_FromSMANo
                     AND POLSMA.SMA_No   <= LI_ToSMANo NO-LOCK:
       CREATE B-POLSMA.
       BUFFER-COPY   POLSMA
                TO B-POLSMA
       ASSIGN B-POLSMA.Pol_SerNo  = PI_PolSerNo
              B-POLSMA.TotalLimit = 0
              B-POLSMA.TotalUsed  = 0
           /* B-POLSMA.TotalNet   = 0
              B-POLSMA.ACardNo    = 0 */
              .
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

   IF LC_Program = "" OR B-POLCOM.Src_of_Bus = "1" THEN RETURN "".
   IF POLCOM.CancelReason = "Simulation" THEN DO:
      ASSIGN B-POLCOM.Policy_Seq = (INTEGER(B-POLCOM.Policy_Seq / 100) * 100) + 90.
   END.
   IF NOT PRODUCT.ALPRODUCT THEN ASSIGN B-POLCOM.Policy_Seq = B-POLCOM.Policy_Seq + 1.
   RUN VALUE(LC_Program) (POLCOM.Pol_SerNo, PI_PolSerNo, yes).

   IF RETURN-VALUE = "LOCKED" THEN DO:
      MESSAGE "Record is Locked by Another User" SKIP
              "Please, Try Sometimes Later."
         VIEW-AS ALERT-BOX ERROR.
      UNDO COPY-POLICY, RETURN "ERROR 8".
   END.
   ELSE DO:
      /*IF RETURN-VALUE = "NOT-FOUND" THEN DO:*/
      IF RETURN-VALUE <> "" THEN DO:
         IF ENTRY(1,RETURN-VALUE,":") = "T" THEN DO:
             MESSAGE RETURN-VALUE.
             RETURN "error 9.1".
         END.
         ELSE DO:
             MESSAGE "No Subject Matter Assured Record was Found! " RETURN-VALUE 
                VIEW-AS ALERT-BOX ERROR.
             UNDO COPY-POLICY, RETURN "ERROR 9".
         END.
      END.
   END.
   ASSIGN B-POLCOM.Policy_Seq = B-POLCOM.Policy_Seq - 1.
   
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
          LC_Msg = "*** AMENDMENT ERROR - NO R/I PATH Found for CoB [" + PRODTMPL.Class_Code + 
                   "] - PIN: " + TRIM(String(B-POLCOM.PIN,">>>>>>>9")) + " Policy: " + B-POLCOM.Product +
                   "/" + TRIM(STRING(B-POLCOM.Policy_No,">>>>>>>>")) + " ***".
          RUN SysLog IN DQ-LIB1 (LC_Msg).
          MESSAGE "No R/I Path was Found for Class [" + PRODTMPL.Class_Code + "]" SKIP(1)
                  "Cannot Proceed - Check with Products Administrator." SKIP(1)
             VIEW-AS ALERT-BOX ERROR.
          IF GL_Develop THEN NEXT.
          ELSE 
             UNDO CREATE-COVERS, RETURN "ERROR 10".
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

   /* Create Beneficiary Clause if Required */
   IF PRODUCT.Beneficiary AND 
      NOT POLCOM.OldSystem THEN DO:
      IF NOT CAN-FIND(FIRST POLSPCL WHERE POLSPCL.Pol_SerNo   = B-POLCOM.Pol_SerNo
                                      AND POLSPCL.RecType     = "8"
                                      AND POLSPCL.RecNo       = 1 NO-LOCK) THEN DO:
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo   = B-POLCOM.Pol_SerNo
                POLSPCL.RecType     = "8"
                POLSPCL.RecNo       = 1
                POLSPCL.UserDefined = yes
                POLSPCL.Details     = "".
      END.
   END.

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

PROCEDURE ManuallyIncludedSpcl :
DEF INPUT  PARAMETER PC_Product  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_PolSerNo AS INT  NO-UNDO.
DEF VAR    LC_Work               AS CHAR NO-UNDO.
DEF VAR    cEntry                AS CHAR NO-UNDO.
DEF VAR    i                     AS INT  NO-UNDO.
DEF VAR    LC_Append             AS CHAR NO-UNDO.

FOR EACH PRODSPCL WHERE PRODSPCL.Product = PC_Product 
                    AND PRODSPCL.IncludeRef = "0" NO-LOCK
    BREAK BY PRODSPCL.RecType:
    IF FIRST-OF (PRODSPCL.RecType) THEN DO:
       LC_WORK = "".
    END.
    LC_WORK = LC_WORK + "," + PRODSPCL.GCondRef.
    IF LAST-OF (PRODSPCL.RecType) AND
       LC_Work <> "" THEN DO:
       ASSIGN LC_Append = ""
              LC_Work = SUBSTR(LC_Work,2).
       FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                      AND POLSPCL.RecType     = PRODSPCL.RecType
                      AND POLSPCL.RecNo       = 1 
                      AND POLSPCL.UserDefined = no NO-LOCK NO-ERROR.
       IF AVAILABLE POLSPCL THEN DO:
          DO i = 1 TO NUM-ENTRIES(LC_Work):
             cEntry = ENTRY(i, LC_Work).
             IF LOOKUP(cEntry, POLSPCL.Details) > 0 THEN
                LC_Append = LC_Append + "," + cEntry.
          END.
          IF LC_Append <> "" THEN
             LC_Append = SUBSTR(LC_Append,2).
       END.
       ELSE DO:
          LC_Append = "".
       END.
       IF LC_Append <> "" THEN DO:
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
          DO i = 1 TO NUM-ENTRIES(LC_Append):
             cEntry = ENTRY(i, LC_Append).
             IF LOOKUP(cEntry, POLSPCL.Details) = 0 THEN DO:
                ASSIGN POLSPCL.Details = POLSPCL.Details + "," + cEntry.
             END.
          END.
          IF SUBSTR(POLSPCL.Details,1,1) = "," THEN
             ASSIGN POLSPCL.Details = SUBSTR(POLSPCL.Details,2).
       END.
    END.
END.
RETURN "".
END PROCEDURE.


PROCEDURE CheckName:

DEF VAR LC_Name     AS CHAR NO-UNDO.
DEF VAR LC_Title    AS CHAR NO-UNDO.

FIND Persons WHERE Persons.Pin = B-Polcom.Pin NO-LOCK NO-ERROR.
IF NOT AVAIL Persons THEN RETURN "Error".

RUN lib\GetShort.p("TITLE",Persons.Per_title,Persons.Cor_Lang,NO,OUTPUT LC_Title).
IF RETURN-VALUE <> "" THEN LC_Title = "".

ASSIGN LC_Name = LC_Title + " " + {incl\FullName.i}.
      
IF TRIM(LC_Name) <> TRIM(B-Polcom.PolicyName) AND SUBSTR(B-Polcom.PolicyName,LENGTH(B-Polcom.PolicyName),1)  <>  CHR(32) THEN DO :
            ASSIGN B-Polcom.PolicyName = TRIM (LC_Name) .
END.

RETURN "".

END PROCEDURE.  

/* eof insur\PolCopy.p */
