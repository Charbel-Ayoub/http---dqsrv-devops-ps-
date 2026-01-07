/* *************************************************************************    
       File: insur\prod\SMALIB.i
    Purpose: Library for all SMA programs based on Strategy Like MV or PA 
 Procedures: Name           Purpose
             ------------   -------
             UpdateError    - Update POLSPCL Error Record 0 if Required,
                              and Update Beneficiary Clause if PRODUCT.Beneficiary
             SetMessage     - Add Passed Message to DECLARED variable LC_Message
                              and Adds 1 to DECLARED variable LI_Error.
             SetCover       - UPDATE TEMPSTR Record's SumInsured, Rate & Premium
                              Given the Section which must Hold the COVER Code.
             InvalidMsg     - Display a Passed Message as ALERT-BOX ERROR.
             GetParDec      - Get DECIMAL PARAMETER Value from TEMPSTR, Given
                              then Item Code.
             GetParChar     - Get CHARACTER PARAMETER Value from TEMPSTR, Given
                              then Item Code.
             GetItemValue   - Get Item's Value from TEMPSTR, Given the Setion
                              and the Item Code.
             CreateCovers   - Create POLATM Records from SMARATES TEMP-TABLE.
************************************************************************* */
/* ***********************************************************
     Purpose: Update POLSPCL Error Record 0 if Required and,
              Update Beneficiary Clause if PRODUCT.Beneficiary
  Parameters: <none>
  ********************************************************* */
PROCEDURE UpdateError:
DEF VAR LI_DTStamp AS INT   NO-UNDO.
              
DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                  AND POLSPCL.RecType   = "9"   /* Error */
                  AND POLSPCL.RecNo     = 0 EXCLUSIVE-LOCK NO-ERROR.
   
   IF LI_NbrErr > 0  THEN DO:
      IF NOT AVAILABLE POLSPCL THEN DO:
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                POLSPCL.RecType     = "9"  /* Error */
                POLSPCL.RecNo       = 0
                POLSPCL.UserDefined = yes.
      END.                                     
      RUN lib\DTStamp.p(OUTPUT LI_DTStamp).
      ASSIGN POLSPCL.Details = XLC_Message. /* + 
                               " (" + STRING(LI_DTStamp,"999999999") + ")". */
      POLSPCL.UserDefined = yes.
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "9"   /* Error */
                     AND POLSPCL.RecNo     = 0 NO-LOCK NO-ERROR.
   END.
   ELSE DO:
      IF AVAILABLE POLSPCL THEN DO:
         DELETE POLSPCL.
      END.
   END.   
   
   IF PRODUCT.Beneficiary THEN DO:
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "8"      /* Beneficary */
                     AND POLSPCL.RecNo     = 1 EXCLUSIVE-LOCK NO-ERROR.
      IF NOT AVAILABLE POLSPCL THEN DO:
         
         CREATE POLSPCL.
         ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                POLSPCL.RecType     = "8"
                POLSPCL.RecNo       = 1
                POLSPCL.UserDefined = yes.
      END.
      ASSIGN POLSPCL.Details = XLC_Beneficiary.
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "8"
                     AND POLSPCL.RecNo     = 1 NO-LOCK NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* ***********************************************************
     Purpose: Add Passed Message to DECLARED variable LC_Message
              and Adds 1 to DECLARED variable LI_Error
  Parameters: INPUT  PC_Message
  ********************************************************* */
PROCEDURE SetMessage:
DEF INPUT PARAMETER PC_Message AS CHAR    NO-UNDO.
  ASSIGN LI_Error   = LI_Error + 1
         LC_Message = LC_Message + CRLF + 
                      TRIM(STRING(LI_Error, ">>9")) + " - " + PC_Message.
  RETURN "".
END PROCEDURE.

/* ***********************************************************
     Purpose: UPDATE TEMPSTR Record's SumInsured, Rate & Premium
  Parameters: INPUT  PC_Section
              INPUT  PD_SumInsured
              INPUT  PD_Rate
              INPUT  PD_Premium
              INPUT  PC_Deductible
  ********************************************************* */
PROCEDURE SetCover:
DEF INPUT PARAMETER PC_Section       AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PD_SumInsured    AS DEC   NO-UNDO.
DEF INPUT PARAMETER PD_Rate          AS DEC   NO-UNDO.
DEF INPUT PARAMETER PD_Premium       AS DEC   NO-UNDO.
DEF INPUT PARAMETER PC_Deductible    AS CHAR  NO-UNDO.

   FIND TEMPSTR WHERE TEMPSTR.T-Section = PC_Section NO-ERROR.   
   IF NOT AVAILABLE TEMPSTR THEN DO:
      CREATE TEMPSTR.
      ASSIGN T-Section = PC_Section
             T-SecName = "*** Section Not Found ***"
             T-Cover   = PC_Section.
   END.
   ASSIGN T-SumInsured = PD_SumInsured
          T-Loading    = PD_Rate
          T-Premium    = PD_Premium
          T-RIPremium  = LD_RIPremium
          T-ValList    = PC_Deductible.
