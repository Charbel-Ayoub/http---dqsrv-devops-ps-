/*   File: insur\ChgPortfSrc.p
  Purpose: Change Policy Portfolio Source
*/

DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF INPUT PARAMETER P_Source AS CHAR NO-UNDO.
DEF INPUT PARAMETER P_Policy AS CHAR NO-UNDO. 
DEF VAR cWork AS CHAR NO-UNDO.
DEF VAR cItem  AS CHAR NO-UNDO.

DEF VAR cPolicy AS CHAR NO-UNDO.
DEF VAR cOldItem  AS CHAR NO-UNDO.
DEF VAR cMsg  AS CHAR NO-UNDO.


DEF VAR i  AS INT NO-UNDO.
DEF VAR cCodes AS CHAR NO-UNDO.
DEF VAR lWork AS LOG NO-UNDO.
DEF VAR cNewCode AS CHAR NO-UNDO.

ASSIGN cWork = "1 - Not Applicable (Direct)"
       cCodes = ""
       cItem = cWork        cPolicy = P_Policy
       i = 1.
FOR EACH CODES WHERE CODES.Tbl_Name = "_PAQS" NO-LOCK:
    ASSIGN cCodes = cCodes + "," + CODES.Code
           i = i + 1
           cWork = cWork + "," + TRIM(STRING(i)) +
                   " - " + REPLACE(CODES.Eng_Full, "-", " ").

    IF p_Source = CODES.Code THEN
       ASSIGN cMsg = CODES.Eng_Full
              cItem = TRIM(STRING(i)) + " - " + REPLACE(CODES.Eng_Full, "-", " ").
END.

IF P_Source = "Direct" THEN
   ASSIGN cMsg = "Currently this is a Direct Business, which is Not Acquired from any Other Source.".
ELSE
   ASSIGN cMsg = "Currently this Business is Flagged as Acquired from: " + cMsg +
                 " under Policy no: " + P_Policy.

ASSIGN cMsg = (IF POLCOM.Rec_Type = "0"
                  THEN 
"Proposal no: " + TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Proposal))
                  ELSE "Policy no: " + TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No))) + chr(10) + 
              "P/Holder: " + POLCOM.PolicyName + chr(10) + chr(10) +
              cMsg + chr(10) + chr(10) +
              "To change the Current Original Source and/or Policy No, Please Select a New Source from the List below, and Enter the Policy no at time of Acquisition.".
       cOldItem = cItem.

RUN insur\GetOPolSrc.w ("Source of Business",
                      "Change Source of Business...",
                      cWork, cMsg, 
                      INPUT-OUTPUT cItem,
                      INPUT-OUTPUT cPolicy).
IF RETURN-VALUE <> "" OR
   cItem = ? OR
   (cItem = cOldItem AND
    cPolicy = P_Policy) THEN RETURN "".

ASSIGN lWork = no
       i = INTEGER(ENTRY(1, cItem, "-"))
       cNewCode = ENTRY(i, cCodes).
       
MESSAGE "You have selected to Change the Source of this Business" SKIP(1)
        "From:" cOldItem SKIP
        "   Policy no:" P_Policy SKIP(1)
        "To:" ENTRY(i, cWork) SKIP
        "   Policy no:" cPolicy SKIP(1)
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
   IF P_Source = "Direct" THEN DO:
      CREATE POLPORTF.
      IF POLCOM.Rec_Type = "0" AND
         POLCOM.Policy_Seq = 0 THEN DO:
         ASSIGN POLPORTF.Product = "0" + POLCOM.Product
                POLPORTF.Policy_No = POLCOM.Pol_SerNo
                POLPORTF.PolicySource = cNewCode
                POLPORTF.SourcePolicyNo = cPolicy.
      END.         
      ELSE DO:
         ASSIGN POLPORTF.Product = POLCOM.Product
                POLPORTF.Policy_No = POLCOM.Policy_No
                POLPORTF.PolicySource = cNewCode
                POLPORTF.SourcePolicyNo = cPolicy.
      END.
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
         MESSAGE "Could Not Find Policy Source of Business Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         UNDO, RETURN "ERROR".
      END.
      IF cNewCode = "" THEN DO:
         DELETE POLPORTF.
      END.
      ELSE DO:
         ASSIGN POLPORTF.PolicySource = cNewCode
                POLPORTF.SourcePolicyNo = cPolicy.
         FIND CURRENT POLPORTF NO-LOCK NO-ERROR.
      END.
   END.
END.
RETURN "".
/* eof insur\ChgPortfSrc.p */
