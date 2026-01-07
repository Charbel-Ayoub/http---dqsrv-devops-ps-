DEF INPUT PARAMETER LD_ExtrDate AS DATE NO-UNDO.

{Incl\Sysvar.i}
{incl\GetNewDate.i}
{insur\funds\placeorder.i "new"}
{insur\funds\gen_actg.i "new"}

DEF VAR LI_I            AS INT   NO-UNDO.
DEF VAR LD_ProcDate     AS DATE  NO-UNDO.
DEF VAR LD_MaxDate      AS DATE  NO-UNDO.
DEF VAR LC_LstFd        AS CHAR  NO-UNDO.
DEF VAR LC_LstCy        AS CHAR  NO-UNDO.
DEF VAR ll_NotAllPrcsd  AS LOG   NO-UNDO.
DEF VAR LC_MSG          AS CHAR  NO-UNDO.

/*DEF NEW SHARED TEMP-TABLE T-ORDDET   LIKE OrdDet.
DEF NEW SHARED TEMP-TABLE T-OrdPlace LIKE OrdPlace.
DEF NEW SHARED TEMP-TABLE T-OrdTrn   LIKE OrdTrn.
*/
DEFINE NEW SHARED TEMP-TABLE T-OrdDet   NO-UNDO LIKE ORDDET.
DEFINE NEW SHARED TEMP-TABLE t-ordplace NO-UNDO LIKE ORDPLACE.
DEFINE NEW SHARED TEMP-TABLE T-ORDTRN   NO-UNDO LIKE ORDTRN.

RUN GetMaxDate.

IF LD_ExtrDate = ? OR LD_ExtrDate > LD_MaxDate THEN DO:
    RETURN "Invalid Date!".
END.

RUN TmpDet_Query.

RUN SimulateOrders.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

RUN ProcessOrders.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

/******************** Internal Procedures ********************/

PROCEDURE GetMaxDate:
    ASSIGN LD_ProcDate  = TODAY
           LI_I       = 15.
    REPEAT:
        ASSIGN LD_MAXDATE = GetNewDate("01", LD_ProcDate, STRING(LI_I,"99") + "D", TRUE, TRUE, FALSE).
        IF YEAR(LD_MAXDATE) = YEAR(LD_Procdate) THEN LEAVE.
        LI_I = LI_I - 1.
        IF LI_I < 0 THEN ASSIGN LD_MAXDATE = LD_ProcDate.
    END.
END PROCEDURE.


PROCEDURE TmpDet_Query:
    DEF VAR LI_NBR          AS INT NO-UNDO.
    DEF VAR li_lockentry    AS INT NO-UNDO.
        
    FOR EACH T-ORDDET:
        DELETE T-ORDDET.
    END.
    FOR EACH T-ORDTRN:
        DELETE T-ORDTRN.
    END.
    FOR EACH T-ORDplace:
        DELETE T-ORDplace.
    END.
    
    ASSIGN LC_LstFd = ""
           LC_LstCy = ""
           ll_NotAllPrcsd = FALSE.
    
    RUN getLockEntry(OUTPUT li_lockentry).
     
    FOR EACH ORDDET WHERE ORDDET.OrdDet_Status = "W" AND ORDDET.MinTrnDate <= LD_ProcDate NO-LOCK,
        EACH funds  WHERE funds.fundcode = orddet.fundcode 
                      AND FUNDS.FUNDTYPE <> "1" 
                      AND FUNDS.StatusCode = "" NO-LOCK,
        EACH ordhdr where ORDHDR.Fiscal_Year = orddet.fiscal_year and
                          ORDHDR.Station_No  = ORDdet.Station_No and
                          ORDHDR.Order_No    = ORDdet.Order_No no-lock 
                          /*break by ORDHDR.Trns_Type*/ : 
        /*IF ORDDET.OrdDet_Amount = 0 and ORDDET.OrdDet_Unit = 0 then next. 
         not needed at SNA since internaly we r doing the prcess of fund manager*/
         RUN UpdateFundRate.
        ASSIGN LI_NBR = LI_NBR + 1.
        IF LI_NBR > li_lockentry THEN do:
            ll_NotAllPrcsd = true.
            LEAVE.
        END.
    
        CREATE T-ORDDET.
        BUFFER-COPY ORDDET TO T-ORDDET.
        IF LOOKUP(ORDDET.FUNDCODE,LC_LstFd) = 0 THEN LC_LstFd = LC_LstFd + "," + ORDDET.FUNDCODE.
        IF LOOKUP(ORDDET.ACC_CURCODE,LC_LstCy) = 0 THEN LC_LstCy = LC_LstCy + "," + ORDDET.ACC_CURCODE.
        
    END.
    /*IF gl_develop THEN MESSAGE "LI_NBR: " LI_NBR.*/
    
    ASSIGN LC_LstFd = SUBSTR(LC_LstFd,2)
           LC_LstCy = SUBSTR(LC_LstCy,2).

