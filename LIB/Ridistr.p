/*  File: lib\RIDistr.p
 Purpose: R/I Distribution
    Call: RUN lib\RIDistr.p (PD_UWDate, PI_PolSerNo,
                             PC_Class,
                             PI_Seq,
                             PD_SAR,
                             PC_SARCur,
                             PI_RiskNo,
                             PC_Source,
                             PI_RetPct,
                             PD_FacCeded,
                             INPUT-OUTPUT PC_FoStatus,
                             INPUT-OUTPUT PC_PathRisk,
                             OUTPUT PC_DistList).

    RETURN-VALUE:   ARGUMENT    - Invalid Passed Argument
                    RIPATH      - RIPATH Not Found
                    RIPTHRSK    - R/I Path Risk Not Found
                    RISK-C/Y    - Risk C/Y Rate not Found
                    PATH-C/Y    - R/I Path C/Y Rate not Found
                    MORE-FAC    - Needs More Facultative.
*/

DEF INPUT  PARAMETER PD_UWDate   AS DATE   NO-UNDO.
DEF INPUT  PARAMETER PI_PolSerNo AS INT    NO-UNDO.
DEF INPUT  PARAMETER PC_Class    AS CHAR   NO-UNDO.
DEF INPUT  PARAMETER PI_Seq      AS INT    NO-UNDO.
DEF INPUT  PARAMETER PD_SAR      AS DEC    NO-UNDO.
DEF INPUT  PARAMETER PC_SARCur   AS CHAR   NO-UNDO.
DEF INPUT  PARAMETER PI_RiskNo   AS INT    NO-UNDO.
DEF INPUT  PARAMETER PC_Source   AS CHAR   NO-UNDO.
DEF INPUT  PARAMETER PI_RetPct   AS INT    NO-UNDO.
DEF INPUT  PARAMETER PD_FacCeded AS DEC    NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_FoStatus AS CHAR   NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_PathRisk AS CHAR   NO-UNDO.
DEF OUTPUT PARAMETER PC_DistList AS CHAR   NO-UNDO.

DEF VAR i              AS INT           NO-UNDO.
DEF VAR j              AS INT           NO-UNDO.
DEF VAR LI_Work        AS INT           NO-UNDO.
DEF VAR LC_Error       AS CHAR          NO-UNDO.
DEF VAR LD_SARCYRate   AS DEC           NO-UNDO.
DEF VAR LD_PathCYRate  AS DEC           NO-UNDO.
DEF VAR LD_CYRatio     AS DEC           NO-UNDO.
DEF VAR LD_SumAtRisk   AS DEC           NO-UNDO.
DEF VAR LD_SourceRatio AS DEC           NO-UNDO.
DEF VAR LD_UWEvalRatio AS DEC           NO-UNDO.
DEF VAR LD_FacobRatio  AS DEC           NO-UNDO.
DEF VAR LD_FacobLimit  AS DEC           NO-UNDO.
DEF VAR LD_QShareSAR   AS DEC           NO-UNDO.
DEF VAR LD_RemainSAR   AS DEC           NO-UNDO.
DEF VAR LD_SurplusSAR  AS DEC  EXTENT 3 NO-UNDO.
DEF VAR LD_FacobSAR    AS DEC  EXTENT 3 NO-UNDO.
DEF VAR LD_FacultSAR   AS DEC           NO-UNDO.
DEF VAR LD_TotalSAR    AS DEC           NO-UNDO.
DEF VAR LD_Diff        AS DEC           NO-UNDO.
DEF VAR LC_FoStatus    AS CHAR EXTENT 3 NO-UNDO.

DEF VAR LD_SARQShare   AS DEC           NO-UNDO.
DEF VAR LD_QSFillPct   AS DEC           NO-UNDO.
DEF VAR cEQCover AS CHAR NO-UNDO.
DEF VAR LL_CheckEQ AS LOG NO-UNDO.
DEF VAR dEQSI AS DEC NO-UNDO.
DEF VAR LD_EQFacPct AS DEC NO-UNDO.
DEF VAR dTTYEQShare AS DEC NO-UNDO.
DEF VAR dFacPct AS DEC NO-UNDO.
DEF VAR dShieldLimit AS DEC NO-UNDO.
DEF VAR dTotTTYLimit AS DEC NO-UNDO.
DEF VAR dMaxEQLimit  AS DEC NO-UNDO.
DEF VAR dFacCeded  AS DEC NO-UNDO.
DEF VAR cEQLog AS CHAR NO-UNDO.

