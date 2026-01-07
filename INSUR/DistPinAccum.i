PROCEDURE DistPINAccum :

DEF VAR LC_FoStatus    AS CHAR NO-UNDO.
DEF VAR LC_RiskID      AS CHAR NO-UNDO.
DEF VAR LC_DistList    AS CHAR NO-UNDO.
DEF VAR LC_RetValue    AS CHAR NO-UNDO.
DEF VAR LD_FXPct       AS DEC  NO-UNDO.
DEF VAR LD_SXPct       AS DEC  NO-UNDO.

DEF VAR LD_AccSAR      AS DEC  NO-UNDO.
DEF VAR LD_AccFac      AS DEC  NO-UNDO.
DEF VAR LD_AccQS       AS DEC  NO-UNDO.
DEF VAR LD_AccS1       AS DEC  NO-UNDO.
DEF VAR LD_AccS2       AS DEC  NO-UNDO.
DEF VAR LD_AccS3       AS DEC  NO-UNDO.
DEF VAR LD_AccF1       AS DEC  NO-UNDO.
DEF VAR LD_AccF2       AS DEC  NO-UNDO.
DEF VAR LD_AccF3       AS DEC  NO-UNDO.
DEF VAR LD_TotSAR      AS DEC  NO-UNDO.
DEF VAR LD_TotFac      AS DEC  NO-UNDO.
DEF VAR LD_FacSAR      AS DEC  NO-UNDO.
DEF VAR LD_TotalSAR    AS DEC  NO-UNDO.
DEF VAR LL_SameFacSAR  AS LOG  NO-UNDO.
DEF VAR LC_Program     AS CHAR NO-UNDO.
DEF VAR cRIDistr       AS CHAR NO-UNDO.

ASSIGN CESSION.FacSAR = CESSION.Sum_at_Risk * POLCOM.Fac_Share / 100
       CESSION.FacPct = ROUND(CESSION.FacSAR   * 100 / CESSION.Sum_at_Risk,2)
       LD_FacSAR = CESSION.FacSAR.
ASSIGN LC_FoStatus = CESSION.FoStatus[1] + CESSION.FoStatus[2] + CESSION.FoStatus[3]
      /*LC_Program  = "lib\RIDistr.p"*/
      /*LC_Program  = GetProgram(LC_Program, GL_Develop)*/
      LC_Program  = LC_Program
      LD_AccSAR   = DECIMAL(ENTRY(1,LC_AccumList))
      LD_AccFac   = DECIMAL(ENTRY(2,LC_AccumList))
      LD_AccQS    = DECIMAL(ENTRY(3,LC_AccumList))
      LD_AccS1    = DECIMAL(ENTRY(4,LC_AccumList))
      LD_AccS2    = DECIMAL(ENTRY(5,LC_AccumList))
      LD_AccS3    = DECIMAL(ENTRY(6,LC_AccumList))
      LD_AccF1    = DECIMAL(ENTRY(7,LC_AccumList))
      LD_AccF2    = DECIMAL(ENTRY(8,LC_AccumList))
      LD_AccF3    = DECIMAL(ENTRY(9,LC_AccumList))
      LD_TotSAR   = CESSION.Sum_at_Risk + LD_AccSAR
      LD_TotFac   = CESSION.FacSAR      + LD_AccFac
      cRIDistr    = "lib\RIDistr.p".

  RUN VALUE(cRIDistr) (TODAY, POLCOM.Pol_SerNo,
                        CESSION.Class_Code,
                        CESSION.Path_Seq,
                        LD_TotSAR,
                        CESSION.Cur_Code,
                        CESSION.Risk_No,
                        POLCOM.Src_of_Bus,
                        CESSION.RI_Ret,
                        LD_TotFAC,
                        INPUT-OUTPUT LC_FoStatus,
                        INPUT-OUTPUT LC_RiskID,
                        OUTPUT LC_DistList).
