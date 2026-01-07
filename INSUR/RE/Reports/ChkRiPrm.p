DEF VAR LD_FromDate AS DATE NO-UNDO.
DEF VAR LD_ToDate   AS DATE NO-UNDO.
DEF STREAM R-STREAM.

ASSIGN LD_FromDate = DATE(2,1,1999)
       LD_ToDate   = DATE(3,1,1999).
RUN CheckRICessions.

PROCEDURE CheckRICessions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_ErrFile      AS CHAR     NO-UNDO.
DEF VAR LI_Errors       AS INT      NO-UNDO.
DEF VAR LI_SErrors      AS INT      NO-UNDO.
DEF VAR iCur            AS INT      NO-UNDO.
DEF VAR LD_RINet        AS DEC      NO-UNDO.
DEF VAR LC_RINet        AS CHAR     NO-UNDO.
DEF VAR LD_RIDif        AS DEC      NO-UNDO.
DEF VAR LI_RINbr        AS INT      NO-UNDO.
DEF VAR LD_TotDif       AS DEC EXTENT 2 NO-UNDO.
DEF VAR LD_MaxRINet     AS DEC      NO-UNDO.
DEF VAR LR_RIRecID      AS RECID    NO-UNDO.
DEF VAR LD_SMaxRINet    AS DEC      NO-UNDO.
DEF VAR LD_AdjRINet     AS DEC      NO-UNDO.

ASSIGN LC_ErrFile = "C:\ims\arope\RIPD9902.prn"
       LD_TotDif  = 0
       LI_Errors  = 0
       LI_SErrors = 0.
