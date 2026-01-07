/*    File: insur\GetRISAR.p
   Purpose: Compute R/I Cession Net Premium & Sum at Risk
            Given the Policy Record & the Related Subscription Record
*/
DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER SUBFYL  FOR SUBFYL.
DEF OUTPUT PARAMETER dNetPremium LIKE CESSION.NetPremium  NO-UNDO.
DEF OUTPUT PARAMETER dSumAtRisk  LIKE CESSION.Sum_at_Risk NO-UNDO.

DEF VAR iPolSeq      AS INT   NO-UNDO.
IF NOT AVAILABLE POLCOM OR
   NOT AVAILABLE SUBFYL THEN RETURN "ERROR".
   
ASSIGN dNetPremium = 0
       dSumAtRisk  = 0
       iPolSeq     = (POLCOM.Policy_Seq * 100).

FOR EACH POLATM   WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK,
    EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.Product
                    AND PRODTMPL.Str_No  = POLCOM.Str_No
                    AND PRODTMPL.Cover   = POLATM.Cover 
                    AND PRODTMPL.SAR_Formula = "0" NO-LOCK:
    dSumAtRisk = dSumAtRisk + POLATM.SI_Amt.
END.

FOR EACH CESSION WHERE CESSION.Product    = POLCOM.Product
                   AND CESSION.Policy_No  = POLCOM.Policy_No
                   AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo
                   AND CESSION.Rec_Type   = "1"       /* Policy */
                   AND CESSION.Rec_Sign  <= "3" 
                   AND CESSION.Created_on = SUBFYL.Issued NO-LOCK:
    /* MESSAGE "Cs#:" CESSION.CSerNo SKIP
            "Crt:" STRING(CESSION.Created_on,"99/99/9999") SKIP
            "Prm:" CESSION.NetPremium SKIP
            "S/I:" CESSION.Sum_Insured SKIP
            "SAR:" CESSION.Sum_at_Risk. */
    ASSIGN dNetPremium = dNetPremium + CESSION.NetPremium.
END.

/* MESSAGE "PolSerNo:" POLCOM.Pol_SerNo SKIP
        "PolicySq:" POLCOM.Policy_Seq  "- Seq#:" iPolSeq SKIP
        "IssuedOn:" STRING(SUBFYL.Issued,"99/99/9999") SKIP(1)
        "Premium:"  dNetPremium SKIP
        "Sum@Risk:" dSumAtRisk. */
RETURN "".