/* RETURN-VALUE:   ARGUMENT    - Invalid Passed Argument
                  RIPATH      - RIPATH Not Found
                  RIPTHRSK    - R/I Path Risk Not Found
                  RISK-C/Y    - Risk C/Y Rate not Found
                  PATH-C/Y    - R/I Path C/Y Rate not Found
                  MORE-FAC    - Needs More Facultative. */

ASSIGN LC_RetValue = RETURN-VALUE.

IF LC_RetValue = "ARGUMENT" OR
  LC_RetValue = "RIPATH"   OR
  LC_RetValue = "RISK-C/Y" OR
  LC_RetValue = "PATH-C/Y" THEN RETURN LC_RetValue.
/* MESSAGE LC_DistList SKIP LD_AccQS. */
ASSIGN LD_TotalSAR      = CESSION.Sum_at_Risk
      CESSION.UW_Eval  = POLCOM.UW_Eval
     /* CESSION.FacSAR   = DECIMAL(ENTRY(1,LC_DistList)) - LD_AccFac
     
     
      LD_TotalSAR      = LD_TotalSAR - CESSION.FacSAR */
      CESSION.QsSAR    = MIN(MAX(DECIMAL(ENTRY(2,LC_DistList)) - LD_AccQS, 0), CESSION.Sum_at_Risk)
      LD_TotalSAR      = LD_TotalSAR - CESSION.QSSAR
      CESSION.SnSAR    = 0
      CESSION.FoSAR    = 0
      CESSION.AccumList = LC_AccumList.
IF LD_TotalSAR > 0 THEN DO:
  ASSIGN CESSION.SnSAR[1] = MIN(MAX(DECIMAL(ENTRY(3,LC_DistList)) - LD_AccS1,0), LD_TotalSAR)
         LD_TotalSAR      = LD_TotalSAR - CESSION.SnSAR[1].
  IF LD_TotalSAR > 0 THEN DO:
     ASSIGN CESSION.SnSAR[2] = MIN(MAX(DECIMAL(ENTRY(4,LC_DistList)) - LD_AccS2,0), LD_TotalSAR)
            LD_TotalSAR      = LD_TotalSAR - CESSION.SnSAR[2].
     IF LD_TotalSAR > 0 THEN DO:
        ASSIGN CESSION.SnSAR[3] = MIN(MAX(DECIMAL(ENTRY(5,LC_DistList)) - LD_AccS3,0), LD_TotalSAR)
               LD_TotalSAR      = LD_TotalSAR - CESSION.SnSAR[3].
        IF LD_TotalSAR > 0 THEN DO:
           ASSIGN CESSION.FoSAR[1]    = MIN(MAX(DECIMAL(ENTRY(6,LC_DistList)) - LD_AccF1,0), LD_TotalSAR)
                  LD_TotalSAR         = LD_TotalSAR - CESSION.FoSAR[1]
                  CESSION.FoStatus[1] = SUBSTR(LC_FoStatus,1,1).
           IF LD_TotalSAR > 0 THEN DO:
              ASSIGN CESSION.FoSAR[2]    = MIN(MAX(DECIMAL(ENTRY(7,LC_DistList)) - LD_AccF2,0), LD_TotalSAR)
                     LD_TotalSAR         = LD_TotalSAR - CESSION.FoSAR[2]
                     CESSION.FoStatus[2] = SUBSTR(LC_FoStatus,2,1).
              IF LD_TotalSAR > 0 THEN DO:
                 ASSIGN CESSION.FoSAR[3]    = MIN(MAX(DECIMAL(ENTRY(8,LC_DistList)) - LD_AccF3,0), LD_TotalSAR)
                        LD_TotalSAR         = LD_TotalSAR - CESSION.FoSAR[3]
                        CESSION.FoStatus[3] = SUBSTR(LC_FoStatus,3,1).
              END.
           END.
        END.
     END.
  END.
