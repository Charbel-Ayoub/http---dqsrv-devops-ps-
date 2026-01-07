/* Program: acc\reports\R-Doc.p
   Purpose: Print Credit/Debit note 
                  Payment voucher 
                  Official receipt and the journal voucher 
   Param. : P_YEAR AS STRING
            P_STATION_NO AS INT
            P_DOCNO AS INT 
            P_FLAG AS LOG . /* IF P_FLAG = TRUE THEN PRINT JOURNAL VOUCHER */ 
   Author : B.Kassab        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "GACDOC"
&SCOPED-DEFINE REP_DESC         "DB/CR Note / Payment / Receipt & G/Voucher"
&SCOPED-DEFINE REP_TABLE        GLDOCHDR
&SCOPED-DEFINE WHERE-CLAUSE     REP_TABLE
&SCOPED-DEFINE REP_SCOPE        R
&SCOPED-DEFINE PASS_RECID       yes
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       120
&SCOPED-DEFINE PAGE_LENGTH      80
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "acc\reports\"
&SCOPED-DEFINE PROG_NAME        "R-DOC.P"
&SCOPED-DEFINE REP_TEMP         "DOC.PRN"
&SCOPED-DEFINE STOP-AT-END      no

/* &SCOPED-DEFINE TEST-MODE    yes   COMMENT THIS LINE TO IMPLEMENT */ 

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(TEST-MODE) &THEN
    &IF "{&REP_SCOPE}" = "R" &THEN 
     DEF VAR P_YEAR             AS CHAR   NO-UNDO.
     DEF VAR P_STATION_NO       AS INT    NO-UNDO.
     DEF VAR P_DOC_NO           AS INT    NO-UNDO.
     ASSIGN P_YEAR       = "1999"
            P_STATION_NO = 16
            P_DOC_NO     = 4981.
    &ENDIF
&ELSE
    &IF "{&REP_SCOPE}" = "R" &THEN
     DEF INPUT PARAMETER P_RECID            AS RECID  NO-UNDO.
    &ENDIF
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR REP-MSG1        AS CHAR                     NO-UNDO.
DEF VAR REP-MSG2        AS CHAR                     NO-UNDO.
DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR P_Filename      AS CHAR   NO-UNDO.
DEF VAR P_FLAG          AS LOG    NO-UNDO.
DEF VAR LC_DocSource    AS CHAR   NO-UNDO.

ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       P_Flag      = yes.

DEF STREAM R-STREAM.

{incl\Rep-Win.i}

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

DEF VAR LI_Nbr          AS INT                      NO-UNDO.
DEF VAR LD_Date         AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_NewCntr      AS CHAR                     NO-UNDO.

DEF VAR LC_NAME         AS CHAR                     NO-UNDO.
DEF VAR LC_FILL         AS CHAR                     NO-UNDO.
DEF VAR LD_AMNT         AS DEC                      NO-UNDO.
DEF VAR LC_CUR          AS CHAR                     NO-UNDO.
DEF VAR LC_STRING       AS CHAR                     NO-UNDO.
DEF VAR LC_TEMP         AS CHAR                     NO-UNDO.
DEF VAR LC_STRING1      AS CHAR                     NO-UNDO.
DEF VAR LC_PINDESC      AS CHAR                     NO-UNDO.
DEF VAR LI_FLAG         AS INT                      NO-UNDO.
DEF VAR LC_WORDING      AS CHAR                     NO-UNDO.
DEF VAR LL_FLAG         AS LOG                      NO-UNDO.
DEF VAR LC_OLDREFCODE   AS CHAR                     NO-UNDO.
DEF VAR SOURCE          AS CHAR                     NO-UNDO.
DEF VAR POSITION        AS INT                      NO-UNDO.
DEF VAR C               AS CHAR                     NO-UNDO.
DEF VAR LINE1           AS CHAR                     NO-UNDO.
DEF VAR LINE2           AS CHAR                     NO-UNDO.
DEF VAR LINE3           AS CHAR                     NO-UNDO.
DEF VAR LINE4           AS CHAR                     NO-UNDO.
DEF VAR LINE5           AS CHAR                     NO-UNDO.
DEF VAR LINE6           AS CHAR                     NO-UNDO.
DEF VAR LINE7           AS CHAR                     NO-UNDO.
DEF VAR LINE8           AS CHAR                     NO-UNDO.
DEF VAR I               AS INT                      NO-UNDO.
DEF VAR LC_STRING2      AS CHAR                     NO-UNDO.
DEF VAR LC_STRING3      AS CHAR                     NO-UNDO.
DEF VAR LC_STRING4      AS CHAR                     NO-UNDO.
DEF VAR LC_STRING44     AS CHAR                     NO-UNDO.
DEF VAR LC_STRING5      AS CHAR                     NO-UNDO.
DEF VAR LC_STRING6      AS CHAR                     NO-UNDO.
DEF VAR LC_STRING7      AS CHAR                     NO-UNDO.
DEF VAR LD_DTE          AS DATE                     NO-UNDO.
DEF VAR LC_LC           AS CHAR                     NO-UNDO.

