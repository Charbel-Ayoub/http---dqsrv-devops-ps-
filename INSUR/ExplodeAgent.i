/* File: insur\ExplodeAgent.i
   Used in: insur\CrSubCom.p and
            insur\CrStpTax.p
   Needs: insur\DefAgtGrp.i at the beginning of the Calling Program.
*/            
PROCEDURE ExplodeAgent:
DEF INPUT PARAMETER cAgent AS CHAR NO-UNDO.
DO:
  FOR EACH T-AGTMBR:
      DELETE T-AGTMBR.
  END.
  ASSIGN iNbrAgt = 0.
  FOR EACH AGTGRP WHERE AGTGRP.Agt_Code = cAgent NO-LOCK:
      iNbrAgt = iNbrAgt + 1.
      CREATE T-AGTMBR.
      ASSIGN T-AGTMBR.MbrAgent = AGTGRP.MbrAgent
             T-AGTMBR.AgtShare = AGTGRP.AgtShare.
  END.
  IF iNbrAgt = 0 THEN DO:
     CREATE T-AGTMBR.
     ASSIGN T-AGTMBR.MbrAgent = cAgent
            T-AGTMBR.AgtShare = 100.
  END.
END.
RETURN "".
END PROCEDURE.
