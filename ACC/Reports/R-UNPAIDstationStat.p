/* Program: insur\reports\R-Arrhes.p
   Purpose: Insurance Products
        
 REPORT DEFINITION: *************************************************/
/****************************************************************/
/*Created by Mirna 12/05/2006 for D-Arrhes.W I'm sending 2 param 
1- Station Number
2- Logical if with O/S Prem or not
*/
{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "ARRHE-UNPAID"
&SCOPED-DEFINE REP_DESC         "Unpaid Down Payments List"
&SCOPED-DEFINE REP_TABLE        ARRHES
&SCOPED-DEFINE WHERE-CLAUSE     REP_TABLE    
&SCOPED-DEFINE REP_SCOPE        T
&SCOPED-DEFINE PASS_RECID       NO
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       115
&SCOPED-DEFINE PAGE_LENGTH      105
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "ACC\reports\"
&SCOPED-DEFINE PROG_NAME        "R-UNPAID.p"
&SCOPED-DEFINE REP_TEMP         "ARRHES.PRN"
&SCOPED-DEFINE STOP-AT-END      no

/* &SCOPED-DEFINE TEST-MODE    yes    COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(TEST-MODE) &THEN
 &IF "{&REP_SCOPE}" = "R" &THEN 
  DEF VAR P_RECID        AS RECID NO-UNDO.
  DEF VAR P_Filename     AS CHAR  NO-UNDO.
  FIND LAST {&REP_TABLE} NO-LOCK NO-ERROR.
  IF AVAILABLE {&REP_TABLE} 
     THEN P_RECID = RECID({&REP_TABLE}).
  ELSE DO: MESSAGE "NO RECORD". RETURN. END.
 &ELSE
  DEF VAR P_RECID    AS RECID NO-UNDO.
  DEF VAR P_Filename AS CHAR  NO-UNDO.
 &ENDIF
&ELSE
 &IF "{&REP_SCOPE}" = "R" &THEN
  DEF INPUT  PARAMETER P_RECID    AS RECID NO-UNDO.
  DEF OUTPUT PARAMETER P_Filename AS CHAR  NO-UNDO.
 &ELSE
  DEF VAR P_RECID    AS RECID NO-UNDO.
  DEF VAR P_Filename AS CHAR  NO-UNDO.
 &ENDIF
&ENDIF

/* DEFINITIONS: *****************************************************/
DEF INPUT  PARAMETER P_Station    like STATIONS.Stno.
DEF INPUT  PARAMETER LL_WithOSSPrm  AS LOGICAL NO-UNDO.
DEF VAR REP-MSG1        AS CHAR                     NO-UNDO.
DEF VAR REP-MSG2        AS CHAR                     NO-UNDO.
DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.


ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 100).

DEF STREAM R-STREAM.

{incl\Rep-Win.i}

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

DEF VAR LI_Nbr          AS INT                      NO-UNDO.
DEF VAR LD_Date         AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR i               AS INT                      NO-UNDO.
DEF VAR LC_Work         AS CHAR                     NO-UNDO.
DEF VAR LC_Contd        AS CHAR                     NO-UNDO.

DEF VAR LC_PremType     AS CHAR                     NO-UNDO.
DEF VAR LL_AddSAR       AS LOG                      NO-UNDO.

/* END VARIABLES.           *****************************************/

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

/* REPORT LOGIC STARTS HERE *****************************************/

DEF VAR LC_Empty        AS CHAR    NO-UNDO.
DEF VAR LC_STATUS       AS CHAR    NO-UNDO.
DEF VAR LC_PRODUCT      AS CHAR    NO-UNDO.
DEF VAR LC_DOC          AS CHAR    NO-UNDO.
DEF VAR LC_PINNAME      AS CHAR    NO-UNDO.
DEF VAR LC_AGTNAME      AS CHAR    NO-UNDO.
DEF VAR LC_PAID         AS CHAR    NO-UNDO.
DEF VAR LC_DOCNO        AS CHAR    NO-UNDO.
DEF VAR LC_TOTAMT       AS DECIMAL NO-UNDO.

DEF BUFFER B-UN FOR UNPAID.
DEF BUFFER B-UNPol FOR UNPAID.

ASSIGN LI_User    = GI_UserNo
       LD_Date    = TODAY
       LI_Nbr     = 0.
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE {&PAGE_LENGTH}.

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        GC_CoName                      AT  1    FORMAT "X(40)"
          "Date:"                      AT 95
          LC_RepDate                            FORMAT "X(10)"     SKIP(1)
         "Unpaid Down Payments List By Station No"   AT 40
          p_station                    AT 80         
          "Page:"                      AT 95
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"  SKIP(2)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.

   FORM
        LC_PRODUCT     AT 2     FORMAT "X(15)" COLUMN-LABEL "Prop/Policy No" 
        LC_DOCNO                FORMAT "X(17)" COLUMN-LABEL "Year Acc. Doc#" 
        LC_PinName              FORMAT "X(38)" COLUMN-LABEL "Paid By"        
        LC_PAID                 FORMAT "X(20)" COLUMN-LABEL "Down Payment"   
        LC_DOC                  FORMAT "X(15)" COLUMN-LABEL "Used Amount"   
    /*  LC_AGTNAME              FORMAT "X(4)"  COLUMN-LABEL "Agent"     */
    WITH FRAME REP-Detail  DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX USE-TEXT STREAM-IO.

   FORM
        " " SKIP(1)
        "---------------------------------------------------------------" SKIP
        "Total Amount in Local Curr. :"  AT 2
        LC_TOTAMT               FORMAT ">>>>,>>>,>>9.99<" 
        "  Count:"                         
        LI_NBR                  FORMAT ">>,>>9"  
    WITH FRAME REP-SUMMARY  DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
    
   FORM
        LC_Empty            FORMAT "X(1)"       AT  1
   WITH FRAME REP-Detail-E DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* END OF FORMS DEFINITION:   **************************************/
