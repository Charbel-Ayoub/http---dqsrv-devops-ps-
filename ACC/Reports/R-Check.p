/* Program: acc\reports\AropeChk.p
   Purpose: Print AROPE Check 
   Param. : SHARED TEMP-TABLE T-CHECKS
                   FIELD T-CFYear 
                   FIELD T-CFDocNo 
                   FIELD T-CFSeq
   Author : B.Kassab        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "CHECKP"
&SCOPED-DEFINE REP_DESC         "Print Check"
&SCOPED-DEFINE REP_TABLE        CFLOWDET
&SCOPED-DEFINE WHERE-CLAUSE     
&SCOPED-DEFINE REP_SCOPE        R
&SCOPED-DEFINE PASS_RECID       yes
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       120
&SCOPED-DEFINE PAGE_LENGTH      90
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "acc\reports\"
&SCOPED-DEFINE PROG_NAME        "AropeCK.P"
&SCOPED-DEFINE REP_TEMP         "CHECK.PRN"
&SCOPED-DEFINE STOP-AT-END      no

&SCOPED-DEFINE TEST-MODE    yes   /* COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/

/* DEFINITIONS: *****************************************************/

DEF VAR REP-MSG1        AS CHAR                     NO-UNDO.
DEF VAR REP-MSG2        AS CHAR                     NO-UNDO.
DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR P_Filename      AS CHAR NO-UNDO.

ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM").

DEF STREAM R-STREAM.
/*
DEF SHARED TEMP-TABLE T-CHECKS
    FIELD T-CFYear   LIKE CFLOWDET.CFYear 
    FIELD T-CFDocNo  LIKE CFLOWDET.CFDocNo 
    FIELD T-CFSeq    LIKE CFLOWDET.CFSeq.
*/

{incl\Rep-Win.i}

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/
DEF VAR LI_Nbr          AS INT                      NO-UNDO.
DEF VAR LD_Date         AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_NewCntr      AS CHAR                     NO-UNDO.
DEF VAR LI_Station      AS INT                      NO-UNDO.
DEF VAR LI_DocNo        AS INT                      NO-UNDO.
DEF VAR LC_Work         AS CHAR     NO-UNDO.

DEF BUFFER CUR-BUFFER  FOR CURRENCY.

DEF VAR LC_PINDESC      AS  CHAR    NO-UNDO.
DEF VAR LC_WORDING      AS  CHAR    NO-UNDO.
DEF VAR LC_WORDING1     AS  CHAR    NO-UNDO.
DEF VAR LC_WORDING2     AS  CHAR    NO-UNDO.
DEF VAR LC_EXP          AS  CHAR    NO-UNDO.
DEF VAR LC_EXP1         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP2         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP3         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP4         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP5         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP6         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP7         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP8         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP9         AS  CHAR    NO-UNDO.
DEF VAR LC_EXP10        AS  CHAR    NO-UNDO.
DEF VAR LC_BANK         AS  CHAR    NO-UNDO.
def var lc_fcy          as  char    no-undo.
DEF VAR LC_FCAMT        AS  CHAR    NO-UNDO.
DEF VAR LC_AMOUNT       AS  CHAR    NO-UNDO.
DEF VAR LD_TOTAL        AS  DEC     NO-UNDO.
DEF VAR LI_LINE-COUNTER AS  INT     NO-UNDO.
DEF VAR LC_GLACC        AS  CHAR    NO-UNDO.
DEF VAR LC_GLDESC       AS  CHAR    NO-UNDO.
DEF VAR LC_DEBIT        AS  CHAR    NO-UNDO.
DEF VAR LC_CREDIT       AS  CHAR    NO-UNDO.
    
/* END VARIABLES.           *****************************************/

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

/* REPORT LOGIC STARTS HERE *****************************************/

ASSIGN LI_User    = GI_UserNo
       LD_Date    = TODAY.
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE {&PAGE_LENGTH}.