IF PD_SAR <=0 OR
   dFacCeded > PD_SAR OR  
   (PI_RetPct < 0 OR PI_RetPct > 100) OR
   (PC_Source <> "0" AND PC_Source <> "1") OR 
   PD_UWDate = ? OR
   PD_UWDate > TODAY THEN 
   RETURN "ARGUMENT".

ASSIGN cEQCover = ""  LL_CheckEQ = no  LD_EQFacPct = 0
       LC_Error = ""  cEQLog = ""  dFacCeded = PD_FacCeded
       LD_FacultSAR = 0
       LD_QShareSAR = 0
       LD_SurplusSAR = 0
       LD_FacobSAR = 0
       PC_DistList = "0,0,0,0,0,0,0,0"
       LC_FoStatus[1] = SUBSTR(PC_FoStatus,1,1)
       LC_FoStatus[2] = SUBSTR(PC_FoStatus,2,1)
       LC_FoStatus[3] = SUBSTR(PC_FoStatus,3,1).

FIND CLOFBUS WHERE CLOFBUS.Class_Code = PC_Class NO-LOCK NO-ERROR.
IF NOT AVAILABLE CLOFBUS THEN RETURN "CLOFBUS".
IF CLOFBUS.EQRisks THEN DO:
   RUN lib\GetParam.p ("_SYSTEM.INI", "RI-EQ-COVER", OUTPUT cEQCover).
   IF RETURN-VALUE <> "" OR
      cEQCover = "" THEN LL_CheckEQ = no.
   ELSE 
      LL_CheckEQ = yes.
END.

FIND RIPATH   WHERE RIPATH.Class_Code   = PC_Class
                AND RIPATH.Path_Seq     = PI_Seq NO-LOCK NO-ERROR.
IF NOT AVAILABLE RIPATH THEN RETURN "RIPATH".
/* Compute Sum at Risk in Path C/Y */
IF PC_SARCur = RIPATH.Path_Cur THEN 
   ASSIGN LD_SumAtRisk  = PD_SAR
          LD_SARCYRate  = 1
          LD_PathCYRate = 1
          LD_CYRatio    = 1.
ELSE DO:
   RUN lib\GetCYRat.p (PD_UWDate, PC_SARCur,       OUTPUT LD_SARCYRate).
   IF RETURN-VALUE <> "" THEN RETURN "RISK-C/Y".
   RUN lib\GetCYRat.p (PD_UWDate, RIPATH.Path_Cur, OUTPUT LD_PathCYRate).
   IF RETURN-VALUE <> "" THEN RETURN "PATH-C/Y".
   ASSIGN LD_SumAtRisk = ROUND((PD_SAR * LD_SARCYRate / LD_PathCYRate),0)
          LD_CYRatio   = LD_PathCYRate / LD_SARCYRate.
END.

