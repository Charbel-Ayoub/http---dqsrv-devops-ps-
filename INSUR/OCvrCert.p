/*   File: insur\OCvrCert.p
  Purpose: Create a New Open Cover Certificate
*/

{incl\sysvar.i}

DEF SHARED VAR LL_CanEdit    AS LOG  NO-UNDO.
DEF SHARED VAR LL_1UWMember  AS LOG  NO-UNDO.
DEF SHARED VAR LL_2UWMember  AS LOG  NO-UNDO.
DEF SHARED VAR LL_3UWMember  AS LOG  NO-UNDO.
DEF SHARED VAR LI_UWLevel    AS INT  NO-UNDO.

DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER PERSONS FOR PERSONS.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
DEF INPUT  PARAMETER WIN-HANDLE  AS WIDGET-HANDLE NO-UNDO.
DEF OUTPUT PARAMETER AMEND-REC   AS RECID         NO-UNDO.

DEF VAR LC_Work     AS CHAR      NO-UNDO.
DEF VAR LL_Work     AS LOG       NO-UNDO.
DEF VAR LI_Work     AS INT       NO-UNDO.
DEF VAR LL_Done     AS LOG       NO-UNDO.
DEF VAR LI_PolSeq   AS INT       NO-UNDO.
DEF VAR LI_NewSerNo AS INT       NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.

OCOVER-POL:
DO TRANSACTION
   ON ERROR  UNDO OCOVER-POL, RETURN "ERROR"
   ON QUIT   UNDO OCOVER-POL, RETURN "ERROR"
   ON ENDKEY UNDO OCOVER-POL, RETURN "ERROR"
   ON STOP   UNDO OCOVER-POL, RETURN "ERROR":   
   RUN insur\PolCopy.p (BUFFER POLCOM, BUFFER PRODUCT, BUFFER PRODSTR, OUTPUT LI_NewSerNo).
   ASSIGN LC_WORK = RETURN-VALUE.
   IF LC_WORK <> "" THEN DO:
      MESSAGE "An Error Occured while Creating Certficate!" SKIP(1)
              "Error Code:" LC_Work SKIP(1)
      AMEND-REC = ?.
      MESSAGE "Certificate was Not Created!"
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO OCOVER-POL, RETURN "ERROR".
   END.
   FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                         AND B-POLCOM.Product   = POLCOM.Product
                         AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN DO:
      MESSAGE "Could not Find Policy:"  POLCOM.Product "/" POLCOM.Policy_No "Header Record!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "System Error".
      UNDO OCOVER-POL, RETURN "ERROR".
   END.
   ASSIGN LI_PolSeq = B-POLCOM.Policy_Seq.   /* Save Found Certificate No */
   /* Check if there is any Pending Certificate as Proposal */
   FIND FIRST B-POLCOM WHERE B-POLCOM.Rec_Type  = "0"
                         AND B-POLCOM.Product   = POLCOM.Product
                         AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF AVAILABLE B-POLCOM THEN DO:
      IF B-POLCOM.Policy_Seq > LI_PolSeq
         THEN LI_PolSeq = B-POLCOM.Policy_Seq.
   END.
   
   ASSIGN LI_PolSeq = LI_PolSeq + 1.
   
   FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = LI_NewSerNo 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE B-POLCOM THEN DO:
      MESSAGE "Policy Serial# " + Trim(String(LI_NewSerNo,">>>>>>>9")) +
                 "was just Created and could not be Found!" SKIP(1)
               "Please, Inform System Administrator." SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "System Error".
      UNDO OCOVER-POL, RETURN "ERROR".
   END.
   ASSIGN AMEND-REC               = RECID(B-POLCOM)       /* Returned */
          B-POLCOM.Rec_Type       = "0"                   /* Proposal */
          B-POLCOM.Policy_Seq     = LI_PolSeq
          B-POLCOM.NbrAmend       = 0
          B-POLCOM.Proposal       = POLCOM.Pol_SerNo 
          B-POLCOM.Issued         = ?
          B-POLCOM.Inception      = TODAY
          B-POLCOM.Expiry         = POLCOM.Expiry
          B-POLCOM.EndInception   = ?
          B-POLCOM.Endors_No      = 0
          B-POLCOM.Status_Code    = "0"
          B-POLCOM.Status_Date    = TODAY
          B-POLCOM.PropSigned     = yes
          B-POLCOM.PolicySigned   = no
          B-POLCOM.User_No        = GI_UserNo
          B-POLCOM.UWLevel        = 0
          B-POLCOM.OldSystem      = no
          B-POLCOM.AB_Share       = POLCOM.AB_Share WHEN POLCOM.Src_of_Bus = "1"
          B-POLCOM.AB_Ref         = POLCOM.AB_Ref   WHEN POLCOM.Src_of_Bus = "1"
          B-POLCOM.OtherData      = STRING(TODAY,"99/99/9999") + "," +
                                    STRING(TIME,"HH:MM") + "," +
                                    GC_Agency + "," +
                                    TRIM(STRING(GI_UserNo))
          LC_Work = "Certificate Proposal# " + TRIM(STRING(B-POLCOM.Proposal, ">>>>>>>9"))  + 
                      " Policy# " + TRIM(STRING(B-POLCOM.Policy_No, ">>>>>>>9")) + 
                              "-" + STRING(B-POLCOM.Policy_Seq, "9999") + 
                      " Serial# " + TRIM(STRING(B-POLCOM.Pol_SerNo, ">>>>>>>9")).
   RUN SYSLOG IN DQ-LIB1 (LC_Work).
   LL_Done = yes.
   MESSAGE "Certificate was Created, Please Make" SKIP
           "Changes as required and Proceed the" SKIP
           "same way as for a New Business." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
END.
IF NOT LL_Done THEN DO:
   MESSAGE "Certificate was Not Created!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "ERROR".
END.
RETURN "".
