{incl\sysvar.i}

def var PD_BrdDate  as INT            NO-UNDO.

def var lc_Work     as char           no-undo.
def var lc_Policy   as char           no-undo.
def var ld_totfc    as dec   extent 7 no-undo.
def var ld_totlc    as dec   extent 7 no-undo.
def var lc_types    as char           no-undo.
def var lc_rectype  as char           no-undo.
def var lc_Agent    as char           no-undo.
def var lc_AgtName  as char           no-undo.
def var lc_PHName   as char           no-undo.
def var lc_CurDesc  as char           no-undo.
def var lc_CurDes4  as char           no-undo.
def var ld_TaxRate  as dec            no-undo.
def var ld_CurRate  as dec            no-undo.
def var li_BordNo   as int            no-undo.
def var i           as int            no-undo.
def var LD_Discount as dec            no-undo.
def var li_Page     as int            no-undo.

def temp-table b-combrd no-undo like combrd.
def stream R-STREAM.
assign lc_types = "Commission,Introd.Com.,Override,Adjustment,Tax/Stamps,Discount,Adv/Com."
       PD_BrdDate = 199902
       LD_TaxRate = 5
       li_BordNo  = 0.
output STREAM R-STREAM to "C:\IMS\COMBRD.PRN".
for each agent no-lock,
    each comfile where comfile.agt_code = agent.agt_code
                   and comfile.comvalue = PD_BrdDate no-lock
    break by comfile.agt_code
          by comfile.cur_code:
    if first-of(comfile.agt_code) or
       first-of(comfile.cur_code) then do:
       RUN lib\GetAName.p (comfile.agt_code, no, OUTPUT LC_AgtName).
       RUN lib\GetCYDes.p (comfile.cur_code, no, OUTPUT LC_Work).
       ASSIGN LC_CurDesc = ENTRY(1, LC_Work)
              LC_CurDes4 = ENTRY(2, LC_Work).
       run lib\GetCYRat.p (TODAY, comfile.cur_code, OUTPUT LD_CurRate).
       ASSIGN LC_Agent = comfile.agt_code
              ld_totfc = 0
              ld_totlc = 0
              LI_Page  = 0.
       PAGE STREAM R-STREAM.
       DISPLAY STREAM R-STREAM
               GC_CoName    AT 1    FORMAT "X(50)"
                 "Date:"    TO 70   
                 TODAY              FORMAT "99/99/9999" SKIP
               "COMMISSIONS BORDEREAU OF" AT 30
                 "Page:"     TO 70
                  LI_Page           FORMAT ">>9"
               "Agent:" AT 5
                 LC_Agent "-" LC_AgtName
                 "Currency:" TO 60
                 LC_CurDesc         FORMAT "X(20)" SKIP(1)
          WITH FRAME B-Hdr NO-BOX NO-LABELS STREAM-IO USE-TEXT.
    end.
    
    assign i = integer(COMFILE.RecType) + 1
           lc_rectype = entry(i, lc_types)
           ld_totfc [i] = ld_totfc [i] + comfile.FC_ComAmt 
           ld_totlc [i] = ld_totlc [i] + comfile.LC_ComAmt
           LC_Policy = "".

    IF i < 4 THEN DO:
       assign ld_totfc [6] = ld_totfc [6] + comfile.FC_Discount
              ld_totlc [6] = ld_totlc [6] + comfile.LC_Discount.
       FIND SUBFYL WHERE SUBFYL.Sub_SerNo = COMFILE.ComSerNo NO-LOCK NO-ERROR.
       IF AVAILABLE SUBFYL THEN DO:
          RUN lib\GetPName.p (SUBFYL.PIN, no, OUTPUT LC_PHName).
          LC_Policy = SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>>9")).
       END.
    END.

    DISPLAY STREAM R-STREAM
            LC_Policy   AT 5   FORMAT "X(12)"  COLUMN-LABEL "Policy No"
       WITH FRAME B-Det DOWN STREAM-IO USE-TEXT.

    if last-of(comfile.agt_code) or
       last-of(comfile.cur_code) then do:
       create b-combrd.
       assign li_BordNo                 = li_BordNo + 1
              b-COMBRD.Agt_Code         = COMFILE.Agt_Code
              b-COMBRD.BordSerNo        = li_BordNo
              b-COMBRD.BrdDate          = PD_BrdDate
              b-COMBRD.BrdStatus        = "G"
              b-COMBRD.Cur_Code         = COMFILE.Cur_Code
              b-COMBRD.FC_TotCom        = ld_totfc[1] + ld_totfc[2] + ld_totfc[3]
              b-COMBRD.FC_Adjustment    = ld_totfc[4]
              b-COMBRD.FC_StpTax        = ld_totfc[5]
              b-COMBRD.FC_Discount      = ld_totfc[6]
              b-COMBRD.FC_Advance       = ld_totfc[7]
              b-COMBRD.FC_Net           = b-COMBRD.FC_TotCom + b-COMBRD.FC_Adjustment +
                                          b-COMBRD.FC_StpTax + b-COMBRD.FC_Discount   +
                                          b-COMBRD.FC_Advance
              b-COMBRD.LC_Net           = (IF COMFILE.Cur_Code = "01"
                                              THEN b-COMBRD.FC_Net
                                              ELSE ROUND(b-COMBRD.FC_Net * LD_CurRate, 2))
              b-COMBRD.FC_Tax           = (IF AGENTS.Agt_Tax 
                                              THEN ROUND(b-COMBRD.FC_Net * LD_TaxRate / 100, 2)
                                              ELSE 0).
    end.
end.
output STREAM R-STREAM close.

output STREAM R-STREAM to "C:\IMS\COMBRDS.PRN".
for each b-combrd no-lock:
    display STREAM R-STREAM
              b-COMBRD.Agt_Code
              b-COMBRD.BordSerNo
              b-COMBRD.BrdDate
              b-COMBRD.BrdStatus
              b-COMBRD.Cur_Code
              b-COMBRD.FC_TotCom
              b-COMBRD.FC_Adjustment
              b-COMBRD.FC_StpTax
              b-COMBRD.FC_Discount
              b-COMBRD.FC_Advance
              b-COMBRD.FC_Net
              b-COMBRD.LC_Net
              b-COMBRD.FC_Tax
       with frame xxx down no-box width 240 stream-io use-text.
end.
OUTPUT STREAM R-STREAM CLOSE.