/* Check Earthquake Limit if Required */
IF LL_CheckEQ THEN DO:
   dFacPct = ROUND(dFacCeded * 100 / PD_SAR,2).
   FOR EACH POLATM WHERE POLATM.Pol_SerNo = PI_PolSerNo
                     AND POLATM.Cover = cEQCover NO-LOCK,
       EACH POLSMA WHERE POLSMA.Pol_SerNo = PI_PolSerNo 
                     AND POLSMA.SMA_No = POLATM.SMA_No
                     AND SUBSTR(POLSMA.Loc_Code,1,1) > "0" NO-LOCK:
       IF RIPATH.EQLevel = "0" THEN
          FIND FIRST RIEQLIM WHERE RIEQLIM.Class_Code = RIPATH.Class_Code
                               AND RIEQLIM.Path_Seq = RIPATH.Path_Seq NO-LOCK NO-ERROR.
       ELSE
          FIND RIEQLIM WHERE RIEQLIM.Class_Code = RIPATH.Class_Code
                         AND RIEQLIM.Path_Seq = RIPATH.Path_Seq 
                         AND RIEQLIM.Loc_Code = SUBSTR(POLSMA.Loc_Code,1,INTEGER(RIPATH.EQLevel))
                          NO-LOCK NO-ERROR.
       IF AVAILABLE RIEQLIM THEN DO:
          ASSIGN dEQSI = ROUND(POLATM.SI_Amt * LD_SARCYRate / LD_PathCYRate, 0)
                 dTTYEQShare = ROUND(dEQSI * (100 - dFacPct) / 100,0).
          FIND EQXPOSUR WHERE EQXPOSUR.Class_Code = RIPATH.Class_Code
                          AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq
                          AND EQXPOSUR.Loc_Code = RIEQLIM.Loc_Code NO-LOCK NO-ERROR.
          IF AVAILABLE EQXPOSUR THEN DO:
             ASSIGN dShieldLimit = ROUND(RIEQLIM.EQLimit * RIEQLIM.ShieldPct / 100,0)
                    dTotTTYLimit = EQXPOSUR.TreatyShare + dTTYEQShare.
             IF dTotTTYLimit > dShieldLimit THEN DO:
                ASSIGN dMaxEQLimit = dShieldLimit - EQXPOSUR.TreatyShare
                       LD_EQFacPct = MAXIMUM(LD_EQFacPct, ROUND(dMaxEQLimit * 100 / POLATM.SI_Amt,1))
                       cEQLog = cEQLog + chr(10) + TRIM(STRING(POLATM.SMA_No)) + 
                                ") Risk# " + TRIM(STRING(POLATM.SMA_No)) + " Earthquake S/I: " + TRIM(STRING(dEQSI,">>>,>>>,>>>,>>9")) + chr(10) +
                                "     R/I Path Share: " + TRIM(STRING(dTTYEQShare,">>>,>>>,>>>,>>9")) + 
                                      " (Limit: " + TRIM(STRING(RIEQLIM.EQLimit,">>>,>>>,>>>,>>9")) + " Shielded at: " + TRIM(STRING(RIEQLIM.ShieldPct,">>9%")) + ")" + chr(10) +
                                "   + Written so far: " + TRIM(STRING(EQXPOSUR.TreatyShare,">>>,>>>,>>>,>>9")) + " (as at: " + STRING(EQXPOSUR.RunDate,"99/99/9999") + ") = " + 
                                    TRIM(STRING(dTotTTYLimit,">>>,>>>,>>>,>>9")) + chr(10) +
                                "   is BEYOND the Treaty Shielded Limit: " + TRIM(STRING(dShieldLimit,">>>,>>>,>>>,>>9")).
             END.
          END.
       END.
   END.
   IF LD_EQFacPct > dFacPct THEN DO:
      ASSIGN dFacCeded = ROUND(PD_SAR * LD_EQFacPct / 100,0)
             LD_FacultSAR = dFacCeded
             LC_Error = "MORE-FAC-1".
      /* Log Message in Policy Attachements */
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = PI_PolSerNo
                     AND POLSPCL.RecType   = "9"
                     AND POLSPCL.RecNo     = 4 NO-ERROR.
      IF NOT AVAILABLE POLSPCL THEN DO:
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo = PI_PolSerNo
                POLSPCL.RecType   = "9"
                POLSPCL.RecNo     = 4
                POLSPCL.UserDefined = yes.
      END.
      ASSIGN POLSPCL.Details = "EARTHQUAKE LIMIT EXCESS!" + chr(10) + cEQLog + chr(10) + 
                               "Note: The above Required a Minimum Facultative % of: " + TRIM(STRING(LD_EQFacPct,">>9.99 %")).
   END.
   ELSE DO:
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = PI_PolSerNo
                     AND POLSPCL.RecType   = "9"
                     AND POLSPCL.RecNo     = 4 NO-ERROR.
      IF AVAILABLE POLSPCL THEN DO:
         cEQLog = POLSPCL.Details.
         DELETE POLSPCL.
      END.
      IF cEQLog <> "" THEN DO:
         FIND LAST POLSPCL WHERE POLSPCL.Pol_SerNo = PI_PolSerNo
                             AND POLSPCL.RecType   = "6" NO-LOCK NO-ERROR.
         LI_Work = (IF AVAILABLE POLSPCL THEN (POLSPCL.RecNo + 1) ELSE 2).
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo = PI_PolSerNo
                POLSPCL.RecType   = "6"
                POLSPCL.RecNo     = LI_Work
                POLSPCL.UserDefined = yes
                POLSPCL.Details = "EARTHQUAKE LIMIT EXCESS!" + chr(10) + cEQLog + chr(10) + 
                                  "Note: The above Required a Minimum Facultative % of: " + TRIM(STRING(LD_EQFacPct,">>9.99 %")).
      END.
   END.