DEF VAR LC_DESC         AS CHAR                     NO-UNDO.
DEF VAR LC_PINAcc       AS CHAR                     NO-UNDO.
DEF VAR LC_FullName     AS CHAR                     NO-UNDO.
DEF VAR LC_LocalCY      AS CHAR                     NO-UNDO.
DEF VAR LC_LocalCYDB    AS CHAR                     NO-UNDO.
DEF VAR LC_LocalCYCR    AS CHAR                     NO-UNDO.
DEF VAR LC_OCY          AS CHAR                     NO-UNDO.
DEF VAR LC_FCY          AS CHAR                     NO-UNDO.
DEF VAR FC_AMOUNT       AS CHAR                     NO-UNDO.
DEF VAR LC_AMOUNT       AS CHAR                     NO-UNDO.
DEF VAR LC_CurCValues   AS CHAR                     NO-UNDO.
DEF VAR LC_OCurValue    AS CHAR                     NO-UNDO.
DEF VAR LC_FCurValue    AS CHAR                     NO-UNDO.
DEF VAR LC_DocDesc1     AS CHAR                     NO-UNDO.
DEF VAR LC_DocDesc2     AS CHAR                     NO-UNDO.
DEF VAR LC_DocDesc3     AS CHAR                     NO-UNDO.
DEF VAR LC_Work         AS CHAR                     NO-UNDO.
DEF VAR LC_STATUS       AS CHAR                     NO-UNDO.
DEF VAR LD_TOTAL        AS DEC                      NO-UNDO.
DEF VAR LL_FIRSTTIME    AS LOG                      NO-UNDO.
DEF VAR LI_LASTPOLICY   AS INT                      NO-UNDO.
DEF VAR LC_ST           AS CHAR                     NO-UNDO.
DEF VAR LC_BILLS        AS CHAR                     NO-UNDO.

/* END VARIABLES.           *****************************************/

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

/* REPORT LOGIC STARTS HERE *****************************************/

DEF VAR LC_Empty        AS CHAR NO-UNDO.

ASSIGN LI_User    = GI_UserNo
       LD_Date    = TODAY.
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE {&PAGE_LENGTH}.

/*******   LOOP   ********/

LI_FLAG = -1.

&IF DEFINED(TEST-MODE) &THEN
FIND GLDOCHDR WHERE gldochdr.fiscal_year = P_YEAR 
                AND gldochdr.station_no = P_STATION_NO 
                AND gldochdr.doc_no = P_DOC_NO NO-LOCK NO-ERROR.
&ELSE
FIND GLDOCHDR WHERE RECID(GLDOCHDR) = P_RECID NO-LOCK NO-ERROR.
&ENDIF
  IF NOT AVAILABLE GLDOCHDR THEN RETURN "ERROR".
