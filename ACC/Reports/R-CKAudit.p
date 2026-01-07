{incl\sysvar.i}

def var iPrevious       LIKE OGCHK.CheckNo NO-UNDO.
def var iCkNo           LIKE OGCHK.CheckNo NO-UNDO.
def var dCkAmount       LIKE CFLOWDET.CheckAmt NO-UNDO.
def var cGap            AS CHAR NO-UNDO.
def var iGap            AS INT  NO-UNDO.
def var i               LIKE OGCHK.CheckNo NO-UNDO.
def var cStatus         AS CHAR NO-UNDO.
def var cSignedBy       AS CHAR NO-UNDO.
def var cDeliveredTo    AS CHAR NO-UNDO.
def var iNbr            AS INT  NO-UNDO.
def var iErr            AS INT  NO-UNDO.
def var cBankAcc        AS CHAR NO-UNDO.
def var iTotal          AS INT  NO-UNDO.

DEF STREAM R-STREAM.

ASSIGN cGap = "*** MISSING ***".
OUTPUT STREAM R-STREAM TO VALUE(GC_Dir + "CKAUDIT.Prn") PAGED PAGE-SIZE 70.
FORM HEADER
        CAPS(GC_CoName)           AT  5    FORMAT "X(45)"
        "Date:"                   AT 112
        TODAY                              FORMAT "99/99/9999" 
        SKIP
        "CHECKS AUDIT REPORT"     AT 54
           "Time:"                AT 112
           STRING(TIME, "HH:MM:SS")        FORMAT "X(8)"
        "-------------------"     AT 54
           "Page:"                AT 112
           TRIM(STRING(PAGE-NUMBER(R-STREAM),">>>>9"))  FORMAT "X(6)" SKIP(1)
        "Bank A/c#" AT 5 
           cBankAcc   FORMAT "X(100)" SKIP(1)
         WITH FRAME REP-HEADER PAGE-TOP COLUMN 1 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO .
VIEW STREAM R-STREAM FRAME REP-HEADER.

