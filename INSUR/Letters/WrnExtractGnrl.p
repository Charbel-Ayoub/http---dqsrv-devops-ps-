/* -----------------------------------------------------------------------------
  Purpose:     Extract Data from Unpaid files and create warnings file 
  PARAMETERS:  INPUT : Pl_Date Extraction Date  
               action values: 2 - Warning Letter
                              9 - Policy should be cancelled
                             10 - Warning Bordereau
----------------------------------------------------------------- */

DEF INPUT PARAMETER PL_date     AS DATE NO-UNDO.

&SCOPED-DEFINE LTRW_MONTHS      3
&SCOPED-DEFINE CANC_MONTHS      2

DEF VAR   LC_Action             AS CHAR NO-UNDO.
DEF VAR   Li_Pol                AS INT  NO-UNDO.
DEF VAR   Ld_WrkDate            AS DATE NO-UNDO.
DEF VAR   Ld_ThisMnth           AS DATE NO-UNDO.
DEF VAR   Ld_LTRWmnth           AS DATE NO-UNDO.
DEF VAR   LD_PRVDATE            AS DATE NO-UNDO.
DEF VAR   Ld_Today              AS DATE NO-UNDO.
DEF VAR   LC_Skip               AS CHAR NO-UNDO.
DEF VAR   Ld_CPMnth             AS DATE NO-UNDO.
DEF VAR   LL_LtrWdone           AS LOG  NO-UNDO.


DEF VAR LC_MSG                  AS CHAR             NO-UNDO.
DEF VAR MAIN-WIN                AS WIDGET-HANDLE    NO-UNDO.
DEF VAR LH_PMSG                 AS WIDGET-HANDLE    NO-UNDO.
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

DEF BUFFER BF-WARNINGS  FOR WARNINGS.

{incl\Sysvar.i}
{incl\Getprog.i}
{incl\Dq-Lookup.i}  

DEF BUFFER B-UNPAID FOR UNPAID.
DEF TEMP-TABLE Dummy NO-UNDO FIELD Dummy-Field AS CHAR FORMAT 'X(1)'.
CREATE Dummy.
ASSIGN Dummy-Field = "U".

/*FIND FIRST WARNINGS WHERE warnings.wrn_status   = "W" NO-LOCK NO-ERROR.
IF AVAILABLE WARNINGS THEN DO:
    ASSIGN LD_PRVDATE = WARNINGS.Extract_Date.
    FOR EACH WARNINGS WHERE WARNINGS.Extract_Date = LD_PRVDATE NO-LOCK:
        FIND BF-WARNINGS WHERE RECID(BF-WARNINGS) = RECID(WARNINGS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE BF-WARNINGS THEN DO:
            IF LOCKED BF-WARNINGS THEN DO: 
                MESSAGE "Some Records Are Locked, Please Try Again Later".
                RETURN "ERROR".
            END.
        END.
        DELETE BF-WARNINGS.
    END.
END.*/

Ld_Today = TODAY. 

ASSIGN LC_MSG = "Extracting Warnings Please Wait!"
       LI_POL = 0.

MAIN-WIN = CURRENT-WINDOW:HANDLE.
RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, YES, YES, INPUT-OUTPUT LH_PMSG).