END.
ASSIGN LD_SumAtRisk    = LD_SumAtRisk - 
                         ROUND((dFacCeded * LD_SARCYRate / LD_PathCYRate),0)
       LD_SourceRatio  = (IF PC_Source = "1" THEN RIPATH.QS_AccBus ELSE 100).

FIND RICOBRSK WHERE RICOBRSK.Class_Code = PC_Class
                AND RICOBRSK.Path_Seq   = PI_Seq
                AND RICOBRSK.Risk_No    = PI_RiskNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE RICOBRSK THEN DO:
   /* Risk Not Found in Treaty Database then Cede 100% Facultative */
   ASSIGN PC_PathRisk  = ""
          LD_FacultSAR = PD_SAR
          PC_DistList  = TRIM(STRING(LD_FacultSAR,">>>>>>>>>>>9")) + "," +
                         "0,0,0,0,0,0,0"
          LC_Error = (IF dFacCeded > 0 THEN "MORE-FAC-2" ELSE LC_Error).
   RETURN LC_Error.
END.

IF PC_PathRisk = "" THEN
   PC_PathRisk = RICOBRSK.Risk_ID.

FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = PC_Class
                AND RIPTHRSK.Path_Seq   = PI_Seq
                AND RIPTHRSK.Risk_ID    = PC_PathRisk NO-LOCK NO-ERROR.
IF NOT AVAILABLE RIPTHRSK THEN DO:
   ASSIGN PC_PathRisk  = ""
          LD_FacultSAR = PD_SAR
          PC_DistList  = TRIM(STRING(LD_FacultSAR,">>>>>>>>>>>9")) + "," +
                         "0,0,0,0,0,0,0".
   RETURN "RIPTHRSK".
END.

/* Compute Q/Share SAR */
ASSIGN LD_UWEvalRatio  = PI_RetPct
       LD_QShareSAR    = ROUND(RIPTHRSK.QS_Limit * (LD_SourceRatio / 100) *
                                                   (LD_UWEvalRatio / 100), 0)
       LD_QSFillPct    = RIPTHRSK.QSFillPct
       LD_SARQShare    = ROUND(LD_SumAtRisk * LD_QSFillPct / 100, 0).
IF LD_QSFillPct = 100 THEN
   ASSIGN LD_QShareSAR = (IF LD_QShareSAR > 0 
                             THEN MAXIMUM(LD_QShareSAR, RIPTHRSK.QS_Min)
                             ELSE 0)
          LD_QShareSAR = MINIMUM(LD_QShareSAR, LD_SARQShare).
ELSE
   ASSIGN /* LD_QShareSAR = MINIMUM(LD_QShareSAR, LD_SumAtRisk) */
          LD_QShareSAR    = MINIMUM(LD_QShareSAR, LD_SARQShare)
          LD_QShareSAR    = (IF LD_QShareSAR > 0 
                                THEN MAXIMUM(LD_QShareSAR, RIPTHRSK.QS_Min)
                                ELSE 0)
          LD_QShareSAR = MINIMUM(LD_QShareSAR, LD_SumAtRisk).

ASSIGN LD_RemainSAR    = LD_SumAtRisk - LD_QShareSAR.

