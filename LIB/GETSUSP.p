/*------------------------------------------------------------------------------
  Purpose: GET Suspensions
------------------------------------------------------------------------------*/
DEFINE PARAMETER BUFFER BPOLCOM FOR POLCOM.
DEFINE INPUT  PARAMETER PC_Product    AS CHAR NO-UNDO.
DEFINE INPUT  PARAMETER PI_PolicyNo   AS INT  NO-UNDO.
DEFINE INPUT  PARAMETER PI_PolicySeq  AS INT  NO-UNDO.
DEFINE INPUT  PARAMETER PL_Current    AS LOG  NO-UNDO.
DEFINE OUTPUT PARAMETER PC_EndTypes   AS CHAR NO-UNDO.

DEF BUFFER B-POLEND FOR POLEND.

DEF VAR LL-Next     AS LOG      NO-UNDO.

LL-Next = FALSE.
FOR EACH POLEND WHERE POLEND.Product     = PC_Product 
                  AND POLEND.Policy_No   = PI_PolicyNo NO-LOCK,
    EACH BPOLCOM WHERE BPOLCOM.POL_SERNO = POLEND.Pol_SerNo AND 
                  (NOT PL_Current OR (PL_Current AND 
                   SUBSTR(STRING(BPOLCOM.POLICY_SEQ,"9999"),1,2) =
                   SUBSTR(STRING(PI_PolicySeq ,"9999"),1,2))) NO-LOCK:

    IF ENTRY(1,POLEND.EndType) <> "SUS" AND ENTRY(1,POLEND.EndType) <> "RAC" THEN NEXT.

    FIND SUBFYL WHERE SUBFYL.Product   = POLEND.Product
                  AND SUBFYL.Policy_No = POLEND.Policy_No
                  AND SUBFYL.Endors_No = POLEND.Endors_No
                  AND SUBFYL.Sub_Type  = "1" NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SUBFYL THEN NEXT.
    ELSE 
        IF SUBFYL.Sub_Status = "D" THEN NEXT. /* for Born Dead */
    IF LL-Next THEN NEXT.   

    IF ENTRY(1,POLEND.EndType) = "RAC" THEN DO:
        ASSIGN PC_EndTypes = PC_EndTypes + "|" + ENTRY (2,POLEND.EndType) + "," + ENTRY (3,POLEND.EndType)
               LL-Next     = TRUE.    
    END.
    ELSE DO: 
        ASSIGN PC_EndTypes = PC_EndTypes + "|" + ENTRY (2,POLEND.EndType) + ",-"
               LL-Next     = FALSE.
    END.
END.
ASSIGN PC_EndTypes = SUBSTRING(PC_EndTypes, 2).
RETURN "".