FIND GLDOCSRC OF GLDOCHDR NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GLDOCSRC THEN RETURN "ERROR".
LC_DocSource = CAPS(GLDOCSRC.Eng_Name).
DO:
    FIND CFLOWTRN WHERE  CFLOWTRN.CFYEAR = INT(GLDOCHDR.FISCAL_YEAR) AND CFLOWTRN.CFDOCNO = (GLDOCHDR.STATION_NO * 10000000) + GLDOCHDR.DOC_NO 
                     NO-LOCK  NO-ERROR.
    IF AVAILABLE CFLOWTRN THEN DO:
        IF CFLOWTRN.CFMODE = "A" THEN DO :
           LC_STRING = "To".
           IF CFLOWTRN.CFTYPE <> "I" THEN ASSIGN LC_NAME = "CREDIT NOTE" LI_FLAG = 0.
           ELSE ASSIGN LC_NAME = "DEBIT NOTE" LI_FLAG = 1.
        END.
        ELSE DO :
            IF CFLOWTRN.CFTYPE = "O" THEN ASSIGN LC_NAME = "PAYMENT VOUCHER" LC_STRING = "Pay To".
            ELSE ASSIGN LC_NAME = "OFFICIAL RECEIPT" LC_STRING = "Received from".
        END.
        ASSIGN LC_Fill = FILL("-",LENGTH(LC_NAME))
               LC_Name = (IF GLDOCHDR.Reversed THEN "REVERSED " ELSE "") + LC_Name.
                        
        DISPLAY STREAM R-STREAM 
            skip (7)
            "Date:"             AT 100
            LC_RepDate                          FORMAT "X(10)"
            LC_NAME             AT 50           FORMAT "X(25)"
            "Page:"             AT 100
            TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9"))             FORMAT "X(3)"
            skip(2)

        WITH FRAME REP-Header /* PAGE-TOP */ COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
        
        FIND CURRENCY WHERE CURRENCY.CUR_CODE = CFLOWTRN.CUR_CODE NO-LOCK NO-ERROR.
        IF AVAILABLE CURRENCY THEN LC_CUR = CURRENCY.CUR_SHORT + " **".
        ELSE LC_CUR = " ".
        FIND FIRST CFLOWDET WHERE CFLOWDET.CFDOCNO = CFLOWTRN.CFDOCNO AND CFLOWDET.CFYEAR = CFLOWTRN.CFYEAR 
            NO-LOCK NO-ERROR.

        IF CFLOWTRN.PIN > 0 THEN     
           RUN LIB\GETPNAME.P ( CFLOWTRN.PIN, NO, OUTPUT LC_PINDESC).
        ELSE IF AVAILABLE CFLOWDET THEN LC_PINDESC = CFLOWDET.DRAWER.

        LD_AMNT = ABSOLUTE(CFLOWTRN.OCAMOUNT).
        
        IF LENGTH(LC_STRING) < 15 THEN DO :
            LC_ST  = FILL(".",14 - LENGTH(LC_STRING)).
            LC_STRING = LC_STRING + LC_ST + ":".
        END. 
        
        DISPLAY STREAM R-STREAM
                GLDOCHDR.Fiscal_Year + "/" +
                STRING(GLDOCHDR.Station_No,"9999") + "-" +
                STRING(GLDOCHDR.Doc_No,"9999999")       AT 25  FORMAT "X(17)"
                "Amount : "                             AT 73
                LD_AMNT                                 TO 95  FORMAT "***,***,**9.99"
                LC_CUR                                /*At 97  FORMAT "X(4)"  */
                SKIP(5)
                                       
         WITH FRAME REP-HEADER2  DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

        DISPLAY STREAM R-STREAM
            LC_STRING           AT 10       FORMAT "X(15)"
            LC_PINDESC                      FORMAT "X(60)"
                                                               
         WITH FRAME REP-Detail  DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

        LC_STRING = "We have to advise a " +
                    (IF LI_Flag = 0 THEN "CREDIT" ELSE "DEBIT") +
                    " to your account as hereunder".

        IF LI_FLAG >= 0 THEN
            DISPLAY STREAM R-STREAM
              LC_STRING AT 26 FORMAT "X(60)"
             WITH FRAME REP-Detail0  DOWN WIDTH {&PAGE_WIDTH}
                  NO-LABELS NO-BOX USE-TEXT STREAM-IO.

        IF LI_FLAG = 0 OR LI_FLAG = 1 THEN LC_STRING = "Amount".
        ELSE LC_STRING = "The sum of".

        RUN LIB\dectoWRD.P(absolute(CFLOWTRN.OCAMOUNT),output LC_WORDING).
        ASSIGN lc_wording = CAPS(lc_wording) + " " + LC_CUR
               i = 1 
               LC_STRING6 = LC_WORDING 
               LC_STRING7 = "".

        run lib\stringcut.p (input 80 , input-output lc_wording).
        if num-entries(lc_wording , "|") > 1 then do :
           ASSIGN lc_string6 = entry(1,lc_wording,"|")
                  lc_string7 = entry(2,lc_wording,"|").
        end.
        if num-entries(lc_wording , "|") =  1 then do :
                lc_string6= entry(1,lc_wording,"|").        
        end.

    
    IF LENGTH(LC_STRING) < 15 THEN DO :
       ASSIGN LC_ST  = FILL(".",14 - LENGTH(LC_STRING))
              LC_STRING = LC_STRING + LC_ST + ":".        
    END.

    DISPLAY STREAM R-STREAM
            LC_STRING       AT 10   FORMAT "X(15)"
            LC_STRING6              FORMAT "X(90)"
            LC_STRING7      AT 26   FORMAT "X(90)"
       WITH FRAME REP-Detail3  DOWN WIDTH {&PAGE_WIDTH}
               NO-LABELS NO-BOX USE-TEXT STREAM-IO.

    ASSIGN LC_OLDREFCODE = ""
           LC_STRING = GLDOCHDR.Doc_Desc
           I = 1 . 

    run lib\stringcut.p (input 80 , input-output lc_string).
        if num-entries(lc_string,"|") >= 1 then lc_string1 = entry(1,lc_string,"|").
        if num-entries(lc_string,"|") >= 2 then line1 = entry(2,lc_string,"|").
        if num-entries(lc_string,"|") >= 3 then line2 = entry(3,lc_string,"|").
        if num-entries(lc_string,"|") >= 4 then line3 = entry(4,lc_string,"|").
        if num-entries(lc_string,"|") >= 5 then line4 = entry(5,lc_string,"|").
        if num-entries(lc_string,"|") >= 6 then line5 = entry(6,lc_string,"|").
        if num-entries(lc_string,"|") >= 7 then line6 = entry(7,lc_string,"|").
        if num-entries(lc_string,"|") >= 8 then line7 = entry(8,lc_string,"|").


        DISPLAY STREAM R-STREAM

            "In respect of.:"       AT 10 FORMAT "X(15)"
            LC_STRING1              AT 26 FORMAT "X(80)"
            LINE1                   AT 26 FORMAT "X(80)"
            LINE2                   AT 26 FORMAT "X(80)"
            LINE3                   AT 26 FORMAT "X(80)"
            LINE4                   AT 26 FORMAT "X(80)"
            LINE5                   AT 26 FORMAT "X(80)"
            LINE6                   AT 26 FORMAT "X(80)"
            LINE7                   AT 26 FORMAT "X(80)"

         WITH FRAME REP-Detail4  DOWN WIDTH {&PAGE_WIDTH}
         NO-LABELS NO-BOX USE-TEXT STREAM-IO. 
         
         
        IF CFLOWTRN.CFmode = "A" THEN ASSIGN LC_STRING2 = "Your A/c no is: " 
                                             lc_string3 = string(cflowtrn.pin) + "-" + string (cflowtrn.pin_seq,"99")
                                             LC_STRING4 = " ".
        ELSE DO : 
                 ASSIGN LC_STRING2 = "Payment Mode..:"
                        LC_STRING4 = "Receiver" + FILL(" " ,30) +  "Cashier" + FILL(" " ,30) + "Approval" .
                 CASE CFLOWTRN.CFMODE : 
                    WHEN "C" THEN LC_STRING3 = "Cash".
                    WHEN "K" THEN LC_STRING3 = "Check".
                    WHEN "T" THEN LC_STRING3 = "Transfer".
                    WHEN "A" THEN LC_STRING3 = "In Account".
                    WHEN "L" THEN LC_STRING3 = "Clearing".                
                 END CASE.             
        END.

        LC_STRING5 = " " .
        IF CFLOWTRN.CFmode = "K" THEN DO:
           LC_STRING44 = " ".
           FIND PERSONS WHERE PERSONS.PIN = cflowdet.Drawee NO-LOCK NO-ERROR.
             IF AVAILABLE PERSONS THEN LC_STRING5 = "Bank: " + PERSONS.FIRSTNAME.
           IF Cflowdet.chkno <> "" THEN 
              LC_STRING44 = "Check no: " + cflowdet.chkno + " " .
           IF INT(DAY(cflowdet.valuedate)) > 0  THEN 
              LC_STRING44 = LC_STRING44 + "date: " + string(cflowdet.valuedate, "99/99/9999").
        END.
        lc_bills = " " .
        if cflowdet.cfmode = "C" then do :
            if length(cflowdet.signedby) > 0 then lc_bills = "Bills.........:" + " " + Cflowdet.signedby.
        end.
        DISPLAY STREAM R-STREAM    
            LC_STRING2      AT 10 FORMAT "X(16)"
            LC_STRING3      AT 26 FORMAT "X(20)"
            lc_bills        at 10 format "x(60)"
            SKIP (1)
            LC_STRING44     AT 10 FORMAT "X(100)"
            LC_STRING5      AT 10 FORMAT "X(100)"
            LC_STRING4      AT 10 FORMAT "X(100)"
         WITH FRAME REP-Detail5  DOWN WIDTH {&PAGE_WIDTH}
         NO-LABELS NO-BOX USE-TEXT STREAM-IO.
    END.

