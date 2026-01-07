/* Create AlpCom Record From Transaction Order Record 
   J.R.
*/

{incl\sysvar.i}
DEF PARAMETER BUFFER B-ORDTRN FOR ORDTRN.

DEF VAR LI_PARTNERPIN AS INT  INIT 0 NO-UNDO.
DEF VAR LC_type       AS CHAR NO-UNDO.
DEF VAR LC_WORK       AS CHAR NO-UNDO.

IF B-ORDTRN.OrdTrn_Fees = 0 OR B-ORDTRN.Ordtrn_ComRate = 0 THEN RETURN "".

IF NUM-ENTRIES(B-ORDTRN.Acc_Key,"/") > 0  THEN DO:
    FIND POLCOM WHERE POLCOM.Rec_Type  = "1"
                  AND POLCOM.Product   = ENTRY(1,B-ORDTRN.Acc_Key,"/")             
                  AND POLCOM.Policy_No = int(ENTRY(2,B-ORDTRN.Acc_Key,"/")) NO-LOCK NO-ERROR.
    IF AVAIL POLCOM THEN DO:
       FIND FIRST posolet WHERE posolet.agt_code = Polcom.agt_code USE-INDEX BYAGTCODE NO-LOCK NO-ERROR.
       IF AVAIL posolet THEN DO:
          FIND banks WHERE banks.bankno = posolet.posno NO-LOCK NO-ERROR.
          IF AVAIL banks THEN li_partnerpin = banks.pin.
          lc_type = ENTRY(1,B-ORDTRN.OrdTrn_Type,"-").
    
          FIND FIRST ALPCOM WHERE ALPCOM.ORDTRN_FISCAL  = B-ORDTRN.ORDTRN_FISCAL
                              AND ALPCOM.ORDTRN_STATION = B-ORDTRN.ORDTRN_STATION
                              AND ALPCOM.ORDTRN_NO      = B-ORDTRN.ORDTRN_NO
                              AND ALPCOM.ORDTRN_SEQ     = B-ORDTRN.ORDTRN_SEQ NO-LOCK NO-ERROR.
          IF AVAIL ALPCOM  THEN RETURN "".
          ELSE DO:
            DO TRANSACTION
                ON ERROR  UNDO,  RETURN "ERROR"
                ON ENDKEY UNDO,  RETURN "ERROR"
                ON STOP   UNDO,  RETURN "ERROR"
                ON QUIT   UNDO,  RETURN "ERROR": 
              LC_WORK = CAPS(Polcom.Product).
              LC_work = STRING(ASC(substr(string(LC_WORK,"XXX"),1,1)),"99") +
                        STRING(ASC(substr(string(LC_WORK,"XXX"),2,1)),"99") +
                        STRING(ASC(substr(string(LC_WORK,"XXX"),3,1)),"99") +
                        STRING(asc(LC_type),"99").
              CREATE ALPCOM.
              ASSIGN ALPCOM.Agt_Code       = Polcom.Agt_Code
                     ALPCOM.ComValue       = YEAR(B-ORDTRN.Op_Date) * 100 + MONTH(B-ORDTRN.Op_Date)
                     ALPCOM.Cur_Code       = B-ORDTRN.Acc_CurCode
                     ALPCOM.ComSerNo       = INT(LC_work)
                     ALPCOM.SrcPin         = Li_PartnerPin
                     ALPCOM.IntrodAgt      = Polcom.IntrodAgt
                     ALPCOM.Product        = Polcom.Product
                     ALPCOM.Policy_No      = Polcom.Policy_No
                     ALPCOM.FundCode       = B-ORDTRN.FundCode
                     ALPCOM.OpAmount       = B-ORDTRN.ORDTRN_FEES
                     ALPCOM.Pct            = B-ORDTRN.Ordtrn_ComRate
                     ALPCOM.PctAmt         = ROUND(B-ORDTRN.ORDTRN_FEES * B-ORDTRN.Ordtrn_ComRate / 100,2)
                     ALPCOM.PolicyYear     = Polcom.Und_Yr
                     ALPCOM.ORDTRN_FISCAL  = B-ORDTRN.ORDTRN_FISCAL
                     ALPCOM.ORDTRN_STATION = B-ORDTRN.ORDTRN_STATION
                     ALPCOM.ORDTRN_NO      = B-ORDTRN.ORDTRN_NO
                     ALPCOM.ORDTRN_SEQ     = B-ORDTRN.ORDTRN_SEQ.
            END.
          END.
       END.
    END.
END.
RETURN "".
