OUTPUT TO "C:\IMS\AROPE\CLMRILL.prn" PAGED PAGE-SIZE 66.
FOR EACH CESSION WHERE CESSION.Rec_Type = "1"
                   AND CESSION.Class_Code = "MTR" 
                   AND CESSION.Rec_Sign   > "3"
                   AND CESSION.Rec_Sign   < "9"
                   AND CESSION.Created_on >= DATE(2,1,1999)
                   AND CESSION.Created_on <  DATE(3,1,1999)
                   AND CESSION.NetPremium <> 0 NO-LOCK,
    EACH CURRENCY OF CESSION NO-LOCK,
    EACH CLAIMDET FIELDS (ClaimSerNo RecType RecDate Cur_Code FC_Amount LC_Amount) 
                  WHERE CLAIMDET.ClaimSerial = CESSION.CSerNo NO-LOCK:
    DISPLAY CESSION.Product + "/" + TRIM(STRING(CESSION.Policy_No,">>>>>>>9"))
                                COLUMN-LABEL "Policy No" FORMAT "X(13)"
            ClaimSerNo
            ENTRY(INTEGER(CLAIMDET.RecType), ",X,L,C,R") 
                                COLUMN-LABEL "R" FORMAT "X(1)"
            (CLAIMDET.Cur_Code <> CESSION.Cur_Code) 
                                COLUMN-LABEL "ERR" FORMAT "yes/"
            CESSION.Cur_Code    COLUMN-LABEL "CS"
            CURRENCY.Cur_Short  COLUMN-LABEL "C/Y"
            CLAIMDET.Cur_Code   COLUMN-LABEL "CL"
            CESSION.NetPremium
            (ABSOLUTE(CESSION.NetPremium) <> ABSOLUTE(CLAIMDET.FC_Amount)) 
                                COLUMN-LABEL "ERR" FORMAT "###/"
            CLAIMDET.FC_Amount 
            CLAIMDET.LC_Amount
            ROUND(CLAIMDET.LC_Amount / CLAIMDET.FC_Amount, 4) 
                                COLUMN-LABEL "C/V Rate" FORMAT ">>>,>>9.9999<<<"
       WITH FRAME XXX DOWN STREAM-IO WIDTH 140.
END.
OUTPUT CLOSE.
