DEF VAR LD_FromDate AS DATE NO-UNDO.
DEF VAR LD_ToDate   AS DATE NO-UNDO.
DEF STREAM R-STREAM.

ASSIGN LD_FromDate = DATE(2,1,1999)
       LD_ToDate   = DATE(6,1,1999).
RUN CheckRICessions.

PROCEDURE CheckRICessions :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_ErrFile      AS CHAR NO-UNDO.
DEF VAR LI_Errors       AS INT  NO-UNDO.

ASSIGN LC_ErrFile = "C:\ims\arope\RIErrSub.prn".
OUTPUT STREAM R-STREAM TO VALUE(LC_ErrFile) PAGED PAGE-SIZE 70.
FOR EACH JOURNAL NO-LOCK,
    EACH SUBFYL WHERE SUBFYL.Sub_Journal = JOURNAL.Sub_Journal
                  AND SUBFYL.Issued >= LD_FromDate
                  AND SUBFYL.Issued <  LD_ToDate NO-LOCK,
    EACH CESSION WHERE CESSION.Product = SUBFYL.Product
                   AND CESSION.Policy_No = SUBFYL.Policy_No
                   AND CESSION.Pol_SerNo = SUBFYL.Pol_SerNo
                   AND CESSION.Rec_Sign >= "0"
                   AND CESSION.Rec_Sign <= "3"
                   AND CESSION.Rec_Type = "1" 
                   AND (CESSION.Created_On < LD_FromDate OR
                        CESSION.Created_On >= LD_ToDate) 
                   AND CESSION.NetPremium <> 0 NO-LOCK:
    /* DISREGARD (+) CESSIONS Created as Manual RI */
    IF SUBFYL.Sub_Type <> "0" AND
       CESSION.Rec_Sign = "0" THEN NEXT.
       
    DISPLAY CESSION.Product + "/" + TRIM(STRING(CESSION.Policy_No,">>>>>>>9")) +
                 (IF SUBFYL.Endors_No > 0 THEN ("/" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>9"))) ELSE "")
                                COLUMN-LABEL "Policy No / End#"  FORMAT "X(17)"
            SUBFYL.Sub_Type     COLUMN-LABEL "St" 
            SUBFYL.Issued       COLUMN-LABEL "Issued on"    FORMAT "99/99/9999"
            CESSION.Rec_Sign    COLUMN-LABEL "Cs" 
            CESSION.CSerNo      COLUMN-LABEL "Cess#"        FORMAT ">>>>>9"
            CESSION.Created_on  COLUMN-LABEL "Created on"   FORMAT "99/99/9999"
            CESSION.NetPremium  COLUMN-LABEL "Net Premium"  
       WITH FRAME XXX DOWN STREAM-IO WIDTH 130.
    ASSIGN /* CESSION.Created_on = SUBFYL.Issued */
           LI_Errors = LI_Errors + 1.
END.
OUTPUT STREAM R-STREAM CLOSE.
RETURN "".
END PROCEDURE.
