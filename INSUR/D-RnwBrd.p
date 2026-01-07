{incl\sysvar.i}

DEF INPUT PARAMETER PD_FromDate AS DATE NO-UNDO.
DEF INPUT PARAMETER PD_ToDate   AS DATE NO-UNDO.
DEF INPUT PARAMETER PC_Status   AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_FileName AS CHAR NO-UNDO.

DEF SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE ims.SUBFYL.
DEF SHARED TEMP-TABLE T-TOTALS NO-UNDO
    FIELD T-Product AS CHAR FORMAT "XXX"
    FIELD T-Cur     AS CHAR FORMAT "XX"
    FIELD Nbr       AS INT  FORMAT ">>>,>>9"
    FIELD Net       AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Charges   AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Cost      AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Fixed     AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Stamps    AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Tax       AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    FIELD Total     AS DEC  EXTENT 2 FORMAT ">>>,>>>,>>>,>>9.99<"
    INDEX T-TOTALS  IS PRIMARY UNIQUE T-Product T-Cur
    INDEX T-BYCUR   T-Cur T-Product.

DEF VAR LC_Product  AS CHAR NO-UNDO.
DEF VAR LC_PHolder  AS CHAR NO-UNDO.
DEF VAR LC_InsName  AS CHAR NO-UNDO.
DEF VAR LC_CurDesc  AS CHAR NO-UNDO.
DEF VAR LC_Remarks  AS CHAR NO-UNDO.

DEF STREAM R-Renewal.
FORM HEADER
     CAPS(GC_CoName)  FORMAT "X(40)"
     LC_Product AT 58 FORMAT "X(60)"
     "Page:" TO 197
     PAGE-NUMBER(R-Renewal) FORMAT ">>>9" SKIP
     "User:" GC_UserID FORMAT "X(16)"
     "From:" TO 62
     PD_FromDate FORMAT "99/99/9999"
     "To:" 
     PD_ToDate   FORMAT "99/99/9999" SKIP
     "Status:" TO 62 
     PC_Status FORMAT "X(40)"
     "Date:" TO 197
     TODAY FORMAT "99/99/9999" SKIP(1)
     "Policy No.   Policy Holder / Insured                Renewal# Inception  Expiry     Frq C/Y          Net Premium             Charges               Total W    Payer Ac CC        Discount Agent   Com% Notes (*)"
     "------------ -------------------------------------- -------- ---------- ---------- --- ---- ------------------- ------------------- ------------------- - -------- -- -- --------------- ----- ------ ----------"
     WITH FRAME R-Header PAGE-TOP COLUMN 1 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

OUTPUT STREAM R-Renewal TO VALUE(PC_FileName) PAGED PAGE-SIZE 70.
FOR EACH T-SUBFYL NO-LOCK,
    EACH POLCOM   OF T-SUBFYL NO-LOCK,
    EACH PERSONS  WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK,
    EACH PRODUCT  OF POLCOM NO-LOCK,
    EACH CURRENCY OF T-SUBFYL NO-LOCK
    BREAK BY T-SUBFYL.Product:

    IF FIRST-OF(T-SUBFYL.Product) OR
       LINE-COUNTER(R-Renewal) > 66 THEN DO:
       LC_Product = CAPS(PRODUCT.Prod_Desc) + " RENEWALS".
       PAGE STREAM R-Renewal.
       VIEW STREAM R-Renewal FRAME R-Header.
    END.
    
    ASSIGN LC_PHolder = {incl\FullName.i}
           LC_Remarks = "".
    IF POLCOM.PIN <> POLCOM.InsPIN THEN DO:
       RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_InsName).
       ASSIGN LC_PHolder = LC_PHolder + "/" + LC_InsName.
    END.
    IF POLCOM.Expiry < PD_FromDate THEN
       LC_Remarks = LC_Remarks + "/O".
    LC_Remarks = (IF POLCOM.Fac_Share > 0 
                     THEN ("F" + TRIM(STRING(POLCOM.Fac_Share,">>9.99%")))
                     ELSE "") + LC_Remarks.
    DISPLAY STREAM R-Renewal
            T-SUBFYL.Product +  "/"  + Trim(String(T-SUBFYL.Policy_No,">>>>>>>9")) 
                                COLUMN-LABEL "Policy No."   FORMAT "X(12)"
            LC_PHolder          COLUMN-LABEL "Policy Holder/Insured Name" FORMAT "X(38)"
            T-SUBFYL.Endors_No  COLUMN-LABEL "Renewal#" WHEN T-SUBFYL.Endors_No > 1
            T-SUBFYL.Inception  COLUMN-LABEL "Inception"
            T-SUBFYL.Expiry     COLUMN-LABEL "Expiry"
            CAPS(T-SUBFYL.Pay_Frq) COLUMN-LABEL "Frq" FORMAT " X(2)"
            CURRENCY.Cur_Short  COLUMN-LABEL "C/Y" FORMAT "X(4)"
            T-SUBFYL.FC_Net 
            T-SUBFYL.FC_Charges WHEN T-SUBFYL.FC_Charges > 0
            T-SUBFYL.FC_Total 
            /*
            T-SUBFYL.LC_Net 
            T-SUBFYL.LC_Charges WHEN T-SUBFYL.LC_Charges > 0
            T-SUBFYL.LC_Total */
            T-SUBFYL.Who_Pays   COLUMN-LABEL "W"
            T-SUBFYL.Acc_PIN    COLUMN-LABEL "Payer"
            T-SUBFYL.Acc_PIN_Seq COLUMN-LABEL "Ac" WHEN T-SUBFYL.Acc_PIN_Seq > 0
            T-SUBFYL.CC_Seq      COLUMN-LABEL "CC" WHEN T-SUBFYL.CC_Seq > 0
            T-SUBFYL.Discount    WHEN T-SUBFYL.Discount > 0 
            T-SUBFYL.Agt_Code   COLUMN-LABEL "Agent" FORMAT "X(5)"
            T-SUBFYL.Com_Rate   COLUMN-LABEL "Com%" WHEN T-SUBFYL.Com_Rate > 0
                                FORMAT ">9.99%"
            LC_Remarks          FORMAT "X(10)"
            /* POLCOM.Com1_Rate POLCOM.Com2_Rate */
       WITH FRAME R-Detail DOWN NO-BOX NO-LABEL USE-TEXT STREAM-IO WIDTH 240.
    IF LAST-OF(T-SUBFYL.Product) THEN DO:
       DISPLAY STREAM R-Renewal
               " " SKIP
               "(*) Fn% = n% Facultative   /O = OLD" SKIP
          WITH FRAME R-EMPTY NO-BOX NO-LABEL USE-TEXT STREAM-IO WIDTH 240.
       FOR EACH T-TOTALS WHERE T-TOTALS.T-Product = T-SUBFYL.Product NO-LOCK:
           RUN lib\GetCYDes.p (T-TOTALS.T-Cur, no, OUTPUT LC_CurDesc).
           LC_CurDesc = ENTRY(1,LC_CurDesc).
           DISPLAY STREAM R-Renewal
                   T-TOTALS.Nbr                 AT 9
                   "Policies in"
                   LC_CurDesc    FORMAT "X(20)"
                   T-TOTALS.Net[1]              TO 112
                   T-TOTALS.Charges[1]          TO 131
                   T-TOTALS.Total[1]            TO 151
              WITH FRAME R-TotCur NO-BOX NO-LABEL USE-TEXT STREAM-IO WIDTH 240.
       END.
    END.
END.
OUTPUT STREAM R-Renewal CLOSE.