END.

   ASSIGN CESSION.FacSAR   = MIN(DECIMAL(ENTRY(1,LC_DistList)) - LD_AccFac, LD_TotalSAR)
          LL_SameFacSAR    = (LD_FacSAR = CESSION.FacSAR)
          LD_FacSAR        = CESSION.FacSAR
          LD_TotalSAR      = LD_TotalSAR - CESSION.FacSAR.

   /* Adjust SAR if there is any difference */
   IF LD_TotalSAR <> 0 THEN DO:
      IF LD_TotFAC = 0 AND CESSION.FacSAR > 0 THEN 
         ASSIGN CESSION.FacSAR = CESSION.FacSAR + LD_TotalSAR
                LL_SameFacSAR  =  false
                LD_FacSAR      = CESSION.FacSAR.
      ELSE DO:
         IF      CESSION.FoSAR[3] > 0 THEN CESSION.FoSAR[3] = CESSION.FoSAR[3] + LD_TotalSAR.
         ELSE IF CESSION.FoSAR[2] > 0 THEN CESSION.FoSAR[2] = CESSION.FoSAR[2] + LD_TotalSAR.
         ELSE IF CESSION.FoSAR[1] > 0 THEN CESSION.FoSAR[1] = CESSION.FoSAR[1] + LD_TotalSAR.
         ELSE IF CESSION.SnSAR[3] > 0 THEN CESSION.SnSAR[3] = CESSION.SnSAR[3] + LD_TotalSAR.
         ELSE IF CESSION.SnSAR[2] > 0 THEN CESSION.SnSAR[2] = CESSION.SnSAR[2] + LD_TotalSAR.
         ELSE IF CESSION.SnSAR[1] > 0 THEN CESSION.SnSAR[1] = CESSION.SnSAR[1] + LD_TotalSAR.
         ELSE IF CESSION.QsSAR    > 0 THEN CESSION.QsSAR    = CESSION.QsSAR    + LD_TotalSAR.
      END.

   END.

ASSIGN CESSION.FacPct   = (IF LL_SameFacSAR 
                                 THEN CESSION.FacPct
                                 ELSE ROUND(CESSION.FacSAR   * 100 / CESSION.Sum_at_Risk,2))
       CESSION.QsPct    = ROUND(CESSION.QsSAR    * 100 / CESSION.Sum_at_Risk,2)
       LD_SXPct         = ROUND((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3])
                                 * 100 / CESSION.Sum_at_Risk,2)
       LD_FXPct         = ROUND((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3])
                                 * 100 / CESSION.Sum_at_Risk,2)
       CESSION.QsPct    = (100 - (CESSION.FacPct + LD_SXPct + LD_FXPct)).
IF CESSION.QSPct > 100 THEN DO:
  ASSIGN CESSION.Risk_No = 0.
  RETURN "QS>100-ERROR".
END.

/*LD_FacRemaining = CESSION.FacPct - LD_FacPlaced.*/
IF CESSION.FacSAR = 0 THEN DO:
  IF INDEX("23", CESSION.FoStatus[1]) = 0 OR     /* Get OK, or Waiting */
     INDEX("23", CESSION.FoStatus[2]) = 0 OR
     INDEX("23", CESSION.FoStatus[3]) = 0 THEN DO:
     ASSIGN CESSION.CessStatus = "9".     /* Proceed */
  END.
  ELSE DO:
     ASSIGN CESSION.CessStatus = "2".     /* Waiting for R/I */
  END.
END.
ELSE DO:
  ASSIGN CESSION.CessStatus = "1".        /* Facultative Incomplete*/
END.

IF CESSION.QSPct > 100 THEN DO:
  MESSAGE "Invalid Distribution Result - Q/S > 100%" SKIP(1)
          "           Call Data Quest" SKIP(1) 
     VIEW-AS ALERT-BOX ERROR.
  ASSIGN CESSION.Risk_No = 0.
  RETURN "DIST-ERR".
END.

RETURN "".
END PROCEDURE.