ASSIGN LC_Status = "U".

FOR EACH UNPAID
    WHERE UNPAID.ReferCode = "PAR#" AND UNPAID.Prm_Status = LC_STATUS NO-LOCK,
    EACH CURRENCY OF UNPAID NO-LOCK,
    FIRST CFLOWSTL WHERE CFLOWSTL.REFERCODE = "PAR#" AND 
                         CFLOWSTL.SERIALNO  = UNPAID.REFERNO 
            AND (p_station = "*" OR SUBSTRING(TRIM(string(CFLOWSTL.CFDocNo,"99999999999")),1,4) = p_station) NO-LOCK:
    /**/
    IF LL_WithOSSPrm = YES THEN DO:
        FIND FIRST B-UNPol WHERE B-UNPol.PIN = UNPAID.PIN 
                        AND B-UNPol.Prm_Status = "U"
                        AND (B-UNPol.ReferCode = "POL#" OR  B-UNPol.ReferCode = "RSP#")  NO-LOCK NO-ERROR.

       
        IF  NOT AVAIL B-UNPol THEN NEXT.
  
    END.
  /**/
    ASSIGN    
           LC_Product = UNPAID.Product +  "/"  +  (IF UNPAID.POLICY_NO <> 0 THEN "Pol:"+
                                  Trim(String(UNPAID.Policy_NO,">>>>>>>9") ) ELSE
                                  "Prp:" + Trim(String(UNPAID.REFERNO,">>>>>>>>9") ) )
     
           LC_PAID    = trim(CURRENCY.Cur_Short) +  " "  +  Trim(String(UNPAID.TOTALFC * -1, "->>>,>>>,>>9.99<"))
           LC_TOTAMT  = LC_TOTAMT + (UNPAID.TOTALLC * -1).
    IF UNPAID.POLICY_NO <> 0  AND can-find( first B-un where B-UN.Prm_Status = "U" and B-UN.Policy_No =  UNPAID.POLICY_NO 
                              AND UNPAID.Product = B-UN.PRODUCT AND B-UN.ReferCode <> "PAR#") THEN
       ASSIGN LC_Product = LC_Product + "*".                           
    IF UNPAID.PAIDFC <> 0 THEN
       ASSIGN LC_DOC     = Trim(String(UNPAID.PAIDFC * -1, "->>>,>>>,>>9.99<"))
              LC_TOTAMT  = LC_TOTAMT - (UNPAID.PAIDLC * -1).
    ELSE
       ASSIGN LC_DOC     = "".   
       
    ASSIGN LC_DOCNO = STRING(CFLOWSTL.CFYear,"9999") + " " + SUBSTRING(TRIM(string(CFLOWSTL.CFDocNo,"99999999999")),1,4) + "-" + 
                      SUBSTRING(TRIM(string(CFLOWSTL.CFDocNo,"99999999999")),5).
                      
    IF UNPAID.PIN > 0 THEN
       RUN lib\GetPName.p (UNPAID.PIN, no, OUTPUT LC_PINName).
    ELSE
       LC_PINName = "Not Found".
    LC_PINName = STRING(UNPAID.PIN,">>>>>>>9") + "-" + LC_PINName.
    ASSIGN LC_AgtName = UNPAID.Agt_Code. 
    ASSIGN REP-MSG1 = ""
           LI_Nbr   = LI_Nbr + 1
           REP-MSG2 = "Printing Record No: "+ TRIM(STRING(LI_Nbr, ">>>,>>9")).
    DISPLAY REP-MSG1
            REP-MSG2
       WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

    IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
       PAGE STREAM R-STREAM.
       VIEW STREAM R-STREAM FRAME REP-Header.       
    END.

    DISPLAY STREAM R-STREAM
        LC_PRODUCT 
        LC_DOCNO
        LC_PinName   
        LC_PAID      
        LC_DOC    
       WITH FRAME REP-Detail.
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
    
END.

DISPLAY STREAM R-STREAM
    LC_TOTAMT
    LI_NBR
    WITH FRAME REP-SUMMARY.
DOWN STREAM R-STREAM  WITH FRAME REP-SUMMARY.    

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

/* &IF DEFINED(TEST-MODE) &THEN */
 ASSIGN REPORT-WIN:VISIBLE = no.
 RUN util\ViewFilD.w (LC_RepName).
 ASSIGN REPORT-WIN:VISIBLE = yes.
/* &ENDIF */
DELETE WIDGET REPORT-WIN.
RETURN "".

/* EOF insur\tech\R-PRDSTR.p  */


/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   ***************************************************/