for each ogchk no-lock,
    each bankac where BANKAC.PIN = OGCHK.PIN
                  and BANKAC.PIN_Seq = OGCHK.PIN_Seq NO-LOCK,
    each currency where CURRENCY.Cur_Code = BANKAC.Cur_Code NO-LOCK 
    BREAK BY OGCHK.PIN
          BY BANKAC.CheckSource
          BY OGCHK.CheckNo:
    IF FIRST-OF(BANKAC.CheckSOurce) THEN DO:
       iPrevious = 0.
       RUN lib\GetAcNam.p (OGCHK.PIN, BANKAC.CheckSource, no, OUTPUT cBankAcc).
       cBankAcc = TRIM(STRING(OGCHK.PIN,">>>>>>>>9")) + "-" + 
                  STRING(BANKAC.CheckSource,"99") + " - " + cBankAcc.
       PAGE STREAM R-STREAM.
    END.
    iNbr = iNbr + 1.
    IF OGCHK.StlDocNo <> "" THEN DO:
       FIND cflowdet where CFLOWDET.CFYear  = INTEGER(SUBSTR(OGCHK.StlDocNo,1,4))
                       and CFLOWDET.CFDocNo = INTEGER(SUBSTR(OGCHK.StlDocNo,5)) no-lock no-error.
    END.    
    IF iPrevious > 0 THEN DO:
       ASSIGN iGap = OGCHK.CheckNo - iPrevious - 1.
       IF iGap > 0 THEN DO:
          ASSIGN iErr  = iErr + iGap
                 iCkNo = iPrevious + 1
                 cStatus = "* MISSING " + (IF iGap = 1 THEN "*" ELSE "...")
                 cSignedBy = ""
                 cDeliveredTo = "".
          
          DISPLAY STREAM R-STREAM
                  iCkNo @ OGCHK.CheckNo  FORMAT ">>>>>>>>9"
                  OGCHK.CheckNo        WHEN 1 = 2
                  OGCHK.CheckDate      WHEN 1 = 2
                  OGCHK.PIN_Seq        WHEN 1 = 2
                  dCkAmount            WHEN 1 = 2
                  CURRENCY.Cur_Short   WHEN 1 = 2
                  cStatus 
                  cSignedBy           
                  cDeliveredTo
             with frame xxx down no-box stream-io width 240.
          DOWN STREAM R-STREAM 1 with frame xxx down no-box width 240.
          IF iGap > 1 THEN DO:
             ASSIGN cStatus = "  " + TRIM(STRING(iGap,">>>,>>9")) + " CHECKS *"
                    iCkNo   = OGCHK.CheckNo - 1.
             DISPLAY STREAM R-STREAM
                     iCkNo @ OGCHK.CheckNo FORMAT ">>>>>>>>9"
                     OGCHK.CheckNo        WHEN 1 = 2
                     OGCHK.CheckDate      WHEN 1 = 2
                     OGCHK.PIN_Seq        WHEN 1 = 2
                     dCkAmount            WHEN 1 = 2
                     CURRENCY.Cur_Short   WHEN 1 = 2
                     cStatus 
                     cSignedBy           
                     cDeliveredTo
                with frame xxx down no-box stream-io width 240.
             DOWN STREAM R-STREAM 1 with frame xxx down no-box width 240.
          END.
          DOWN STREAM R-STREAM 1 with frame xxx down no-box width 240.
       END.
    END.
    ASSIGN cStatus      = CAPS(ENTRY(INTEGER(OGCHK.RecType), "Pending,Issued,Cancelled,Void,Delivered,Signed+Cancelled"))
           cSignedBy    = CAPS(REPLACE(CFLOWDET.SignedBy,","," & "))
           cDeliveredTo = CAPS(ENTRY(1,OGCHK.DeliveredTo,"|"))
           dCkAmount    = - CFLOWDET.CheckAmt.
    DISPLAY STREAM R-STREAM
            OGCHK.CheckNo  AT 5 COLUMN-LABEL "CHECK  NO" FORMAT ">>>>>>>>9"
            OGCHK.CheckDate     COLUMN-LABEL "DATED"
            OGCHK.PIN_Seq       COLUMN-LABEL "A#"
            dCkAmount           COLUMN-LABEL "CHECK AMOUNT" WHEN OGCHK.StlDocNo <> "" AND AVAILABLE CFLOWDET
            CURRENCY.Cur_Short  COLUMN-LABEL "C/Y"
            cStatus             COLUMN-LABEL "STATUS" FORMAT "X(18)"
            cSignedBy           COLUMN-LABEL "SIGNED BY" FORMAT "X(24)"
            cDeliveredTo        COLUMN-LABEL "DELIVERED TO" FORMAT "X(30)"
       with frame xxx down stream-io width 240.
    DOWN STREAM R-STREAM 1 with frame xxx down no-box width 240.
    iPrevious = OGCHK.CheckNo.

    IF LAST-OF(BANKAC.CheckSOurce) THEN DO:
       ASSIGN iTotal = iNbr + iErr
              cStatus = TRIM(STRING(iTotal, ">>>,>>9")) + " CHECKS, WITH " +
                        TRIM(STRING(iNbr,   ">>>,>>9")) + " OK" +
                        (IF iErr = 0  
                            THEN " WITH NO GAPS."
                            ELSE (", AND " + TRIM(STRING(iErr,">>>,>>9")) + 
                                  " MISSING.")).
       DISPLAY STREAM R-STREAM 
               "" SKIP
               cStatus AT 5 FORMAT "X(100)"
         WITH FRAME SSS NO-LABELS NO-BOX width 240.
       ASSIGN iPrevious = 0
              iNbr = 0
              iErr = 0.
    END.

END.
OUTPUT STREAM R-STREAM CLOSE.
