/************************************************************************************
	PROCEDURE: lib\GetDefCol.p
	PURPOSE:   Returns the default collector on a Pin
	SYNTAX:    RUN lib/GetDefCol.p (INPUT Pin, OUTPUT Collector).

	PARAMETERS:
            INPUT:  Integer
            OUTPUT: String
 ************************************************************************************/

DEF INPUT  PARAMETER pi_PIN AS INTEGER       NO-UNDO.
DEF OUTPUT PARAMETER pc_COL AS CHAR INIT ""  NO-UNDO.

FIND FIRST POLCOM WHERE POLCOM.PIN      = pi_Pin  AND 
                        POLCOM.Rec_Type = "1"     AND 
                        POLCOM.Pay_Mode = "C"     AND
                        POLCOM.Col_Code <>  ""    NO-LOCK.

IF AVAILABLE POLCOM THEN   
   ASSIGN pc_Col = POLCOM.Col_Code.                      
   
RETURN "".