END.



PROCEDURE GetLockEntry:
    DEF OUTPUT PARAMETER pi_lockentry AS INT NO-UNDO.
    DEF VAR              LI_LockValue AS INT NO-UNDO.
    
    FIND CODES WHERE CODES.Tbl_Name = "_System.INI"
                 AND CODES.Code     = "_PrcsOrdrNofRecrds" NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN DO:
        ASSIGN LI_LockValue    = 7000.
        CREATE codes.
        ASSIGN codes.Tbl_Name   = "_System.INI"
               CODES.Code      = "_PrcsOrdrNofRecrds" 
               Codes.eng_full  = "PrcsOrdrNofRecrds=" + string(LI_LockValue)
               Codes.eng_short = "int" .
    END.
    PI_lockEntry = INT(TRIM(ENTRY(2,CODES.Eng_Full, "="))).
END.



PROCEDURE SimulateOrders:

    FOR EACH T-OrdPlace:
        DELETE T-OrdPlace.
    END.

    RUN TmpDet_Query.
    RUN Insur\Funds\ProcessOrder.p (LD_ProcDate,"W","","",0,0,TRUE,OUTPUT LC_MSG).
    IF RETURN-VALUE <> "" THEN RETURN LC_MSG.

END.


PROCEDURE ProcessOrders:

    DEF VAR LI_PREF AS INT NO-UNDO.
    DEF VAR LD_VDATE AS DATE NO-UNDO.

    FOR EACH T-ORDTRN:
        DELETE T-ORDTRN.
    END.

    CONF-ORDER:
    DO TRANSACTION 
       ON ERROR  UNDO CONF-ORDER, LEAVE CONF-ORDER
       ON ENDKEY UNDO CONF-ORDER, LEAVE CONF-ORDER
       ON STOP   UNDO CONF-ORDER, LEAVE CONF-ORDER
       ON QUIT   UNDO CONF-ORDER, LEAVE CONF-ORDER:
        
       FIND FIRST T-ORDPLACE NO-LOCK NO-ERROR.
       IF AVAIL T-OrdPlace THEN DO:
          RUN Insur\Funds\Create_FundMGR.p(OUTPUT LI_PREF).
            IF RETURN-VALUE <> "" THEN DO:
               LC_MSG = "Could Not Create Summary Record ".
               UNDO CONF-ORDER, RETURN LC_MSG.
            END.
       END.
       ASSIGN LD_VDATE = TODAY.     
       RUN Insur\Funds\ProcessOrder.p (LD_VDATE,"L","","",0,0,FALSE,OUTPUT LC_MSG).
       IF RETURN-VALUE <> "" OR LC_MSG <> "" THEN DO:
          UNDO CONF-ORDER, RETURN RETURN-VALUE.
       END.

    END.
    RETURN "".
END.

PROCEDURE UpdateFundRate:

    FOR EACH FUNDS NO-LOCK,
        EACH FUNDRATE WHERE FUNDRATE.RateYear  = STRING(YEAR(TODAY),"9999")
                        AND FUNDRATE.FundCode  = FUNDS.FundCode 
                        AND FUNDRATE.FUNDMonth = MONTH(TODAY) EXCLUSIVE-LOCK:
        IF FUNDS.FundType <> "2" THEN NEXT.
        ASSIGN FUNDRATE.Updatd_Rate[DAY(TODAY)] = "Y".
    END.

    RETURN "".
END PROCEDURE.    