OUTPUT STREAM R-STREAM TO VALUE(LC_ErrFile) PAGED PAGE-SIZE 70.
FOR EACH JOURNAL NO-LOCK,
    EACH SUBFYL WHERE SUBFYL.Sub_Journal = JOURNAL.Sub_Journal
                  AND SUBFYL.Issued >= LD_FromDate
                  AND SUBFYL.Issued <  LD_ToDate 
                  AND SUBFYL.FC_Net <> 0 NO-LOCK,
    EACH CURRENCY OF SUBFYL NO-LOCK:
    IF SUBFYL.Product = "GRH" THEN NEXT.
     /* DISPLAY STREAM R-STREAM
                SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>9")) +
                     (IF SUBFYL.Endors_No > 0 THEN ("/" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>9"))) ELSE "")
                                    COLUMN-LABEL "Policy No / End#"  FORMAT "X(17)"
                SUBFYL.Sub_Type     COLUMN-LABEL "St" 
                SUBFYL.Issued       COLUMN-LABEL "Issued on"    FORMAT "99/99/9999"
                SUBFYL.Pol_SerNo    COLUMN-LABEL "Pol. s/n"     FORMAT ">>>>>>>>9"
                CURRENCY.Cur_Short  COLUMN-LABEL "C/Y"
                SUBFYL.FC_Net       COLUMN-LABEL "Issued Net"   FORMAT "->>>,>>>,>>>,>>9.99<"
          WITH FRAME XXX DOWN NO-BOX STREAM-IO WIDTH 230. */

    ASSIGN iCur        = INTEGER(SUBFYL.Cur_Code)
           LD_RINet    = 0
           LC_RINet    = "=("
           LI_RINbr    = 0
           LD_MaxRINet = 0
           LR_RIRecID  = ?.
    FOR EACH CESSION WHERE CESSION.Product   = SUBFYL.Product
                       AND CESSION.Policy_No = SUBFYL.Policy_No
                       AND CESSION.Pol_SerNo = SUBFYL.Pol_SerNo
                       AND CESSION.Rec_Sign >= "0"
                       AND CESSION.Rec_Sign <= "3"
                       AND CESSION.Rec_Type = "1" 
                       AND CESSION.Created_On >= LD_FromDate
                       AND CESSION.Created_On < LD_ToDate
                       AND CESSION.NetPremium <> 0 NO-LOCK:
        /* DISPLAY STREAM R-STREAM
                CESSION.CSerNo     TO 19 FORMAT ">>>>>>>>9"
                CESSION.Created_on AT 22 FORMAT "99/99/9999"
                CESSION.Pol_SerNo  AT 33 FORMAT ">>>>>>>>9"
                CESSION.Rec_Sign         FORMAT "X(4)"
                CESSION.NetPremium       FORMAT "->>>,>>>,>>>,>>9.99<"
          WITH FRAME RIC-Frame DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 230. */

        ASSIGN LI_RINbr = LI_RINbr + 1 
               LD_RINet = LD_RINet + CESSION.NetPremium
               LC_RINet = LC_RINet + " " + TRIM(STRING(CESSION.NetPremium,"+>>>,>>>,>>>,>>9.99<")).
        IF ABSOLUTE(CESSION.NetPremium) > LD_MaxRINet THEN DO:
           ASSIGN LD_MaxRINet  = ABSOLUTE(CESSION.NetPremium)
                  LD_SMaxRINet = CESSION.NetPremium
                  LR_RIRecID   = RECID(CESSION).
        END.
     END.
     ASSIGN LD_RIDif = SUBFYL.FC_Net - LD_RINet.
     IF LD_RIDif <> 0 THEN DO:
        IF LD_RINet = 0 AND LI_RINbr > 0 THEN NEXT.
        
        ASSIGN LD_TotDif[iCur] = LD_TotDif[iCur] + LD_RIDif
               LD_AdjRINet = LD_SMaxRINet + LD_RIDif
               LC_RINet    = (IF ABSOLUTE(LD_RIDif) > 1 THEN "* " ELSE "  ") +
                             LC_RINet + 
                             " ) D: " + TRIM(STRING(LD_RIDif,"->>>,>>>,>>>,>>9.99<")) +
                             " A: "  + TRIM(STRING(LD_SMaxRINet,"->>>,>>>,>>>,>>9.99<")) +
                             " => " + TRIM(STRING(LD_AdjRINet,"->>>,>>>,>>>,>>9.99<")).
        DISPLAY STREAM R-STREAM 
                SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>9")) +
                     (IF SUBFYL.Endors_No > 0 THEN ("/" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>9"))) ELSE "")
                                    COLUMN-LABEL "Policy No / End#"  FORMAT "X(17)"
                SUBFYL.Sub_Type     COLUMN-LABEL "Ty" 
                SUBFYL.Issued       COLUMN-LABEL "Issued on"    FORMAT "99/99/9999"
                SUBFYL.Pol_SerNo    COLUMN-LABEL "Pol. s/n"     FORMAT ">>>>>>>>9"
                SUBFYL.FC_Net       COLUMN-LABEL "Issued Net"   FORMAT "->>>,>>>,>>>,>>9.99<"
                CURRENCY.Cur_Short
                  COLUMN-LABEL "C/Y"
             /* LD_RINet    AT 48   COLUMN-LABEL "R/I Net"      FORMAT "->>>,>>>,>>>,>>9.99<" */
                LD_RINet            COLUMN-LABEL "R/I Net"      FORMAT "->>>,>>>,>>>,>>9.99<"
                LC_RINet            COLUMN-LABEL "Difference"   FORMAT "X(75)"
          WITH FRAME RI-Frame DOWN NO-BOX /* NO-LABELS */ STREAM-IO WIDTH 230.
       ASSIGN LI_Errors  = LI_Errors  + 1
              LI_SErrors = LI_SErrors + (IF SUBSTR(LC_RINet,1,1) = "*" THEN 1 ELSE 0).
    END.
END.
DISPLAY STREAM R-STREAM
        "" SKIP
        "  #Errors:" LI_Errors  FORMAT ">>>,>>9" SKIP
        " To Check:" LI_SErrors FORMAT ">>>,>>9" SKIP
        "T-Dif/LBP:" LD_TotDif[1]  FORMAT "->>>,>>>,>>>,>>9.99<" SKIP
        "T-Dif/USD:" LD_TotDif[2]  FORMAT "->>>,>>>,>>>,>>9.99<"
   WITH FRAME VVV DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 230.
OUTPUT STREAM R-STREAM CLOSE.
RETURN "".
END PROCEDURE.