/* Check for Corridor */
IF RIPTHRSK.Corridor > 0 AND
   LD_QShareSAR > 0      AND
   LD_RemainSAR <= RIPTHRSK.Corridor THEN
   ASSIGN LD_QShareSAR = LD_QShareSAR + LD_RemainSAR
          LD_RemainSAR = 0.

/* DEBUGGING Code
MESSAGE "Sum at Risk:"   LD_SumAtRisk SKIP
        "Sourc Ratio:"   LD_SourceRatio SKIP
        "U/WEv Ratio:"   LD_UWEvalRatio SKIP
        "Q/Shr Limit:"   RIPTHRSK.QS_Limit SKIP
        "Q/S Minimum:"   RIPTHRSK.QS_Min   SKIP
        "Quota-Share:"   LD_QShareSAR SKIP
        "S/Remaining:"   LD_RemainSAR SKIP
    VIEW-AS ALERT-BOX INFORMATION
   TITLE "After Q/Share".
*/

IF LD_RemainSAR > 0  THEN DO:
   IF LD_QShareSAR > 0 THEN DO:
      /* Cede to SURPLUS Treaties */
      SET-SURPLUS:
      DO i = 1 TO 3:
         IF RIPTHRSK.Excluded[i] THEN
           LD_SurplusSAR[i] = 0.
         ELSE DO:
            ASSIGN LD_SurplusSAR[i] = LD_QShareSAR * RIPATH.Surplus[i].
            IF LD_SurplusSAR[i] >= LD_RemainSAR THEN DO:
               ASSIGN LD_SurplusSAR[i] = LD_RemainSAR
                      LD_RemainSAR = 0.
               LEAVE SET-SURPLUS.
            END.
            LD_RemainSAR = LD_RemainSAR - LD_SurplusSAR[i].
         END.
      END.
   END.

   IF LD_RemainSAR > 0 THEN DO:
      IF LD_QShareSAR > 0 THEN DO:
         /* Cede to FACOB Treaties */
         SET-FACOB:
         DO i = 4 TO 6:
            j = i  - 3.
            IF RIPATH.Facob_Mode[j] AND
               NOT RIPTHRSK.Excluded[i] THEN DO:
               IF LC_FoStatus[j] = "5" THEN DO:  /* 5 = REJECTED by FACOB */
                  ASSIGN LD_FacobSAR[j] = 0.
                  NEXT SET-FACOB.
               END.
               ASSIGN LD_FacobRatio = (IF PC_Source = "1" THEN RIPATH.Facob_ABP[j] ELSE 100)
                      LD_FacobLimit = (IF RIPATH.Facob_Lines[j] > 0 
                                          THEN (LD_QShareSAR * RIPATH.Facob_Lines[j])
                                          ELSE ROUND((RIPTHRSK.Limit[i] * LD_FacobRatio / 100),0)).
               IF LD_FacobLimit >= LD_RemainSAR THEN DO:
                  ASSIGN LD_FacobSAR[j] = LD_RemainSAR
                         LD_RemainSAR   = 0.
                  LEAVE SET-FACOB.
               END.
               ASSIGN LD_FacobSAR[j]  = LD_FacobLimit
                      LD_RemainSAR    = LD_RemainSAR - LD_FacobSAR[j].
            END.
         END.
      END.

      /* Compute Needed Facultative Cession */
      ASSIGN LD_FacultSAR = LD_RemainSAR + 
                            ROUND((dFacCeded * LD_SARCYRate / LD_PathCYRate),0).
      IF LD_RemainSAR > 0 THEN DO:
         IF PD_FacCeded > 0 THEN LC_Error = "MORE-FAC-3".
      END.
   END.                     
END.

/* Prepare Returned Distribution in List Format */

DO j = 1 to 3:
   IF LD_FacobSAR[j] > 0 THEN DO:
      IF SUBSTR(PC_FoStatus,j,1) < "3" THEN
         SUBSTR(PC_FoStatus,j,1) = (IF RIPATH.Facob_Type[j] = "3" /* Proceed */
                                       THEN "0"   /* OK */
                                       ELSE (IF RIPATH.Facob_Type[j] = "2"  /* Inform */
                                                THEN "1"      /* Inform R/I */
                                                ELSE "3")).   /* Waiting... */
   END.
   ELSE DO:
      SUBSTR(PC_FoStatus,j,1) = "0".
   END.
