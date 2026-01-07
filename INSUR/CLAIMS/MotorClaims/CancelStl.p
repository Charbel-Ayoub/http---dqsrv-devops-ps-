DEF INPUT PARAM Pi_ClaimSerno    AS INT  NO-UNDO.
DEF INPUT PARAM Pi_CancelSeq     AS INT  NO-UNDO.
DEF INPUT PARAM Pi_NewClaimseq   AS INT  NO-UNDO.
DEF INPUT PARAM PD_StlAmt        AS DEC NO-UNDO.


DEF BUFFER B-ClaimItemTrn FOR ClaimItemTrn.
DEF BUFFER B-RecoveryDet  FOR RecoveryDet.
DEF BUFFER B-ClaimItem    FOR ClaimItem.

DEF VAR ld_Amount  AS DEC NO-UNDO.

Cancel-Items:
DO TRANSACTION
    ON ERROR  UNDO Cancel-Items, RETURN "ERROR"
    ON ENDKEY UNDO Cancel-Items, RETURN "ERROR"
    ON QUIT   UNDO Cancel-Items, RETURN "ERROR"
    ON STOP   UNDO Cancel-Items, RETURN "ERROR":

    FOR EACH ClaimItemTrn WHERE ClaimItemTrn.ClaimSerno = Pi_ClaimSerno 
                            AND ClaimItemTrn.ClaimSeq   = PI_CancelSeq NO-LOCK BREAK BY ClaimItemTrn.Pin :
        FIND ClaimItem WHERE ClaimItem.ClaimSerno       = ClaimItemTrn.ClaimSerno 
                         AND ClaimItem.CoverClass       = ClaimItemTrn.CoverClass
                         AND ClaimItem.ITEM             = ClaimItemTrn.ITEM
                         AND ClaimItem.ClaimantType     = ClaimItemTrn.ClaimantType 
                         AND ClaimItem.ClaimantNo       = ClaimItemTrn.ClaimantNo
                         AND ClaimItem.Pin              = ClaimItemTrn.Pin NO-ERROR.
        IF NOT AVAIL ClaimItem  THEN UNDO Cancel-Items,RETURN "Error".
        IF LOOKUP(ClaimItemTrn.ITEM,"DED,SPDED") = 0 THEN DO:
            ASSIGN ClaimItem.ClaimPaid = ClaimItem.ClaimPaid - ClaimItemTrn.ClaimPaid.
                
            CREATE B-ClaimItemTrn.
            BUFFER-COPY ClaimItemTrn TO B-ClaimItemTrn
                ASSIGN B-ClaimItemTrn.ClaimSeq  = Pi_NewClaimSeq
                       B-ClaimItemTrn.ClaimPaid = - ClaimItemTrn.ClaimPaid
                       Ld_Amount                = Ld_Amount  + ClaimItemTrn.Deductible.
        END.
            
        IF LAST-OF (ClaimItemTrn.Pin) THEN DO:
            IF LD_Amount <> 0  THEN DO:
                FIND B-ClaimItem WHERE B-ClaimItem.ClaimSerno = ClaimItemTrn.ClaimSerno
                                   AND B-ClaimItem.CoverClass = ClaimItemTrn.CoverClass
                                   AND B-ClaimItem.ITEM       = "Ded" NO-ERROR.
                IF NOT AVAIL B-ClaimItem THEN UNDO Cancel-Items ,RETURN "Error".
                ASSIGN B-ClaimItem.ClaimPaid =  B-ClaimItem.ClaimPaid + ld_Amount .
                IF B-ClaimItem.ClaimPaid > 0 THEN UNDO Cancel-Items,RETURN "Error".
                CREATE B-ClaimItemTrn.
                ASSIGN B-ClaimItemTrn.ClaimSerno   = Pi_ClaimSerno
                       B-ClaimItemTrn.CoverClass   = ClaimItemTrn.CoverClass
                       B-ClaimItemTrn.ITEM         = "Ded"
                       B-ClaimItemTrn.ClaimantType = B-ClaimItem.ClaimantType
                       B-ClaimItemTrn.ClaimantNo   = B-ClaimItem.ClaimantNo
                       B-ClaimItemTrn.Pin          = B-ClaimItem.Pin
                       B-ClaimItemTrn.ClaimSeq     = Pi_NewClaimSeq
                       B-ClaimItemTrn.ClaimEval    = B-ClaimItem.ClaimEval
                       B-ClaimItemTrn.ClaimPaid    = - Ld_Amount .
                
            END.
            ASSIGN ld_Amount = 0 .
        END.
    END.

    FOR EACH RecoveryDet WHERE RecoveryDet.ClaimSerno = Pi_ClaimSerno
                           AND RecoveryDet.ClaimSeq   = PI_CancelSeq NO-LOCK :
        CREATE B-RecoveryDet.
        BUFFER-COPY RecoveryDet TO B-RecoveryDet
               ASSIGN B-RecoveryDet.ClaimSeq = Pi_NewClaimSeq
                      B-RecoveryDet.RecovPaid = - RecoveryDet.RecovPaid.

    END.
    /*UNDO Cancel-Items, RETURN "Error".*/
END. /*Transaction*/

RETURN "".
