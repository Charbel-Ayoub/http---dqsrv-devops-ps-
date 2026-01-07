{incl\sysvar.i}

DEF INPUT PARAMETER PD_FromDate AS DATE NO-UNDO.
DEF INPUT PARAMETER PD_ToDate   AS DATE NO-UNDO.
DEF INPUT PARAMETER PC_FileName AS CHAR NO-UNDO.

DEF SHARED TEMP-TABLE T-SUBFYL NO-UNDO LIKE ims.SUBFYL.

DEF VAR LC_Remarks      AS CHAR NO-UNDO.
DEF VAR LC_CoName       AS CHAR NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.
DEF VAR k               AS INT  NO-UNDO.
DEF VAR LC_Receipt      AS CHAR NO-UNDO.
DEF VAR LC_PHFullName   AS CHAR NO-UNDO.
DEF VAR LC_Address      AS CHAR EXTENT 5 NO-UNDO.
DEF VAR LC_Adr2         AS CHAR NO-UNDO.
DEF VAR LC_Adr3         AS CHAR NO-UNDO.
DEF VAR LC_Adr4         AS CHAR NO-UNDO.
DEF VAR LC_Adr5         AS CHAR NO-UNDO.
DEF VAR LC_PHolder      AS CHAR NO-UNDO.
DEF VAR LC_Amount       AS CHAR NO-UNDO.
DEF VAR LC_AmtDescr     AS CHAR NO-UNDO.
DEF VAR LC_AmtDesc1     AS CHAR NO-UNDO.
DEF VAR LC_AmtDesc2     AS CHAR NO-UNDO.
DEF VAR LC_PolicyNo     AS CHAR NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.
DEF VAR LD_PolIncep     AS DATE NO-UNDO.
DEF VAR LD_PolExpiry    AS DATE NO-UNDO.
DEF VAR LD_RcpIncep     AS DATE NO-UNDO.
DEF VAR LD_RcpExpiry    AS DATE NO-UNDO.
DEF VAR LC_InsName      AS CHAR NO-UNDO.
DEF VAR LC_Issued       AS CHAR NO-UNDO.

DEF STREAM R-Receipt.
FORM "Receipt NO:" AT 78
         LC_Receipt FORMAT "X(13)" SKIP(1)
     LC_PHFullName AT 4 FORMAT "X(80)" SKIP
     LC_Address[1] AT 4 FORMAT "X(40)" SKIP
     LC_Address[2] AT 4 FORMAT "X(40)" SKIP
     LC_Address[3] AT 4 FORMAT "X(40)" SKIP
     LC_Address[4] AT 4 FORMAT "X(40)" SKIP
     LC_Address[5] AT 4 FORMAT "X(40)" SKIP(1)
     "Received From:" TO 24
         LC_PHolder FORMAT "X(73)" SKIP(1)
     "The Due Premium:" TO 24
         LC_Amount  FORMAT "X(73)" SKIP
     LC_AmtDesc1 AT 26 FORMAT "X(75)" SKIP
     LC_AmtDesc2 AT 26 FORMAT "X(75)" SKIP(1)
     "On Policy No:" TO 24
         LC_PolicyNo FORMAT "X(13)"
         LC_Product  FORMAT "X(50)" SKIP(1)
     "Policy Period - From:" TO 26
         LD_PolIncep FORMAT "99/99/9999"
         " To:" 
         LD_PolExpiry FORMAT "99/99/9999" SKIP
     "Receipt Period - From:" TO 26
         LD_RcpIncep  FORMAT "99/99/9999"
         " To:" 
         LD_RcpExpiry FORMAT "99/99/9999" 
         LC_Remarks   FORMAT "X(20)" SKIP(1)
     LC_InsName AT 17 FORMAT "X(85)" SKIP(1)
     LC_Issued  AT  6 FORMAT "X(85)"
     LC_CoName  AT 6  FORMAT "X(85)"
     WITH FRAME R-Receipt COLUMN 1 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

