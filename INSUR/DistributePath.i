
PROCEDURE DistributePath :

DEF VAR LC_FoStatus    AS CHAR NO-UNDO.
DEF VAR LC_RiskID      AS CHAR NO-UNDO.
DEF VAR LC_DistList    AS CHAR NO-UNDO.
DEF VAR LC_RetValue    AS CHAR NO-UNDO.
DEF VAR LL_SameFacSAR  AS LOG  NO-UNDO.
DEF VAR LD_FXPct       AS DEC  NO-UNDO.
DEF VAR LD_SXPct       AS DEC  NO-UNDO.
DEF VAR cRIDistr       AS CHAR NO-UNDO.
DEF VAR LL_Proceed     AS LOG  NO-UNDO INIT TRUE.

DEF VAR LD_MaxFacPct   AS DEC  NO-UNDO.
DEF VAR LD_MaxFacPct2  AS DEC  NO-UNDO.
DEF VAR LD_FacPct      AS DEC  NO-UNDO.
DEF VAR LINSPIN        AS INT  NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.

ASSIGN cRIDistr = "lib\RIDistr.p".

ASSIGN LD_MaxFacPct  = 0
       LD_MaxFacPct2 = 0.

IF PRODUCT.Open_Cover AND
   POLCOM.Policy_Seq > 0 THEN DO:
   FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = POLCOM.Proposal NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN DO:
      MESSAGE "Could Not Find Open Cover Policy Record!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   ELSE DO:
      ASSIGN POLCOM.Fac_Share  = B-POLCOM.Fac_Share
             POLCOM.Fac_Share2 = B-POLCOM.Fac_Share2
             LD_MaxFacPct      = B-POLCOM.Fac_Share
             LD_MaxFacPct2     = B-POLCOM.Fac_Share2.
   END.
END.
IF LL_AccumPIN THEN DO:
   RUN DistPINAccum.
   IF RETURN-VALUE = "" THEN RETURN "".
   RETURN "DIST-ERR".   
END.

ASSIGN LINSPIN        = (IF CESSION.PIN = 0 THEN POLCOM.INSPIN ELSE CESSION.PIN)
       CESSION.FacPct = (IF LINSPIN = POLCOM.INSPIN THEN LD_MaxFacPct ELSE LD_MaxFacPct2)
       CESSION.FacSAR = ROUND(CESSION.Sum_at_Risk * CESSION.FacPct / 100,0)
       /*CESSION.FacSAR = CESSION.Sum_at_Risk * POLCOM.Fac_Share / 100  */
       /*LD_FacSAR      = CESSION.FacSAR*/
       LC_FoStatus    = CESSION.FoStatus[1] + CESSION.FoStatus[2] + CESSION.FoStatus[3]
       LC_RiskID      = "".

RUN VALUE(cRIDistr) (TODAY, POLCOM.Pol_SerNo,
                    CESSION.Class_Code,
                    CESSION.Path_Seq,
                    CESSION.Sum_at_Risk,
                    CESSION.Cur_Code,
                    CESSION.Risk_No,
                    POLCOM.Src_of_Bus,
                    CESSION.RI_Ret,
                    CESSION.FacSAR,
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

ASSIGN CESSION.AccumList = ""
      CESSION.UW_Eval  = POLCOM.UW_Eval
      CESSION.FacSAR   = DECIMAL(ENTRY(1,LC_DistList))
      CESSION.QsSAR    = DECIMAL(ENTRY(2,LC_DistList))
      CESSION.SnSAR[1] = DECIMAL(ENTRY(3,LC_DistList))
      CESSION.SnSAR[2] = DECIMAL(ENTRY(4,LC_DistList))
      CESSION.SnSAR[3] = DECIMAL(ENTRY(5,LC_DistList))
      CESSION.FoSAR[1]    = DECIMAL(ENTRY(6,LC_DistList))
      CESSION.FoStatus[1] = SUBSTR(LC_FoStatus,1,1)
      CESSION.FoSAR[2]    = DECIMAL(ENTRY(7,LC_DistList))
      CESSION.FoStatus[2] = SUBSTR(LC_FoStatus,2,1)
      CESSION.FoSAR[3]    = DECIMAL(ENTRY(8,LC_DistList))
      CESSION.FoStatus[3] = SUBSTR(LC_FoStatus,3,1)
      CESSION.FacPct   = ROUND(CESSION.FacSAR   * 100 / CESSION.Sum_at_Risk,2)
      LD_SXPct         = ROUND((CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3])
                                * 100 / CESSION.Sum_at_Risk,2)
      LD_FXPct         = ROUND((CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3])
                                * 100 / CESSION.Sum_at_Risk,2).
      CESSION.QsPct    = (100 - (CESSION.FacPct + LD_SXPct + LD_FXPct)).

IF CESSION.FacSAR = 0 THEN DO:
  IF INDEX("23", CESSION.FoStatus[1]) = 0 OR     /* Get OK, or Waiting */
     INDEX("23", CESSION.FoStatus[2]) = 0 OR
     INDEX("23", CESSION.FoStatus[3]) = 0 THEN DO:
     ASSIGN CESSION.CessStatus = "9".     /* Proceed */
  END.
  ELSE DO:
     ASSIGN CESSION.CessStatus = "2"
            LL_Proceed = FALSE.     /* Waiting for R/I */

  END.
END.
ELSE DO:
  ASSIGN CESSION.CessStatus = "1"
         ll_Proceed = FALSE.        /* Facultative Incomplete*/
  IF CESSION.FacPct > CESSION.FacSAR THEN DO:
     IF LINSPIN = POLCOM.INSPIN THEN 
          ASSIGN LD_MaxFacPct  = CESSION.FacPct.
     ELSE ASSIGN LD_MaxFacPct2 = CESSION.FacPct.
  END.
END.

ASSIGN POLCOM.Fac_Share  = LD_MaxFacPct
       POLCOM.Fac_Share2 = LD_MaxFacPct2.

RETURN (IF ll_Proceed THEN "" ELSE "Error").
END PROCEDURE.