END.

ASSIGN LL_FIRSTTIME = yes 
       LC_FILL = FILL("-",110).


IF P_FLAG THEN DO:
    RUN LIB\GETCYDES.P("01",no,OUTPUT LC_LC).
    lc_lc = entry(2,lc_lc).
        
    FOR EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                        AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                        AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No NO-LOCK,
        EACH CHART    WHERE CHART.GL_NO = GLDOCDET.GL_NO NO-LOCK:
    
        RUN lib\GetCYdes.p (GLDOCDET.Cur_Code, no, OUTPUT LC_FCY).
        ASSIGN LC_FCY   = ENTRY(2,LC_FCY)
               FC_AMOUNT = STRING (ABSOLUTE(GLDOCDET.FC_AMOUNT),">>,>>>,>>>,>>9.99<")
               LC_AMOUNT = STRING (ABSOLUTE(GLDOCDET.LC_AMOUNT),">>,>>>,>>>,>>9.99<")
               LC_DESC   = GLDOCDET.DOC_LIBELLE.
        
        IF GLDOCDET.LC_Amount < 0 THEN
           ASSIGN   LC_STATUS ="DB"
                    LD_TOTAL  = ABSOLUTE(GLDOCDET.LC_AMOUNT) + LD_TOTAL.                
    
        ELSE LC_STATUS = "CR".
    
        IF ((LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - 4) or (LL_firsttime = TRUE)) THEN DO:
           if not ll_firsttime then do:
               DISPLAY STREAM R-STREAM
                       LC_FILL                  AT  5  FORMAT "X(110)"
                       "Total Voucher:"         AT  25 
                       LD_TOTAL                        FORMAT ">>>,>>>,>>>,>>9.99<" TO 83
                WITH FRAME REP-Footer0 DOWN WIDTH {&PAGE_WIDTH}
                      NO-LABELS NO-BOX USE-TEXT STREAM-IO.  
                DOWN STREAM R-STREAM 1 WITH FRAME REP-FOOTER0.
                page stream r-stream.
           end.
           if ll_firsttime and AVAILABLE CFLOWTRN then DO:
              DISPLAY STREAM R-STREAM
                      SKIP (11)
                 WITH FRAME REP-HD001  DOWN WIDTH {&PAGE_WIDTH}
                      NO-LABELS NO-BOX USE-TEXT STREAM-IO.
           END.
    
           DISPLAY STREAM R-STREAM

                SKIP (8)
                "JOURNAL VOUCHER"                       AT 50     
                "ACCOUNTING DOCUMENT NO:"               AT 40
                GLDOCHDR.Fiscal_Year + "/" +
                STRING(GLDOCHDR.Station_No,"9999") + "-" +
                STRING(GLDOCHDR.Doc_No,"9999999")                     FORMAT "X(17)"
                "Date:"                                 AT 100
                LC_RepDate                                            FORMAT "X(10)"     
                "DOCUMENT:"               AT 40
                   GLDOCHDR.Doc_Source FORMAT "99" "-"
                   LC_DocSource FORMAT "X(30)"
                "Page:"                                 AT 100
                TRIM(STRING(PAGE-NUMBER(R-STREAM)  , ">>9"))          FORMAT "X(3)"
                SKIP(6)
                "Account no. Account Description       C/Y       FC AMOUNT          AMOUNT/" + lC_LC +  "          DESCRIPTION "       
                     AT 5  format "x(100)"
                "----------- ------------------------- ---- ------------------- -------------------- --------------------------"                                                    AT 5
                SKIP
                
             WITH FRAME REP-HD0  DOWN WIDTH {&PAGE_WIDTH}
                  NO-LABELS NO-BOX USE-TEXT STREAM-IO.
           
           IF LL_FIRSTTIME THEN LL_FIRSTTIME = FALSE.              
        END.
    
        DISPLAY STREAM R-STREAM
                GLDOCDET.GL_No       FORMAT "99-999-99.9"  AT  5
                CHART.GL_Desc        FORMAT "X(25)"        
                LC_FCY               FORMAT "X(4)"      
                FC_AMOUNT            FORMAT "X(18)"
                LC_AMOUNT            FORMAT "X(18)"
                LC_STATUS    AT 86   FORMAT "XX"
                LC_DESC              FORMAT "X(27)"    
           WITH FRAME REP-Detail-GL DOWN WIDTH {&PAGE_WIDTH}
                  NO-LABELS NO-BOX USE-TEXT STREAM-IO.
                  
   
        IF GLDOCDET.PIN > 0 THEN DO:
           ASSIGN LC_PINAcc = STRING(GLDOCDET.PIN, ">>>>>>>9") + "-" + STRING(GLDOCDET.PIN_Seq,"99").
           /* RUN lib\GetPName.p (GLDOCDET.PIN, no, OUTPUT LC_FullName). */
           FIND ACCOUNTS WHERE ACCOUNTS.PIN = GLDOCDET.PIN
                           AND ACCOUNTS.PIN_Seq = GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
           IF AVAILABLE ACCOUNTS THEN LC_FullName = ACCOUNTS.Acc_Name.
              ELSE LC_FullName = "** A/c Not Found **".
           
           DISPLAY STREAM R-STREAM
                   LC_PINAcc            FORMAT "X(11)"        AT  8
                   LC_FullName          FORMAT "X(45)"
              WITH FRAME REP-Detail-PIN DOWN WIDTH {&PAGE_WIDTH}
                   NO-LABELS NO-BOX USE-TEXT STREAM-IO.
        END.    
            IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - 3  THEN DO:
                DISPLAY STREAM R-STREAM 
                    LC_FILL                  AT  5  FORMAT "X(110)"
                    "Total Voucher:"         AT  25 
                    LD_TOTAL                        FORMAT ">>>,>>>,>>>,>>9.99<" TO 83
                    "Prepared By"            AT  5
                    "Approved By"            AT  89    
                WITH FRAME REP-Footer DOWN WIDTH {&PAGE_WIDTH}
                      NO-LABELS NO-BOX USE-TEXT STREAM-IO.  
                page stream r-stream.
                
                DISPLAY STREAM R-STREAM
                     skip(8)
                     "JOURNAL VOUCHER"                       AT 50
                     "ACCOUNTING DOCUMENT NO:"               AT 40
                     GLDOCHDR.Fiscal_Year + "/" +
                     STRING(GLDOCHDR.Station_No,"9999") + "-" +
                     STRING(GLDOCHDR.Doc_No,"9999999")                     FORMAT "X(17)"
                     "Date:"                                 AT 100
                     LC_RepDate                                            FORMAT "X(10)"     
                     "Page:"                                 AT 100
                     TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9"))             FORMAT "X(3)"
                     SKIP(6)
                     "Account no. Account Description       C/Y       FC AMOUNT         AMOUNT/" + lc_lc + "            DESCRIPTION "  
                                                             AT 5  format "x(100)"
                     "----------- ------------------------- ---- ------------------- -------------------- --------------------------"                                                    AT 5
                     SKIP
                  WITH FRAME REP-HD2 DOWN WIDTH {&PAGE_WIDTH}
                       NO-LABELS NO-BOX USE-TEXT STREAM-IO.       
             
            END.        
    END.

