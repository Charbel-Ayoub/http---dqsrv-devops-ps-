/*   File: insur\ChgLegacyPolicy.p
  Purpose: Change Legacy Policy No
*/

DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF INPUT PARAMETER P_Policy AS CHAR NO-UNDO. 

DEF VAR cPolicy AS CHAR NO-UNDO.
DEF VAR cMsg  AS CHAR NO-UNDO.
DEF VAR lWork AS LOG NO-UNDO.

ASSIGN cPolicy = P_Policy
       cMsg = (IF POLCOM.Rec_Type = "0"
                  THEN "Proposal no: " + TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Proposal))
                  ELSE "Policy no: " + TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No))) + chr(10) + 
              "P/Holder: " + POLCOM.PolicyName + chr(10) + chr(10) +
              "Enter the Current Legacy Policy No if Required."
       lWork = No.

RUN util\InpChar.w("Legacy System Policy No",
                   "Change Legacy Policy No...",
                   "X(30)", cMsg, 
                   INPUT-OUTPUT cPolicy,
                   INPUT-OUTPUT lWork).
IF RETURN-VALUE <> "" OR lWork THEN RETURN "".
RUN CleanString(INPUT-OUTPUT cPolicy). IF cPolicy = P_Policy THEN RETURN "".

MESSAGE "You have selected to Change the Legacy Policy No." SKIP(1)
        "From:" (IF P_Policy = "" THEN "none" ELSE P_Policy) SKIP(1)
        "To:" (IF cPolicy = "" THEN "none" ELSE cPolicy) SKIP(1)
        "Would you like to Proceed?" SKIP(1)
   VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
  TITLE "Please Confirm..."
 UPDATE lWork.
IF NOT lWork THEN RETURN "".

DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":
   IF P_Policy = "" THEN DO:
      CREATE POLPORTF.
      IF POLCOM.Rec_Type = "0" AND
         POLCOM.Policy_Seq = 0 THEN DO:
         ASSIGN POLPORTF.Product = "0" + POLCOM.Product
                POLPORTF.Policy_No = POLCOM.Pol_SerNo.
      END.         
      ELSE DO:
         ASSIGN POLPORTF.Product = POLCOM.Product
                POLPORTF.Policy_No = POLCOM.Policy_No.
      END.
      ASSIGN POLPORTF.PolicySource = "Legacy"
             POLPORTF.SourcePolicyNo = cPolicy
             ENTRY(1, POLPORTF.OldPolicyNos, " ") = cPolicy.
   END.
   ELSE DO:
      IF POLCOM.Rec_Type = "0" AND
         POLCOM.Policy_Seq = 0 THEN DO:
         FIND POLPORTF WHERE POLPORTF.Product = "0" + POLCOM.Product
                         AND POLPORTF.Policy_No = POLCOM.Pol_SerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      END.         
      ELSE DO:
         FIND POLPORTF WHERE POLPORTF.Product = POLCOM.Product
                         AND POLPORTF.Policy_No = POLCOM.Policy_No EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      END.
      IF NOT AVAILABLE POLPORTF THEN DO:
         MESSAGE "Could Not Find Legacy Policy Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         UNDO, RETURN "ERROR".
      END.
      IF cPolicy = "" THEN DO:
         DELETE POLPORTF.
      END.
      ELSE DO:
         ASSIGN POLPORTF.PolicySource = "Legacy"
                POLPORTF.SourcePolicyNo = cPolicy
                ENTRY(1, POLPORTF.OldPolicyNos, " ") = cPolicy.
         FIND CURRENT POLPORTF NO-LOCK NO-ERROR.
      END.
   END.
END.
RETURN "".

PROCEDURE CleanString:

DEF INPUT-OUTPUT PARAMETER pcWork AS CHAR  NO-UNDO.
 DO WITH FRAME MAIN-FRAME:
   ASSIGN pcWork = REPLACE(pcWork, ".", "-")
          pcWork = REPLACE(pcWork, "_", "-")
          pcWork = REPLACE(pcWork, ":", "")
          pcWork = REPLACE(pcWork, ";", "")
          pcWork = REPLACE(pcWork, "^", "")
          pcWork = REPLACE(pcWork, "+", "")
          pcWork = REPLACE(pcWork, "!", "")
          pcWork = REPLACE(pcWork, "@", "")
          pcWork = REPLACE(pcWork, "#", "")
          pcWork = REPLACE(pcWork, "$", "")
          pcWork = REPLACE(pcWork, "%", "")
          pcWork = REPLACE(pcWork, "&", "")
          pcWork = REPLACE(pcWork, "(", "")
          pcWork = REPLACE(pcWork, ")", "")
          pcWork = REPLACE(pcWork, "=", "")
          pcWork = REPLACE(pcWork, "|", "")
          pcWork = REPLACE(pcWork, "\", "")
          pcWork = REPLACE(pcWork, "'", "")
          pcWork = REPLACE(pcWork, '"', "")
          pcWork = REPLACE(pcWork, "[", "")
          pcWork = REPLACE(pcWork, "]", "")
          pcWork = REPLACE(pcWork, "?", "")
          pcWork = REPLACE(pcWork, " ", "").
   REPEAT WHILE INDEX(pcWork, " ") > 0:
      pcWork = REPLACE(pcWork, " ", "").
   END.
END.
RETURN "".
END PROCEDURE.
/* eof insur\ChgLegacyPolicy.p */
