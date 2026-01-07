/*   File: insur\SbUnused.p
  Purpose: Generate an Unused Subscription Record.
    Notes: PL_Policy = yes if PI_Number is an Unused POLICY NO.
                       no  if PI_Number is an Unused ENDORSEMENT NO.
*/

&SCOPED-DEFINE UNUSED-PIN        "_UNUSED-NO-PIN"
&SCOPED-DEFINE UNUSED-AGT        "_UNUSED-NO-AGT"

DEF INPUT PARAMETER PC_Product AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PL_Policy  AS LOG   NO-UNDO.
DEF INPUT PARAMETER PI_Number  AS INT   NO-UNDO.
DEF INPUT PARAMETER PD_Issued  AS DATE  NO-UNDO.

{\dqprog\incl\sysvar.i}

DEF BUFFER B-SUBFYL   FOR        SUBFYL.

DEF VAR LI_PIN        AS INT     NO-UNDO.
DEF VAR LC_AGT        AS CHAR    NO-UNDO.
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LC_SubJournal AS CHAR    NO-UNDO.
DEF VAR LI_SubSerNo   AS INT     NO-UNDO.

RUN lib\GetParam.p ("_SYSTEM.INI", {&UNUSED-PIN}, OUTPUT LC_Work).
  ASSIGN LI_PIN = INTEGER(LC_Work).
RUN lib\GetParam.p ("_SYSTEM.INI", {&UNUSED-AGT}, OUTPUT LC_AGT).

FIND PRODUCT WHERE PRODUCT.Product = PC_Product NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".
FIND BRANCH WHERE BRANCH.Br_Code = PRODUCT.Br_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE BRANCH  THEN RETURN "NO-BRANCH".

ASSIGN LC_SubJournal = BRANCH.Sub_Journal.
  
/************ Create Subscription Record *********************************/

ISSUE-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON ENDKEY UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON STOP   UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK
   ON QUIT   UNDO ISSUE-BLOCK, LEAVE ISSUE-BLOCK:

   CREATE SUBFYL.
   ASSIGN SUBFYL.Sub_Type    = (IF PL_Policy THEN "0" ELSE "1")
          SUBFYL.Product     = PC_Product
          SUBFYL.Policy_No   = (IF PL_Policy THEN PI_Number ELSE 0)
          SUBFYL.Endors_No   = (IF PL_Policy THEN 0 ELSE PI_Number)
          SUBFYL.Sub_SerNo   = - ((GI_UserNo * 1000) + INTEGER(GC_Station))
          SUBFYL.Pol_SerNo   = 0
          SUBFYL.Cur_Code    = "01"
          SUBFYL.Src_of_Bus  = "0"
          SUBFYL.PIN         = LI_PIN
          SUBFYL.Inception   = ?
          SUBFYL.Expiry      = ?
          SUBFYL.Issued      = PD_Issued
          SUBFYL.Is_Issued   = yes
          SUBFYL.Sub_Journal = LC_SubJournal
          SUBFYL.Sub_Status  = "P"
          SUBFYL.Acc_Dest    = ""
          SUBFYL.Agt_Code    = LC_Agt
          SUBFYL.IntrodAgt   = ""
          SUBFYL.Com_Rate    = 0
          SUBFYL.IntrodComRate = 0
          SUBFYL.Paid_in     = "0"
          SUBFYL.Pay_Frq     = "Y"
          SUBFYL.Pay_Mode    = "C"
          SUBFYL.Who_Pays    = "C"
          SUBFYL.Acc_PIN     = LI_PIN
          SUBFYL.Acc_PIN_Seq = 0
          SUBFYL.CC_Seq      = 0
          SUBFYL.Discount    = 0
          SUBFYL.AddDiscount = 0
          SUBFYL.FC_Net      = 0
          SUBFYL.FC_Charges  = 0
          SUBFYL.FC_Cost     = 0
          SUBFYL.FC_Fixed    = 0
          SUBFYL.FC_Stamps   = 0          
          SUBFYL.FC_Tax      = 0
          SUBFYL.FC_Total    = 0
          SUBFYL.LC_Net      = 0
          SUBFYL.LC_Charges  = 0
          SUBFYL.LC_Cost     = 0
          SUBFYL.LC_Fixed    = 0
          SUBFYL.LC_Stamps   = 0
          SUBFYL.LC_Tax      = 0
          SUBFYL.LC_Total    = 0.

   GET-SUBSERNO:
   REPEAT:
      FIND LAST B-SUBFYL USE-INDEX SUBSER NO-LOCK NO-ERROR.
      LI_SubSerNo = B-SUBFYL.Sub_SerNo + 1.
      ASSIGN SUBFYL.Sub_SerNo = LI_SubSerNo NO-ERROR.
      IF NOT ERROR-STATUS:ERROR AND LI_SubSerNo > 0 THEN LEAVE GET-SUBSERNO.
   END.
  
END. /* ISSUE-BLOCK */

RETURN "".

/* eof insur\SbUnused.p */
