/* Create ALP Products commission file */
/* ************* J. R. *************** */

DEF INPUT PARAMETER Pc_ComValue AS INT NO-UNDO.
DEF VAR LD_Amount           AS DEC  NO-UNDO.
DEF VAR LC_Work             AS CHAR NO-UNDO.
DEF VAR LI_RoundLC          AS INT  NO-UNDO.
DEF VAR LD_CurRate          AS DEC  NO-UNDO.


RUN lib\GetCYDes.p  ("01", no, OUTPUT LC_Work).
ASSIGN LI_RoundLC = INTEGER(ENTRY(3, LC_Work)).

FOR EACH ALPCOM WHERE ALPCOM.COMVALUE = Pc_ComValue NO-LOCK
    BREAK BY ALPCOM.ComValue 
          BY ALPCOM.Agt_Code 
          BY ALPCOM.Cur_Code 
          BY ALPCOM.ComSerNo:
    IF FIRST-OF(ALPCOM.ComSerNo) THEN DO:
       ASSIGN LD_Amount = 0.
    END.

    ASSIGN LD_Amount = LD_Amount + ALPCOM.PctAmt.
    RUN lib\GetCYRat.p (TODAY, ALPCOM.Cur_Code, OUTPUT LD_CurRate).

    IF LAST-OF(ALPCOM.ComSerNo) THEN DO:
       CreatCom:
       DO TRANSACTION
            ON ERROR  UNDO CreatCom,  RETURN "ERROR"
            ON ENDKEY UNDO CreatCom,  RETURN "ERROR"
            ON STOP   UNDO CreatCom,  RETURN "ERROR"
            ON QUIT   UNDO CreatCom,  RETURN "ERROR": 
        FIND COMFILE WHERE COMFILE.Agt_Code    = ALPCOM.Agt_Code
                       AND COMFILE.ComValue    = ALPCOM.ComValue
                       AND COMFILE.Cur_Code    = ALPCOM.Cur_Code
                       AND COMFILE.RecType     = "9"      
                       AND COMFILE.ComSerNo    = ALPCOM.ComSerNo NO-LOCK NO-ERROR.
        IF NOT AVAIL COMFILE THEN DO:
            CREATE COMFILE.
            ASSIGN COMFILE.Agt_Code    = ALPCOM.Agt_Code
                   COMFILE.ComValue    = ALPCOM.ComValue
                   COMFILE.Cur_Code    = ALPCOM.Cur_Code
                   COMFILE.RecType     = "9"      /*ALP Product*/
                   COMFILE.ComSerNo    = ALPCOM.ComSerNo.
                    
        END. /* if not avail comfile */
        ELSE DO:
            FIND COMFILE WHERE COMFILE.Agt_Code    = ALPCOM.Agt_Code
                           AND COMFILE.ComValue    = ALPCOM.ComValue
                           AND COMFILE.Cur_Code    = ALPCOM.Cur_Code
                           AND COMFILE.RecType     = "9"      
                           AND COMFILE.ComSerNo    = ALPCOM.ComSerNo EXCLUSIVE NO-WAIT NO-ERROR.
            IF NOT AVAIL COMFILE THEN UNDO CreatCom, RETRY.
        END.
        ASSIGN COMFILE.ComStatus   = "U"
               COMFILE.PolYear     = 0
               COMFILE.PolDuration = 0
               COMFILE.FC_ComAmt   = LD_Amount
               COMFILE.LC_ComAmt   = ROUND((LD_Amount * LD_CurRate), LI_RoundLC)
               COMFILE.FC_Discount = 0
               COMFILE.LC_Discount = 0
               COMFILE.ComType     = "C"      
               COMFILE.ComRate     = 0
               COMFILE.IntRate     = 0
               COMFILE.OvrRate     = 0
               COMFILE.AppliedRate = 0
               COMFILE.SrcAgt      = "".
                
       END. /* transaction */
    END. /* if last-of */
END. 

RETURN "".
  