ASSIGN LC_CoName = CAPS(GC_CoName).
OUTPUT STREAM R-Receipt TO VALUE(PC_FileName) PAGED PAGE-SIZE 32.
FOR EACH T-SUBFYL NO-LOCK,
    EACH POLCOM   OF T-SUBFYL NO-LOCK,
    EACH PERSONS  WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK,
    EACH PRODUCT  OF POLCOM NO-LOCK,
    EACH CURRENCY OF T-SUBFYL NO-LOCK:

    ASSIGN LC_PHFullName = PERSONS.Per_Title + " " + {incl\FullName.i}
           LC_Receipt   = STRING(T-SUBFYL.Endors_No,"99999999")
           LC_PHolder   = LC_PHFullName + " (" + TRIM(STRING(POLCOM.PIN,">>>>>>>9")) + ")"
           LC_Amount    = "**" + TRIM(STRING(T-SUBFYL.FC_Total,"->>>,>>>,>>>,>>9.99<")) + " " + CURRENCY.Cur_Short + "**"
           LC_PolicyNo  = POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No,">>>>>>>9"))
           LC_Product   = PRODUCT.Prod_Desc
           LD_PolIncep  = POLCOM.Inception
           LD_PolExpiry = POLCOM.Expiry
           LD_RcpIncep  = T-SUBFYL.Inception
           LD_RcpExpiry = T-SUBFYL.Expiry
           LC_Issued    = "Issued on " + STRING(T-SUBFYL.Issued,"99/99/9999")
           LC_Remarks   = (IF T-SUBFYL.Expiry = POLCOM.Expiry THEN "Last Receipt" ELSE "")
           LC_InsName   = ""
           LC_Address   = "".
    IF POLCOM.Adr_Seq > 0 THEN 
       RUN GetAddress.

    IF POLCOM.PIN <> POLCOM.InsPIN THEN DO:
       RUN lib\GetPName.p (POLCOM.InsPIN, no, OUTPUT LC_InsName).
       LC_InsName = "Insured: " + LC_InsName + " (" + TRIM(STRING(POLCOM.InsPIN,">>>>>>>9")) + ")".
    END.
    RUN lib\DecToWrd.p (T-SUBFYL.FC_Total, OUTPUT LC_AmtDescr).
    ASSIGN LC_AmtDescr = CAPS(CURRENCY.Cur_Desc) + " " + CAPS(LC_AmtDescr) + " ONLY.".
    IF LENGTH(LC_AmtDescr) > 75 THEN DO:
       ASSIGN k = R-INDEX(SUBSTR(LC_AmtDescr,1,75), " ")
              LC_AmtDesc1 = SUBSTR(LC_AmtDescr,1,(k - 1))
              LC_AmtDesc2 = SUBSTR(LC_AmtDescr,(k + 1)).
    END.
    ELSE DO:
       ASSIGN LC_AmtDesc1 = LC_AmtDescr
              LC_AmtDesc2 = "".           
    END.

    PAGE STREAM R-Receipt.
    DISPLAY STREAM R-Receipt
            LC_Receipt
            LC_PHFullName
            LC_Address[1] LC_Address[2] LC_Address[3] LC_Address[4] LC_Address[5]
            LC_PHolder 
            LC_Amount     LC_AmtDesc1   LC_AmtDesc2
            LC_PolicyNo
            LC_Product
            LD_PolIncep   LD_PolExpiry 
            LD_RcpIncep   LD_RcpExpiry  LC_Remarks
            LC_InsName 
            LC_Issued     LC_CoName
       WITH FRAME R-Receipt NO-BOX NO-LABEL USE-TEXT STREAM-IO WIDTH 240.
END.
OUTPUT STREAM R-Receipt CLOSE.
RETURN "".

PROCEDURE GetAddress:
   FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN
                  AND ADDRESS.Adr_Seq = POLCOM.Adr_Seq NO-LOCK NO-ERROR.
   IF NOT AVAILABLE ADDRESS THEN RETURN "".
   i = 1.
   IF ADDRESS.CoName <> "" THEN 
      ASSIGN LC_Address[i] = ADDRESS.CoName
             i = i + 1.
   ASSIGN LC_Address[i    ] = ADDRESS.Adr_Line1 
          LC_Address[i + 1] = ADDRESS.Adr_Line2 
          LC_Address[i + 2] = ADDRESS.Adr_Line3 
          LC_Address[i + 3] = (IF ADDRESS.Adr_Pobox <> "" 
                                  THEN ("P.O.Box: " + ADDRESS.Adr_Pobox)
                                  ELSE "").
RETURN "".
END PROCEDURE.
/*
.........1.........2.........3.........4.........5.........6.........7.........8.........9.........1.

                                                                             Receipt No: 99999999


   XXXX xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx. (99999999)
   xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxxx
   xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxxx
   xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxxx
   xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxxx
   P.O.Box xxxxxxxxxx

          Received From: xxxx xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx. (99999999)
                                                                            
        The Due Premium: **>>>,>>>,>>>,>>9.99< XXXX **                           
                         xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxx
                         xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxx

           On Policy No: XXX/99999999 xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.

   Policy Period - From: dd/mm/yyyy  To: dd/mm/yyyy       
  Receipt Period - From: dd/mm/yyyy  To: dd/mm/yyyy
      
                Insured: xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx. (99999999)

     Issued in XXXXXXXXXX on dd/mm/yyyy
     XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
     
*/