END.  /* IF FLAG */

IF NOT LL_FIRSTTIME THEN DO:
    DISPLAY STREAM R-STREAM 
        LC_FILL                  AT  5  FORMAT "X(110)"
        "Total Voucher:"         AT  25 
        LD_TOTAL                        FORMAT ">>>,>>>,>>>,>>9.99<" TO 83
        "Prepared by"            AT  5
        "Approved by"           AT  89    
    
    WITH FRAME REP-Footer1 DOWN WIDTH {&PAGE_WIDTH}
          NO-LABELS NO-BOX USE-TEXT STREAM-IO.  
    page stream r-stream.
END.    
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
 RUN util\ViewFilD.w (LC_RepName).
 ASSIGN REPORT-WIN:VISIBLE = yes.

DELETE WIDGET REPORT-WIN.
RETURN "".

PROCEDURE CUT:
    DEF INPUT-OUTPUT PARAMETER CHAINE   AS CHAR NO-UNDO.
    DEF OUTPUT PARAMETER COPIE    AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER POS      AS INT NO-UNDO.
    DEF VAR                    TEMP     AS CHAR NO-UNDO.
    DEF VAR                    TEMP2    AS CHAR NO-UNDO.
    COPIE = CHAINE. TEMP2 = CHAINE.
        IF LENGTH(CHAINE) > POS THEN DO :
            C = SUBSTRING(CHAINE,POS,1).
            IF  C <> " " THEN DO :
                TEMP = SUBSTR(CHAINE,1,POS).
                POSITION = POS.
                DO WHILE (C <> " ") :
                    C = SUBSTR(TEMP,POSITION,1).
                    IF C = " " THEN DO : ASSIGN  COPIE =  SUBSTR(CHAINE , 1 , POSITION)
                                                 CHAINE = SUBSTR(TEMP2,POSITION + 1).
                                    END.
                    POSITION = POSITION - 1.
                END.
            END.
        END.
END PROCEDURE.

/* EOF insur\tech\R-PRDSTR.p  */


/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0....+....2
                                                                                         Date: dd/mm/yyyy
                                                                                         Page: >>>9



                                   XXXXXXXXXXXXXXXXXXXXXXXXXXXX00
                                   
                                   -----------------------------                                  
      (docno) xxxxxxxxxxxxxx                                            Amount : >>>,>>>,>>9.99 XXXX
                
                XXXXXXXXXXXXX  XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX (PIN DESC)
                XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX (OPTIONNAL)
                XXXXXXXXXX     XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX  (AMOUNT)
                               XXXXXXXXXXXXXXXXXXXX (CURRENCY)
                XXXXXXXXXXXX   XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
                               XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
                               XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX               
                XXXXXXXXXXXXXXXX XXXXXXXXXXXXXXXXXXX  ( ACCOUNT DESC IF A/C) OR (MODE OF PAYEMENT)
                RECEIVER                            CASHIER                            APPROVAL (if cash)
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   ***************************************************/