END.

ASSIGN LD_QShareSAR = ROUND((LD_QShareSAR * LD_CYRatio),0)
       LD_FacultSAR = ROUND((LD_FacultSAR * LD_CYRatio),0)
       LD_FacultSAR = (IF PD_FacCeded > 0 AND LC_Error = ""
                          THEN PD_FacCeded ELSE LD_FacultSAR)
       LD_TotalSAR  = LD_QShareSAR + LD_FacultSAR.

DO i = 1 TO 3:
   ASSIGN LD_SurplusSAR[i] = ROUND((LD_SurplusSAR[i]  * LD_CYRatio),0)
          LD_FacobSAR[i]   = ROUND((LD_FacobSAR[i]    * LD_CYRatio),0)
          LD_TotalSAR      = LD_TotalSAR + LD_SurplusSAR[i] + LD_FacobSAR[i].
END.

/* Adjust SAR if there is any difference */
ASSIGN LD_Diff = PD_SAR - LD_TotalSAR.
IF LD_Diff <> 0 THEN DO:
   IF PD_FacCeded = 0 AND LD_FacultSAR > 0 THEN 
      ASSIGN LD_FacultSAR = LD_FacultSAR + LD_Diff.
   ELSE DO:
      IF      LD_FacobSAR[3]   > 0 THEN LD_FacobSAR[3]   = LD_FacobSAR[3]   + LD_Diff.
      ELSE IF LD_FacobSAR[2]   > 0 THEN LD_FacobSAR[2]   = LD_FacobSAR[2]   + LD_Diff.
      ELSE IF LD_FacobSAR[1]   > 0 THEN LD_FacobSAR[1]   = LD_FacobSAR[1]   + LD_Diff.
      ELSE IF LD_SurplusSAR[3] > 0 THEN LD_SurplusSAR[3] = LD_SurplusSAR[3] + LD_Diff.
      ELSE IF LD_SurplusSAR[2] > 0 THEN LD_SurplusSAR[2] = LD_SurplusSAR[2] + LD_Diff.
      ELSE IF LD_SurplusSAR[1] > 0 THEN LD_SurplusSAR[1] = LD_SurplusSAR[1] + LD_Diff.
      ELSE IF LD_QShareSAR     > 0 THEN LD_QShareSAR     = LD_QShareSAR     + LD_Diff.
   END.
END.

/* DEBUGGING Code 
MESSAGE "Facultative:" LD_FacultSAR SKIP
        "Quota-Share:" LD_QShareSAR SKIP
        "Surplus #1:"  LD_SurplusSAR[1] SKIP
        "Surplus #2:"  LD_SurplusSAR[2] SKIP
        "Surplus #3:"  LD_SurplusSAR[3] SKIP
        "FACOB   #1:"  LD_FacobSAR[1]   SKIP
        "FACOB   #2:"  LD_FacobSAR[2]   SKIP
        "FACOB   #3:"  LD_FacobSAR[3]
    VIEW-AS ALERT-BOX INFORMATION
   TITLE "Final Result".  */

ASSIGN PC_DistList = TRIM(STRING(LD_FacultSAR,    ">>>>>>>>>>>9")) + "," +
                     TRIM(STRING(LD_QShareSAR,    ">>>>>>>>>>>9")) + "," +
                     TRIM(STRING(LD_SurplusSAR[1],">>>>>>>>>>>9")) + "," +
                     TRIM(STRING(LD_SurplusSAR[2],">>>>>>>>>>>9")) + "," +
                     TRIM(STRING(LD_SurplusSAR[3],">>>>>>>>>>>9")) + "," +
                     TRIM(STRING(LD_FacobSAR[1],  ">>>>>>>>>>>9")) + "," +
                     TRIM(STRING(LD_FacobSAR[2],  ">>>>>>>>>>>9")) + "," +
                     TRIM(STRING(LD_FacobSAR[3],  ">>>>>>>>>>>9")).
RETURN LC_Error.

/* eof lib\RIDistr.p */
