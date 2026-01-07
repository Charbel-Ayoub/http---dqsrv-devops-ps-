/*  File: insur\DefAgtGrp.i
 Purpose: Agent Type Group Temp-Table
*/
DEF VAR iNbrAgt AS INT NO-UNDO.
DEF VAR dFCTotal  LIKE COMFILE.FC_ComAmt NO-UNDO.
DEF VAR dLCTotal  LIKE COMFILE.LC_ComAmt NO-UNDO.
DEF VAR dAmountFC LIKE COMFILE.FC_ComAmt NO-UNDO.
DEF VAR dAmountLC LIKE COMFILE.LC_ComAmt NO-UNDO.
DEF VAR rMaxShareRecID AS RECID NO-UNDO.
DEF VAR dMaxShare AS DEC NO-UNDO.
DEF VAR dFCDif  LIKE COMFILE.FC_ComAmt NO-UNDO.
DEF VAR dLCDif  LIKE COMFILE.LC_ComAmt NO-UNDO.
DEF VAR iComSeq AS DEC NO-UNDO.

DEF {1} SHARED TEMP-TABLE T-AGTMBR NO-UNDO 
    FIELD MbrAgent LIKE AGTGRP.MbrAgent
    FIELD AgtShare LIKE AGTGRP.AgtShare
    INDEX T-AGTMBR MbrAgent.
/* Moved to PROCEDURE ExplodeAgent
ASSIGN iNbrAgt = 0.

FOR EACH AGTGRP WHERE AGTGRP.Agt_Code = SUBFYL.Agt_Code NO-LOCK:
    iNbrAgt = iNbrAgt + 1.
    CREATE T-AGTMBR.
    ASSIGN T-AGTMBR.MbrAgent = AGTGRP.MbrAgent
           T-AGTMBR.AgtShare = AGTGRP.AgtShare.
END.
IF iNbrAgt = 0 THEN DO:
   CREATE T-AGTMBR.
   ASSIGN T-AGTMBR.MbrAgent = SUBFYL.Agt_Code
          T-AGTMBR.AgtShare = 100.
END.
*/
/* eof insr\DefAgtGrp.i */

