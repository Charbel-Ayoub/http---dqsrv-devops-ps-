def var dStamps   LIKE subfyl.lc_stamps no-undo.
def var dDiff     LIKE subfyl.lc_stamps no-undo.
def var dPosDif   LIKE subfyl.lc_stamps no-undo.
def var dNegDif   LIKE subfyl.lc_stamps no-undo.
def var dMthDif   LIKE subfyl.lc_stamps no-undo.
def var dNegMthDif   LIKE subfyl.lc_stamps no-undo.
def var dAllDif   LIKE subfyl.lc_stamps no-undo.
def var dNegAllDif   LIKE subfyl.lc_stamps no-undo.
def var dResDif   LIKE subfyl.lc_stamps no-undo.

def var dFromDate as date no-UNDO.
def var dToDate   as date no-UNDO.
assign dFromDate = date(6,1,2001).
output to c:\ims\sna\PropStamps.txt.
repeat: 
   if dToDate = date(10,1,2001) THEN LEAVE.
   run lib\AddMth.p(INPUT-OUTPUT dFromDate, 1).
   dToDate = dFromDate.
   run lib\AddMth.p(INPUT-OUTPUT dToDate, 1).
   DISPLAY "MONTH: " + SUBSTR(STRING(dFromDate,"99/99/9999"),4) FORMAT  "X(20)"
      WITH FRAME MMM DOWN NO-LABELS WIDTH 240.
   ASSIGN dMthDif = 0
          dNegMthDif = 0.
   for each journal no-lock:
       ASSIGN dPosDif = 0
              dNegDif = 0.
       for each subfyl where SUBFYL.Sub_Journal = journal.sub_journal
                         and subfyl.Issued >= dFromDate
                         and subfyl.Issued <  dToDate 
                         and subfyl.lc_Stamps <> 0 no-lock:
           dStamps = absolute(subfyl.lc_stamps).
           run lib\RoundUp.p (1000, INPUT-OUTPUT dStamps).
           ASSIGN dStamps = (IF subfyl.lc_stamps < 0 THEN - dStamps ELSE dStamps)
                  dDiff   = dStamps - subfyl.lc_stamps.
           IF dStamps > 0 THEN
              dPosDif = dPosDif + dDiff.
           ELSE
              dNegDif = dNegDif + dDiff.
          /*
            display trim(subfyl.product) + "/" + trim(string(subfyl.policy_no))
                    format "X(15)"
                    subfyl.lc_net
                    subfyl.lc_charges
                    subfyl.lc_cost
                    subfyl.lc_stamps
                    dStamps COLUMN-LABEL "New Stamps"
                    dDiff   COLUMN-LABEL "Difference"
               with frame xxx down stream-io width 240.
            pause 0.
          */
       end.
       ASSIGN dMthDif    = dMthDif + dPosDif
              dNegMthDif = dNegMthDif + dNegDif
              dResDif    = dPosDif + dNegDif.
       DISPLAY JOURNAL.Sub_Journal + " - "  + JOURNAL.Descr FORMAT "X(35)"
                        COLUMN-LABEL "J O U R N A L"
               dPosDif  AT 40 COLUMN-LABEL "(+) Difference"
               dNegDif        COLUMN-LABEL "(-) Difference"
               dResDif        COLUMN-LABEL "Total Difference"
          with frame ttt down  stream-io width 240.
   end.
   ASSIGN dAllDif = dAllDif + dMthDif
          dNegAllDif = dNegAllDif + dNegMthDif
          dResDif = dMthDif + dNegMthDif.
   DISPLAY "MONTH " + SUBSTR(STRING(dFromDate,"99/99/9999"),4)+
           " DIFFERENCE" FORMAT "X(24)" TO 35
           dMthDif AT 40
           dNegMthDif
           dResDif
      with frame ggg down no-labels stream-io width 240.
END.
dResDif = dAllDif + dNegAllDif.
DISPLAY "TOTAL DIFFERENCE" TO 35
           dAllDif AT 40
           dNegAllDif
           dResDif
      with frame ALLFRAME down no-labels stream-io width 240.
output close.