/*******   LOOP   ********/

    FOR EACH CFLOWDET WHERE  cfyear = 1999
                        and cfdocno =  240000182   NO-LOCK,
         EACH CFLOWTRN OF CFLOWDET NO-LOCK,
         EACH CURRENCY OF CFLOWDET NO-LOCK:
        
        DISPLAY STREAM R-STREAM 
            skip(6)
            string(cflowdet.CFYear,"9999") + "/" + string(cflowdet.CFDocNo,">>>>>>>>9") 
                    AT 8  FORMAT "X(15)"
            ABSOLUTE(cflowdet.CheckAmt)            TO 75 FORMAT "***,***,**9.99"
            Cur_Short
            skip(2)
            cflowdet.ChkDate            at 60
                            
        WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
        LC_PINDESC = drawer.
        RUN lib\DecToWrd.P(ABSOLUTE(CFLOWTRN.OCAMOUNT), OUTPUT LC_WORDING).
        LC_WORDING = "ONLY " + CAPS(LC_WORDING) + " " + CAPS(CURRENCY.Cur_Desc).
        IF LENGTH(LC_WORDING) > 80 THEN DO:
            run lib\StringCut.p (input 80 , input-output lc_wording).
            ASSIGN LC_WORDING1 = ENTRY(1,LC_WORDING,"|")
                   LC_WORDING2 = ENTRY(2,LC_WORDING,"|").
       END.
       ELSE DO :
            ASSIGN LC_WORDING1 = LC_WORDING
                   LC_WORDING2 = "".                   
       END.
       ASSIGN LC_Work    = STRING(CFLOWDET.CFDocNo,"99999999999")
              LI_Station = INTEGER(SUBSTR(LC_Work,1,4))
              LI_DocNo   = INTEGER(SUBSTR(LC_Work,5)).
       FIND FIRST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = STRING(CFLOWDET.CFYear,"9999") 
                             AND GLDOCHDR.Station_No  = LI_Station 
                             AND GLDOCHDR.Doc_No      = LI_DocNo 
                              NO-LOCK NO-ERROR.
       IF AVAILABLE GLDOCHDR THEN 
          LC_Exp = GLDOCHDR.Doc_Desc.
       ELSE
          LC_Exp = "".
              
       lc_exp1 = lc_exp. 
       if length(lc_exp) > 80 then do:        
        RUN lib\StringCut.p (input 80,input-output lc_exp).
        assign lc_exp1 = entry(1,lc_exp,"|")
               lc_exp2 = " ".
        if num-entries(lc_exp,"|") >= 2 then lc_exp2 = entry(2,lc_exp,"|").
       end.

       FIND PERSONS WHERE PERSONS.PIN = cflowdet.drawee NO-LOCK NO-ERROR.
            IF available persons then lc_bank = FirstName + " " +  Father + " " + Family.
            else lc_bank = "".
       
       DISPLAY STREAM R-STREAM 
           lc_pindesc                               at 5 format "x(50)"
           lc_wording1                              at 10 format "x(50)"
           lc_wording2                              at 10 format "x(50)"
           SKIP(1)
           lc_exp1                                  at 5 format "x(80)"
           lc_exp2                                  at 5 format "x(80)"
           skip(4)
           lc_bank                                  at 5 format "x(50)"                          
           skip(9)
        WITH FRAME REP-Subject COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.         

        LI_LINE-COUNTER = 0. 
        LD_TOTAL = 0.
              
       FOR EACH GLDOCDET  WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                             AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                             AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No NO-LOCK,
            EACH CHART    WHERE CHART.GL_NO = GLDOCDET.GL_NO NO-LOCK:
                
            LI_LINE-COUNTER = LI_LINE-COUNTER + 1.
            
            IF LI_LINE-COUNTER < 5 THEN DO :
                    RUN lib\GetCYdes.p (GLDOCDET.Cur_Code, no, OUTPUT LC_FCY).
                    ASSIGN LC_FCY   = ENTRY(2,LC_FCY).
                                        
                    ASSIGN LC_FCAMT = STRING (ABSOLUTE(GLDOCDET.OC_AMOUNT),">>>>>>>>9.99<").
                    IF GLDOCDET.FC_Amount > 0 THEN ASSIGN LC_DEBIT = " "
                                                 LC_CREDIT = STRING (ABSOLUTE(GLDOCDET.LC_AMOUNT),">>>>>>>>9.99<").
                    ELSE ASSIGN LC_CREDIT = " "
                                LC_DEBIT  = STRING (ABSOLUTE(GLDOCDET.LC_AMOUNT),">>>>>>>>9.99<").
                    
                    IF GLDOCDET.Third_Party THEN DO:
                        LC_GLACC = STRING(GLDOCDET.PIN, ">>>>>>>9") + "-" + STRING(GLDOCDET.PIN_Seq,"99").
                        FIND ACCOUNTS WHERE ACCOUNTS.PIN = GLDOCDET.PIN AND ACCOUNTS.PIN_Seq = GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
                        IF AVAILABLE ACCOUNTS THEN LC_GLDESC = Acc_Name.
                        ELSE LC_GLDESC= "".
                    END.

                    ELSE ASSIGN LC_GLDESC = CHART.GL_Desc
                                LC_GLACC = STRING(GLDOCDET.GL_No,"99-999-99.99").                                
                    
                    FIND CUR-BUFFER WHERE CUR-BUFFER.CUR_CODE = GLDOCDET.CUR_CODE NO-LOCK NO-ERROR.
                    IF AVAILABLE CUR-BUFFER THEN LC_FCY = CUR-BUFFER.CUR_SHORT.
                                        
                    DISPLAY STREAM R-STREAM
                            LC_GLACC             FORMAT "X(11)"  
                            LC_GLDesc            FORMAT "X(25)"
                            LC_FCY               FORMAT "X(4)"  at 47
                            LC_FCAMT             FORMAT "X(13)"
                            LC_DEBIT             FORMAT "X(13)" to 82
                            LC_CREDIT            FORMAT "X(13)" to 100
                                                        
                       WITH FRAME REP-Detail-GL DOWN WIDTH {&PAGE_WIDTH}
                              NO-LABELS NO-BOX USE-TEXT STREAM-IO.                
            END. /* IF LI_LINE-COUNTER */
            
            IF LI_LINE-COUNTER = 5 THEN LC_EXP1 = "...".
            ELSE LC_EXP1 = " ".     
            IF GLDOCDET.FC_Amount < 0 THEN
               ASSIGN   LD_TOTAL  = ABSOLUTE(GLDOCDET.LC_AMOUNT) + LD_TOTAL.
         END.  /* FOR EACH GLDOCDET */

         do while li_line-counter < 5 :  
            DISPLAY STREAM R-STREAM 
                    Skip(1)
              WITH FRAME REP-ligne-vide  WIDTH {&PAGE_WIDTH}
                     NO-LABELS NO-BOX USE-TEXT STREAM-IO.
            DOWN STREAM R-STREAM 1 WITH FRAME  REP-ligne-vide. 
            li_line-counter = li_line-counter + 1.
         end.
        
        DISPLAY STREAM R-STREAM 
            lc_exp1                         at 10    FORMAT "X(3)"
            "Total:"                        
            LD_TOTAL                                FORMAT ">>>,>>>,>>>,>>9.99<"
            skip(6)            
            WITH FRAME REP-TOTAL DOWN WIDTH {&PAGE_WIDTH}
                  NO-LABELS NO-BOX USE-TEXT STREAM-IO.  

        assign lc_exp1 = lc_exp
               lc_exp2 = " " 
               lc_exp3 = " " 
               lc_exp4 = " " 
               lc_exp5 = " " 
               lc_exp6 = " " 
               lc_exp7 = " " 
               lc_exp8 = " " 
               lc_exp9 = " " 
               lc_exp10 = " " .

        lc_exp = gldochdr.doc_desc.
        if length(lc_exp) > 80 then do:
         run lib\StringCut.p (input 80,input-output lc_exp).
         if num-entries(lc_exp,"|")>= 2 then  lc_exp2 = entry(2,lc_exp,"|").
         if num-entries(lc_exp,"|")>= 3 then  lc_exp3 = entry(3,lc_exp,"|").
         if num-entries(lc_exp,"|")>= 4 then  lc_exp4 = entry(4,lc_exp,"|").
         if num-entries(lc_exp,"|")>= 5 then  lc_exp5 = entry(5,lc_exp,"|"). 
         if num-entries(lc_exp,"|")>= 6 then  lc_exp6 = entry(6,lc_exp,"|"). 
         if num-entries(lc_exp,"|")>= 7 then  lc_exp7 = entry(7,lc_exp,"|"). 
         if num-entries(lc_exp,"|")>= 8 then  lc_exp8 = entry(8,lc_exp,"|").
         if num-entries(lc_exp,"|")>= 8 then  lc_exp9 = entry(9,lc_exp,"|").
         if num-entries(lc_exp,"|")>= 8 then  lc_exp10 = entry(10,lc_exp,"|"). 
        end.
        DISPLAY STREAM R-STREAM 
                    CURRENCY.Cur_Short  AT 67
                    absolute(CFLOWDET.CheckAmt)   FORMAT "***,***,**9.99" AT 80
                    SKIP(4)
                    lc_pindesc at 20   format "x(50)"
                    skip(2)
                    lc_wording1 at 12  format "x(50)"
                    lc_wording2 at 8   format "x(50)"
                    skip(2)
                    cflowdet.ChkDate            at 55
                    skip(13)
                    "Settlement Description:"   at 5 format "x(25)"
                    lc_exp1                     at 5 format "x(80)"
                    lc_exp2                     at 5 format "x(80)"
                    lc_exp3                     at 5 format "x(80)"
                    lc_exp4                     at 5 format "x(80)"
                    lc_exp5                     at 5 format "x(80)"
                    lc_exp6                     at 5 format "x(80)"
                    lc_exp7                     at 5 format "x(80)"
                    lc_exp8                     at 5 format "x(80)"
                    lc_exp9                     at 5 format "x(80)"
                    lc_exp10                    at 5 format "x(80)"
                                 
                WITH FRAME REP-check DOWN WIDTH {&PAGE_WIDTH}
                    NO-LABELS NO-BOX USE-TEXT STREAM-IO.
            page stream r-stream.
    End. /* cflowdet */

OUTPUT STREAM R-STREAM CLOSE.

ASSIGN  REP-MSG1 = "Total Records Printed: " + TRIM(STRING(LI_Nbr, ">>>,>>9"))
        REP-MSG2 = "Printing Terminated.".

DISPLAY REP-MSG1
        REP-MSG2
   WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

IF {&STOP-AT-END} THEN
   MESSAGE "Report Terminated."
      VIEW-AS ALERT-BOX INFORMATION
       IN WINDOW REPORT-WIN.

 ASSIGN REPORT-WIN:VISIBLE = no.
 RUN util\ViewFile.w (LC_RepName).
 ASSIGN REPORT-WIN:VISIBLE = yes.

DELETE WIDGET REPORT-WIN.
RETURN "".

/* EOF acc\reports\R-Check.p  */