RETURN "".
END PROCEDURE.

/* ***********************************************************
     Purpose: Display Message
  Parameters: INPUT  PC_Message
  ********************************************************* */
PROCEDURE InvalidMsg:
  DEF INPUT PARAMETER PC_Message AS CHAR NO-UNDO.
  MESSAGE PC_Message
     VIEW-AS ALERT-BOX ERROR.
RETURN "".     
END PROCEDURE.

/* ***********************************************************
     Purpose: Get Character PARAMETER Value from TEMPSTR
  Parameters: INPUT  PC_Item
              OUTPUT PC_Variable
  ********************************************************* */
PROCEDURE GetParChar:
DEF INPUT  PARAMETER PC_Item      AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_Variable AS CHAR NO-UNDO.
  FIND TEMPSTR WHERE TEMPSTR.T-Section = " " + PC_Item NO-LOCK NO-ERROR.
  IF AVAILABLE TEMPSTR THEN
     ASSIGN PC_Variable = T-Value.
  ELSE DO:
     ASSIGN PC_Variable = "".
     RETURN "ERROR".
  END.
  RETURN "".
END PROCEDURE.

/* ***********************************************************
     Purpose: Get Decimal PARAMETER Value from TEMPSTR
  Parameters: INPUT  PC_Item
              OUTPUT PD_Variable
  ********************************************************* */
PROCEDURE GetParDec:
DEF INPUT  PARAMETER PC_Item      AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PD_Variable AS DEC  NO-UNDO.
  FIND TEMPSTR WHERE TEMPSTR.T-Section = " " + PC_Item NO-LOCK NO-ERROR.
  IF AVAILABLE TEMPSTR THEN
     ASSIGN PD_Variable = DECIMAL(T-Value).
  ELSE DO:
     ASSIGN PD_Variable = 0.
     RETURN "ERROR".
  END.
  RETURN "".
END PROCEDURE.

/* ***********************************************************
     Purpose: Get Item's Value
  Parameters: INPUT  PC_Key
              INPUT  PC_Item
              OUTPUT PD_Value
  ********************************************************* */
PROCEDURE GetItemValue:
DEF INPUT        PARAMETER PC_Section    AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Item       AS CHAR NO-UNDO.
DEF OUTPUT       PARAMETER PD_Value      AS DEC  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PL_Error      AS LOG  NO-UNDO.
  
  FIND TEMPSTR WHERE TEMPSTR.T-Section = PC_Section NO-LOCK NO-ERROR.
  IF AVAILABLE TEMPSTR THEN DO:
     ASSIGN LI_WORK = LOOKUP(PC_Item, TEMPSTR.T-CodList).
     IF LI_Work > 0 THEN
        ASSIGN PD_Value = DECIMAL(ENTRY(LI_Work,TEMPSTR.T-ValList)).
     ELSE DO:
        MESSAGE "No Value was found for Item: " + PC_Item SKIP
                "for " + TEMPSTR.T-SecName
           VIEW-AS ALERT-BOX ERROR.
        ASSIGN PD_Value = ?
               PL_Error = yes.
     END.
  END.
  ELSE DO:
     MESSAGE "Section: " + PC_Section + "/" + PC_Item + " Not Found!"
        VIEW-AS ALERT-BOX ERROR.
     ASSIGN PD_Value = ?
            PL_Error = yes.
  END.
  RETURN "".
END PROCEDURE.

/* ***********************************************************
     Purpose:  Create POLATM Record from SMARATES TEMP-TABLE.
  Parameters:  <none>
  ********************************************************* */
PROCEDURE CreateCovers:
DEF INPUT PARAMETER PC_RiskNo   AS CHAR NO-UNDO.

DEF VAR LI_QSPct       AS INT   NO-UNDO.
DEF VAR LI_RiskID      AS INT   NO-UNDO.
DEF VAR LC_Deductible  AS CHAR  NO-UNDO.

DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:

   FOR EACH SMARATES WHERE SMARATES.FieldID = "$CVR"
       BREAK BY SMARATES.Class_Code:
       IF FIRST-OF(SMARATES.Class_Code) THEN DO:
          FIND PRODRI WHERE PRODRI.Product    = POLCOM.Product
                        AND PRODRI.Class_Code = SMARATES.Class_Code 
                         NO-LOCK NO-ERROR.
          IF NOT AVAILABLE PRODRI THEN DO:
             MESSAGE "Couldn't find Product U/w Limits for"
                     "Class Code: " + SMARATES.Class_Code
                VIEW-AS ALERT-BOX ERROR.
             UNDO, RETURN "ERROR".
          END.
          ASSIGN LI_QsPct  = PRODRI.QSPct
                 LI_RiskID = 0.
          IF PRODRI.OrderNo = 1 AND             /* Only for MAIN-PATH */
             INTEGER(PC_RiskNo) > 0 THEN        /* and if Passed RiskNo > 0 */
             LI_RiskID = INTEGER(PC_RiskNo).
          ELSE DO:
             IF PRODRI.RiskList <> "*" THEN
                ASSIGN LI_RiskID = INTEGER(ENTRY(1,PRODRI.RiskList)).
          END.
       END.

       ASSIGN SMARATES.SumIns  = 0
              SMARATES.Premium = 0
              SMARATES.RIPremium = 0
              LC_Deductible    = "".
       FOR EACH TEMPSTR WHERE TEMPSTR.T-Cover = SMARATES.Cover NO-LOCK:
           ASSIGN SMARATES.SumIns  = SMARATES.SumIns  + TEMPSTR.T-SumInsured
                  SMARATES.Premium = SMARATES.Premium + TEMPSTR.T-Premium
                  SMARATES.RIPremium = SMARATES.RIPremium + TEMPSTR.T-RIPremium
                  LC_Deductible    = (IF TEMPSTR.T-SumInsured > 0
                                         THEN (IF TEMPSTR.T-ValList <> "" 
                                                  THEN TEMPSTR.T-ValList 
                                                  ELSE LC_Deductible)
                                         ELSE LC_Deductible).
       END.
       ASSIGN SMARATES.Rate = (IF SMARATES.SumIns > 0 
                                  THEN ROUND(SMARATES.Premium * 1000 / SMARATES.SumIns,3)
                                  ELSE 0).
       FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLATM.SMA_No    = LI_RiskNo
                     AND POLATM.Cover     = SMARATES.Cover NO-ERROR.
       IF NOT AVAILABLE POLATM THEN DO:
          IF SMARATES.Premium > 0 OR
             SMARATES.SumIns  > 0 THEN DO:
             CREATE POLATM.
             ASSIGN POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                    POLATM.SMA_No    = LI_RiskNo
                    POLATM.Cover     = SMARATES.Cover.
          END.
          ELSE DO:
             NEXT.
          END.
       END.
       /* MESSAGE POLATM.Cover SKIP
               SMARATES.Premium SMARATES.SumIns SMARATES.RIPremium. */
       IF SMARATES.Premium = 0 AND
          SMARATES.SumIns  = 0 AND
          SMARATES.RIPremium = 0 THEN DO:
          DELETE POLATM.
       END.
       ELSE DO:
          ASSIGN POLATM.Class_Code   = SMARATES.Class_Code
                 POLATM.Path_Seq     = SMARATES.Path_Seq
                 POLATM.SI_Amt       = SMARATES.SumIns
                 POLATM.Prm_Rate     = SMARATES.Rate
                 POLATM.AnnCvrPrem   = SMARATES.Premium
                 POLATM.Ann_Premium  = SMARATES.Premium
                 POLATM.AnnRIPrem    = (IF SMARATES.RIPremium = 0 
                                           THEN SMARATES.Premium
                                           ELSE SMARATES.RIPremium)
                 POLATM.RiskData     = TRIM(STRING(LI_RiskID,">>>9")) + 
                                       "," +
                                       TRIM(STRING(LI_QsPct,">>9"))
                 LC_Deductible       = (IF NUM-ENTRIES(LC_Deductible) < 4
                                           THEN "0,0,0," ELSE LC_Deductible)
                 POLATM.Deduct_Mode  = ENTRY(1,LC_Deductible)
                 POLATM.Deduct_Pct   = INTEGER(ENTRY(2,LC_Deductible))
                 POLATM.Deduct_Min   = INTEGER(ENTRY(3,LC_Deductible))
                 POLATM.SMAData      = ENTRY(4,LC_Deductible).
       END.
   END.
   /* Update POLSPCL with Cover Based  PRODSPCL.IncludeRef = "2" 
      We're doing it here because if user wants to print then
      the POLSPCL is Updated */
   RUN insur\UPolSpcl.p (POLCOM.Pol_SerNo, POLCOM.Product).

END.
RETURN "".
END PROCEDURE.

/* eof insur\prod\SMALib.p */