EXTR_WARNG:
DO TRANSACTION
   ON ERROR  UNDO EXTR_WARNG, RETURN "ERROR"
   ON ENDKEY UNDO EXTR_WARNG, RETURN "ERROR"
   ON STOP   UNDO EXTR_WARNG, RETURN "ERROR"
   ON QUIT   UNDO EXTR_WARNG, RETURN "ERROR":
    
    FOR EACH Product WHERE LOOKUP("WRNNG",Product.PRODUCTSCOPE) > 0 USE-INDEX Product NO-LOCK, 
        EACH DUMMY   NO-LOCK, 
        EACH Unpaid  WHERE Unpaid.Prm_status  = DUMMY.Dummy-field 
                       AND Unpaid.Product     = Product.Product
                       AND LOOKUP(UNPAID.ReferCode,"POL#") > 0     NO-LOCK,
        EACH SUBFYL  WHERE SUBFYL.SUB_SERNO = UNPAID.SERIALNO NO-LOCK,
        EACH Polcom  WHERE Polcom.Rec_Type    = "1"
                       AND Polcom.Product     = UNPAID.product 
                       AND Polcom.Policy_no   = UNPAID.policy_no
                       AND INDEX("IA",Polcom.Status_Code) > 0 NO-LOCK, 
       /*Polcom.Pol_Serno = Unpaid.ReferNo NO-LOCK ,*/
        EACH Currency WHERE Currency.Cur_Code = Polcom.Cur_Code   NO-LOCK 
        BREAK BY Unpaid.Product
              BY Unpaid.Policy_no
              BY SUBFYL.ISSUED: 

        IF Product.AlProduct THEN NEXT.
        /*IF Polcom.Rec_Type <> "1" OR Polcom.Status_Code <> "I" THEN NEXT.*/
        
        ASSIGN LC_Skip = DQ-LOOKUP("SkipWarning",Polcom.OtherData,"","=").
        IF LC_Skip = "Yes" THEN NEXT.
        
        IF (UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC) <= 0 THEN NEXT.
        IF (UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC) <= ROUND((UNPAID.TotalFC - UNPAID.Discount - UNPAID.AddDiscountFC) * 0.05,2) THEN NEXT.
        

        IF LOOKUP("WRN-BRD",Product.PRODUCTSCOPE) > 0  THEN DO:   
            ASSIGN Ld_WrkDate    = (IF SUBFYL.ISSUED < SUBFYL.inception THEN SUBFYL.inception ELSE SUBFYL.ISSUED)
                   Ld_WrkDate    = DATE(MONTH(Ld_WrkDate),1,YEAR(Ld_WrkDate))
                   Ld_ThisMnth   = DATE(MONTH(Ld_Today),1,YEAR(Ld_Today)).
              
            IF Ld_WrkDate > Ld_ThisMnth THEN NEXT.
    
            ASSIGN Ld_LTRWmnth = Ld_WrkDate .
            RUN lib\AddMth.p(INPUT-OUTPUT Ld_LTRWmnth,{&LTRW_MONTHS}).
            IF Ld_LTRWmnth > Ld_ThisMnth THEN NEXT . 
          /*  FIND FIRST BF-WARNINGS WHERE BF-Warnings.ReferCode    = UNPAID.ReferCode
                                     AND BF-Warnings.Serialno     = UNPAID.SerialNo
                                     AND BF-WARNINGS.Wrn_Status   = "D"
                                     AND BF-Warnings.Wrn_Action   = "10" NO-LOCK NO-ERROR.
            IF AVAIL BF-Warnings THEN NEXT.  */
            ASSIGN LC_action = "10".
            RUN CREAT_WRN_REC (BUFFER UNPAID, PL_DATE, LC_ACTION).
        END.
        ELSE DO:
           IF LI_POL = UNPAID.POLICY_NO THEN NEXT.
           ASSIGN  LI_POL        = UNPAID.POLICY_NO  
                   LC_Action     = "" 
                   LL_LtrWdone   = NO.
                 
           ASSIGN Ld_WrkDate    = (IF SUBFYL.ISSUED < SUBFYL.inception THEN SUBFYL.inception ELSE SUBFYL.ISSUED)
                  Ld_WrkDate    = DATE(MONTH(Ld_WrkDate),1,YEAR(Ld_WrkDate))
                  Ld_ThisMnth   = DATE(MONTH(Ld_Today),1,YEAR(Ld_Today)).
           
           IF Ld_WrkDate > Ld_ThisMnth THEN NEXT.
    
           ASSIGN Ld_LTRWmnth = Ld_WrkDate .
           RUN lib\AddMth.p(INPUT-OUTPUT Ld_LTRWmnth,{&LTRW_MONTHS}).
    
           IF Ld_LTRWmnth > Ld_ThisMnth THEN NEXT . 
           
           FIND FIRST BF-WARNINGS WHERE BF-Warnings.ReferCode    = UNPAID.refercode
                                    AND BF-Warnings.Serialno     = UNPAID.serialno
                                    AND BF-WARNINGS.Wrn_Status   = "D"
                                    AND BF-Warnings.Wrn_Action   = "2" NO-LOCK NO-ERROR.
           IF AVAILABLE BF-WARNINGS THEN DO:
              ASSIGN Ld_CPMnth   = DATE(MONTH(BF-Warnings.Extract_date),1,YEAR(BF-Warnings.Extract_date)) /*bf-warnings.extract_date*/
                     LL_LtrWdone = TRUE.
           END.
    
           IF Ld_Thismnth >= Ld_LTRWmnth AND NOT LL_ltrWdone THEN DO: 
               ASSIGN LC_Action = "2". 
               RUN CREAT_WRN_REC (BUFFER UNPAID, PL_DATE, LC_ACTION).
               NEXT.
           END.
           RUN lib\AddMth.p(INPUT-OUTPUT Ld_CPMnth,{&CANC_MONTHS}).
           IF LL_LtrWDone AND Ld_Thismnth >= Ld_CPmnth THEN DO:
               ASSIGN LC_Action = "9" .
               RUN CREAT_WRN_REC (BUFFER UNPAID, PL_DATE, LC_ACTION).
           END.
           
        END.
        
           
        /* END. */
      /*  i = i + 1.
        IF /*GL_Develop AND*/ i = 5 THEN LEAVE.  /*test*/     */
    END.

END.

RUN lib\Message.p (MAIN-WIN, "", {&MSG-FONT}, {&MSG-COLOR}, YES, YES, INPUT-OUTPUT LH_PMSG).

RETURN "".


PROCEDURE CREAT_WRN_REC:
/*Create Warning Record */
DEF PARAMETER BUFFER B-UNPAID       FOR UNPAID.
DEF INPUT PARAMETER  PL_date        AS DATE NO-UNDO.
DEF INPUT PARAMETER  PC_details     AS CHAR NO-UNDO.

Create-Wrn:
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":
      
      CREATE Warnings.
      ASSIGN Warnings.Extract_date = PL_date
             Warnings.Refercode    = B-UNPAID.refercode
             Warnings.Serialno     = B-UNPAID.serialno
             Warnings.Product      = B-UNPAID.product
             Warnings.Policy_no    = B-UNPAID.policy_no
             Warnings.Wrn_action   = Pc_details
             Warnings.Wrn_lapsdate = ?
             Warnings.Wrn_status   = "W".
      
      RELEASE Warnings.
END.
RETURN "".
END PROCEDURE.

