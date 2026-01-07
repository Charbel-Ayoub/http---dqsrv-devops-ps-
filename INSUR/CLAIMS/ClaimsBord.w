&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
         File: dev\Wassim\NisRen.w
  Description: 
       Author: Wassim EL-DEEK
 

------------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\GetProg.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
&SCOPED-DEFINE REP_NAME     "Claim Bordereaux"
&SCOPED-DEFINE REP_DESC     "Claims Report"
&SCOPED-DEFINE REP_TABLE    CLAIMS
&SCOPED-DEFINE REP_SCOPE    T           /* Table */
&SCOPED-DEFINE REP_TYPE     "1"         /* Always */
&SCOPED-DEFINE PAGE_WIDTH   0
&SCOPED-DEFINE PAGE_LENGTH  0
&SCOPED-DEFINE PATH_NAME    "Dev\Wassim\reports\reportsw.prl" /* "reports\reports.prl" */
&SCOPED-DEFINE PROG_NAME    "ClaimsJour"
&SCOPED-DEFINE REP_TEMP     ""
&SCOPED-DEFINE REP_LIB      "Dev\Wassim\reports\reportsw.prl" /* "reports\reports.prl" */

DEF VAR LC_Work             AS CHAR         NO-UNDO.

{INCL\MAKEREP.I}

/* Local Variable Definitions ---                                       */
DEF VAR LC_FromDate           AS CHAR NO-UNDO.
DEF VAR LC_ToDate             AS CHAR NO-UNDO.
DEF VAR LC_BRANCH             AS CHAR NO-UNDO.
DEF VAR FromMon               AS INT  NO-UNDO.
DEF VAR FromDAY               AS INT  NO-UNDO.
DEF VAR FromYEAR              AS INT  NO-UNDO.

DEF TEMP-TABLE CLAIM-BORD
    FIELD CLAIM-OO     AS  INT  
    FIELD CLAIM-NO     AS  CHAR 
    FIELD CLAIM-YEAR   AS  INT
    FIELD CLAIM-SerNo  AS  INT
    FIELD Policy-No    AS  CHAR
    FIELD POL-Serno    AS  INT           
    FIELD PERS-NAME    AS  CHAR                   
    FIELD INSR-NAME    AS  CHAR                   
    FIELD AGT-NAME     AS  CHAR  
    FIELD CLAIM-BStat  AS  CHAR                
    FIELD Date-Occ     AS  DATE             
    FIELD Date-Dec     AS  DATE       
    FIELD Exp-NAME     AS  CHAR
    FIELD OUTST        AS  DEC            
    FIELD EXP-FEES     AS  DEC            
    FIELD PAID-AMNT    AS  DEC
    FIELD CLM-RECOV    AS  DEC
    FIELD CURR-DESC    AS  CHAR 
    FIELD PAY-DATE     AS  CHAR
    FIELD MdIndex      AS  CHAR
    FIELD Ins-Pin      AS  INT
    INDEX CLAIMNO-Year IS UNIQUE PRIMARY 
          CLAIM-BStat  ASCENDING
          CLAIM-Year   ASCENDING
          CLAIM-OO     ASCENDING
    INDEX CLAIMSERNO   IS UNIQUE
          CLAIM-SERNO  ASCENDING.     
          
DEFINE BUFFER B-PERSONS FOR PERSONS.
DEFINE BUFFER B2-PERSONS FOR PERSONS.
DEFINE BUFFER B-CLAIMS  FOR CLAIMS.
DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES JOURNAL

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW JOURNAL.Sub_Journal JOURNAL.Descr 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH JOURNAL NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH JOURNAL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW JOURNAL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW JOURNAL


/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Dlg ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS MAIN-BRW FL-CLAIMNO beg_Date end_Date Rd_Cur ~
Btn_Cancel Btn_Print RECT-4 
&Scoped-Define DISPLAYED-OBJECTS FL-CLAIMNO beg_Date end_Date Rd_Cur 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print..." 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE beg_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.05 NO-UNDO.

DEFINE VARIABLE end_Date AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1.05 NO-UNDO.

DEFINE VARIABLE FL-CLAIMNO AS INTEGER FORMAT "->,>>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17 BY 1 NO-UNDO.

DEFINE VARIABLE Rd_Cur AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Claims Currency", 1,
"Local Currency", 2,
"Control Currency", 3
     SIZE 19.4 BY 2.33 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.6 BY 3.52.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.6 BY 2.1.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 35.6 BY 3.52.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      JOURNAL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Dlg _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      JOURNAL.Sub_Journal FORMAT "  XX":U
      JOURNAL.Descr COLUMN-LABEL "Claim Journal Description" FORMAT "X(40)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 50.4 BY 10.05
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     MAIN-BRW AT ROW 1.57 COL 1.8
     FL-CLAIMNO AT ROW 2.29 COL 68.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     beg_Date AT ROW 4.76 COL 68.6 COLON-ALIGNED AUTO-RETURN 
     end_Date AT ROW 6.14 COL 68.6 COLON-ALIGNED AUTO-RETURN 
     Rd_Cur AT ROW 9.05 COL 68.2 NO-LABEL
     Btn_Cancel AT ROW 11.95 COL 58.2
     Btn_Print AT ROW 11.95 COL 75 HELP
          "Generate Report"
     RECT-5 AT ROW 8.05 COL 53.4
     RECT-3 AT ROW 4.1 COL 53.2
     RECT-4 AT ROW 1.52 COL 53.2
     "Start printing from Claim No" VIEW-AS TEXT
          SIZE 26.6 BY .62 AT ROW 1.33 COL 54.4
     "Include all claims with transactions" VIEW-AS TEXT
          SIZE 33.6 BY .62 AT ROW 3.81 COL 54.4
     "Print claims amounts in" VIEW-AS TEXT
          SIZE 22.6 BY .62 AT ROW 7.91 COL 54.6
     SPACE(12.39) SKIP(4.79)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Claims Bordereaux"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
/* BROWSE-TAB MAIN-BRW RECT-3 Main-Dlg */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

ASSIGN 
       FL-CLAIMNO:AUTO-RESIZE IN FRAME Main-Dlg      = TRUE.

/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-5 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.JOURNAL"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.JOURNAL.Sub_Journal
"JOURNAL.Sub_Journal" ? "  XX" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.JOURNAL.Descr
"JOURNAL.Descr" "Claim Journal Description" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* Claims Bordereaux */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Claims Bordereaux */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* Claims Bordereaux */
DO:
    RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME beg_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL beg_Date Main-Dlg
ON LEAVE OF beg_Date IN FRAME Main-Dlg /* From */
DO:
 assign {&self-name}.
 if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL beg_Date Main-Dlg
ON RETURN OF beg_Date IN FRAME Main-Dlg /* From */
DO:
 assign {&self-name}.
  if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.
 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print... */
DO:
   RUN ValidateForm.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   RUN Generate.
/*ADD 12/2/2001*/
   FOR EACH CLAIM-BORD.
   DELETE CLAIM-BORD.
   END.
/***************/
   ASSIGN LC_Work = "Generated Report: " + {&REP_DESC}
          Btn_Cancel:LABEL = "Close"
          Btn_Print:LABEL  = "Reprint...".
   APPLY "ENTRY" TO BTN_CANCEL.
   RUN SysLog IN DQ-LIB1 (LC_Work).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME end_Date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL end_Date Main-Dlg
ON LEAVE OF end_Date IN FRAME Main-Dlg /* To */
DO:
  assign {&self-name}.

  if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL end_Date Main-Dlg
ON RETURN OF end_Date IN FRAME Main-Dlg /* To */
DO:
   assign {&self-name}.

  if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     return no-apply.
  end.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Rd_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Rd_Cur Main-Dlg
ON VALUE-CHANGED OF Rd_Cur IN FRAME Main-Dlg
DO:
  assign {&self-name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   
   ASSIGN FromDAY = DAY(TODAY)
          FromMon = MONTH(TODAY)
          FromYEAR = YEAR(TODAY).
   
   IF FromDAY <= 15 THEN
       ASSIGN FromMon = IF FromMon = 1 THEN 12 ELSE FromMon - 1
              FromYEAR = IF FromMon = 1 THEN FromYEAR - 1 ELSE FromYEAR.
  
   ASSIGN Beg_Date = date(FromMon,1,FromYear)
          End_Date = today.   
   
   RUN enable_UI.
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
    IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                                 ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ClaimsBord Main-Dlg 
PROCEDURE ClaimsBord :
/******************************************************************************************

   Program: R-ClaimsBord.p

   Purpose: Printing of Claims Borderaux.
   
   Author : Wassim El-DEEK. 
   
   Comments :
   
 REPORT DEFINITION: ***********************************************************************/

/*{incl\sysvar.i}*/


&SCOPED-DEFINE REP_NAME         "Claims Journal"
&SCOPED-DEFINE REP_DESC         "Claims Journal"
&SCOPED-DEFINE REP_TABLE        CLAIMS
&SCOPED-DEFINE WHERE-CLAUSE     REP_TABLE    
&SCOPED-DEFINE REP_SCOPE        T
&SCOPED-DEFINE PASS_RECID       yes
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       260
&SCOPED-DEFINE PAGE_LENGTH      65 /*100*/
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "insur\reports\"
&SCOPED-DEFINE PROG_NAME        "R-ClaimsBord.p"
&SCOPED-DEFINE REP_TEMP         "ClaimBrd.PRN"
&SCOPED-DEFINE STOP-AT-END      no

&SCOPED-DEFINE TEST-MODE    YES    /* COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/


DEF INPUT  PARAMETER  Beg-Date      AS DATE  NO-UNDO.
DEF INPUT  PARAMETER  End-Date      AS DATE  NO-UNDO.
DEF INPUT  PARAMETER  SUB-JOUR      AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER  Beg-ClaimNo   AS INT   NO-UNDO.
DEF OUTPUT PARAMETER  P_Filename    AS CHAR  NO-UNDO. 


/*----------------- Variable Definitions ---------------------------*/


DEF VAR REP-MSG1        AS CHAR                             NO-UNDO.
DEF VAR REP-MSG2        AS CHAR                             NO-UNDO.
DEF VAR LC_UserDir      AS CHAR                             NO-UNDO.
DEF VAR LC_RepName      AS CHAR                             NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                             NO-UNDO.
DEF VAR LC_Work         AS CHAR                             NO-UNDO.
DEF VAR LI_Nbr          AS INT                              NO-UNDO.
DEF VAR LD_Date         AS DATE FORMAT "99/99/9999"         NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User"    NO-UNDO.
DEF VAR iNbr            AS INT                              NO-UNDO.
DEF VAR vDirect         AS LOG                              NO-UNDO.
DEF VAR vCell           AS CHAR                             NO-UNDO.
DEF var vDesc           AS CHAR                             NO-UNDO.
DEF VAR cCur            AS CHAR                             NO-UNDO.

DEF VAR PERS-NAME       AS CHAR                             NO-UNDO.
DEF VAR AGT-NAME        AS CHAR                             NO-UNDO.
DEF VAR I               AS INT                              NO-UNDO.
DEF VAR MAXI            AS INT                              NO-UNDO.
DEF VAR LC_PIN          AS CHAR                             NO-UNDO.
DEF VAR LI_PIN          AS INT                              NO-UNDO.
DEF VAR LI_INSPIN       AS INT                              NO-UNDO.


ASSIGN LC_UserDir  = SESSION:TEMP-DIRECTORY 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 100)
       MAXI        = 65.
       /*Beg-Date    = 08/20/1999
       End-Date    = 12/21/1999.*/


{incl\Rep-Win.i}

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

/* REPORT LOGIC STARTS HERE *****************************************/

DEF VAR LC_Empty        AS CHAR NO-UNDO.

ASSIGN LI_User    = GI_UserNo
       LD_Date    = TODAY
       LI_Nbr     = 0.
       
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
       PAGED PAGE-SIZE {&PAGE_LENGTH}.

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                 AT  1    FORMAT "X(40)"
          "Date:"                       AT 200
          LC_RepDate                            FORMAT "X(10)"     SKIP(1)
          " C L A I M S     J O U R N A L"            AT 75
          "Page:"                       AT 200
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"  
          "From:"                       AT 75
          STRING(Beg-Date,"99/99/9999") FORMAT "X(10)"   
          "To:" 
          STRING(End-Date,"99/99/9999") FORMAT "X(10)" SKIP(2)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
                    
   FORM 
        SKIP(1)
       "***  N E W   C L A I M S" skip(1)
   WITH FRAME REP-Header3 COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO. 
   
   FORM 
       SKIP(1)
       "***  E N D O R S M E N T S   ON  DECLARED CLAIMS" skip(1)
   WITH FRAME REP-Header2 COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
              
   VIEW STREAM R-STREAM FRAME REP-Header.


   FORM
       Claim-No                       COLUMN-LABEL "Claim-No "     FORMAT "X(16)"           
       CLAIM-BORD.Policy-No           COLUMN-LABEL "Policy-No "    FORMAT "X(12)" SPACE(2)
 /*      CLAIM-BORD.PERS-NAME           COLUMN-LABEL "Pholder "      FORMAT "X(35)" SPACE(2) */
       CLAIM-BORD.INSR-NAME           COLUMN-LABEL "Insured "      FORMAT "X(35)" SPACE(2)
 /*      CLAIM-BORD.AGT-NAME            COLUMN-LABEL "Broker/Hospital "   FORMAT "X(30)" SPACE(2)*/
       CLAIM-BORD.Date-Occ            COLUMN-LABEL "Occ.Date "     FORMAT 99/99/9999
       CLAIM-BORD.Date-Dec            COLUMN-LABEL "Dec.Date "     FORMAT 99/99/9999
       CLAIM-BORD.OUTST               COLUMN-LABEL "Evaluation "   FORMAT ">>>,>>>,>>>,>>9.99<"
       CLAIM-BORD.Exp-NAME            COLUMN-LABEL "Expert "       FORMAT "X(25)"
       CLAIM-BORD.EXP-FEES            COLUMN-LABEL "Expert Fees "  FORMAT ">>,>>>,>>9.99<"
       CLAIM-BORD.PAID-AMNT           COLUMN-LABEL "Paid Amnt. "   FORMAT ">>>,>>>,>>>,>>9.99<"
       CLAIM-BORD.CLM-RECOV           COLUMN-LABEL "Recovery "     FORMAT ">>>,>>>,>>>,>>9.99<" /*SPACE(2)*/
       CLAIM-BORD.CURR-DESC           COLUMN-LABEL "Curr."         FORMAT "X(3)"  
       CLAIM-BORD.PAY-DATE            COLUMN-LABEL "Last Pay "        FORMAT "X(10)" 
       
   WITH FRAME REP-Detail  DOWN WIDTH {&PAGE_WIDTH}
           NO-BOX USE-TEXT STREAM-IO.  
   
/* END OF FORMS DEFINITION:   **************************************/

/* Fill the Temp-Table   ********************************************/

ASSIGN REP-MSG1 = "Searching... Pls. Wait !"
       REP-MSG2 = ">"
       I = 1.

FIND FIRST CLAIMS WHERE CLAIMS.Sub_Journal = SUB-JOUR AND CLAIMS.ClaimYear = YEAR(Beg-Date) 
                    AND CLAIMS.ClaimNo >= Beg-ClaimNo AND CLAIMS.DateDeclared >= Beg-Date NO-LOCK NO-ERROR.

IF AVAILABLE CLAIMS THEN DO:
   ASSIGN Beg-ClaimNo = CLAIMS.ClaimNo. 
END.                    

FIND FIRST SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
CASE RD_Cur:
   WHEN 1 THEN.
   WHEN 2 THEN ASSIGN cCur = SYSENV.Base_Cur.
   WHEN 3 THEN ASSIGN cCur = SYSENV.USD_Cur.
END.

FOR EACH CLAIMS WHERE CLAIMS.Sub_Journal = SUB-JOUR
                      AND CLAIMS.ClaimYear = YEAR(Beg-Date) 
                      AND CLAIMS.ClaimNo >= Beg-ClaimNo  
                      AND CLAIMS.DateDeclared >= Beg-Date
                      AND CLAIMS.DateDeclared <= End-Date  NO-LOCK:
    FIND POLCOM WHERE POLCOM.POL_SERNO = CLAIMS.POL_Serno NO-LOCK NO-ERROR.
    ASSIGN LI_InsPIN = POLCOM.PIN.
    
    IF SUB-JOUR = "11" THEN DO:
             ASSIGN LI_InsPIN = (IF CLAIMS.PIN > 0 THEN CLAIMS.PIN ELSE POLCOM.PIN).
    END.
    FIND FIRST CLAIM-BORD WHERE CLAIM-BORD.CLAIM-SerNo = CLAIMS.CLAIMSerNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CLAIM-BORD THEN
        CREATE CLAIM-BORD.
            ASSIGN CLAIM-OO    = CLAIMS.CLAIMNO
                   CLAIM-YEAR  = CLAIMS.ClaimYear 
                   CLAIM-NO    = CLAIMS.Sub_Journal + "/" + STRING(CLAIMS.ClaimYear) + "/" + STRING(CLAIMS.ClaimNo,"999999")  
                   CLAIM-SerNo = CLAIMS.ClaimSerNo
                   POL-Serno   = CLAIMS.Pol_SerNo 
                   Policy-No   = CLAIMS.Product + "/" + STRING(CLAIMS.Policy_No)           
                   CLAIM-BStat = "NEW"
                   Date-Occ    = CLAIMS.DateOccured           
                   Date-Dec    = CLAIMS.DateDeclared
                   Mdindex     = CLAIMS.MedIndex
                   Ins-Pin     = LI_INSPin
                   OUTST       = CLAIMS.ClaimEval[rd_cur] + CLAIMS.FeesEval[rd_cur]
                   EXP-FEES    = CLAIMS.XFeesPaid[rd_cur]           
                   PAID-AMNT   = CLAIMS.ClaimPaid[rd_cur]
                   CLM-RECOV   = CLAIMS.RecoveryAmt[rd_cur] 
                   Exp-NAME    = TRIM(STRING(CLAIMS.ExpertPin,">>>>>>>>9"))
                   CURR-DESC   = (IF RD_CUR = 1 THEN CLAIMS.Cur_Code ELSE cCur).
/*                   PAY-DATE    = (IF VoidClaim THEN "Void" ELSE "").*/
    
    ASSIGN  REP-MSG2 = IF I = MAXI THEN ">" ELSE REP-MSG2 + ">"
            I = IF I = MAXI THEN 1 ELSE I + 1.
    DISPLAY REP-MSG1 REP-MSG2 
             WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.
END.

FOR EACH CLAIMDET WHERE CLAIMDET.RecDate >= Beg-Date AND CLAIMDET.RecDate <= End-Date NO-LOCK,
    EACH CLAIMS OF CLAIMDET WHERE CLAIMS.Sub_Journal = SUB-JOUR NO-LOCK :
     
    ASSIGN  REP-MSG2 = IF I = MAXI THEN ">" ELSE REP-MSG2 + ">"
            I = IF I = MAXI THEN 1 ELSE I + 1.
    DISPLAY REP-MSG1 REP-MSG2
             WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.
                
    FIND FIRST CLAIM-BORD WHERE CLAIM-BORD.CLAIM-SerNo = CLAIMDET.ClaimSerNo NO-ERROR.
    FIND POLCOM WHERE POLCOM.POL_SERNO = CLAIMS.POL_Serno NO-LOCK NO-ERROR.
    
    IF AVAILABLE CLAIM-BORD THEN DO:
       IF CLAIMDET.RecType <> "1" AND CLAIMDET.RecType <> "5" THEN DO: 
          IF /*NOT VOIDCLAIM AND*/ ((CLAIM-BORD.PAY-DATE <> "" AND
             CLAIMDET.RecDate > DATE(CLAIM-BORD.PAY-DATE)) OR CLAIM-BORD.PAY-DATE = "")  THEN DO:
             ASSIGN CLAIM-BORD.PAY-DATE = STRING(CLAIMDET.RecDate,"99/99/9999").
          END.
       END.   
    END.      
    ELSE DO:
        IF CLAIMDET.RecType = "1" THEN
            FIND FIRST B-CLAIMS WHERE B-CLAIMS.ClaimSerNo = CLAIMDET.ClaimSerNo
                       AND B-CLAIMS.ClaimStatus = "3" AND B-CLAIMS.Sub_Journal = SUB-JOUR 
                       NO-LOCK NO-ERROR.
        ELSE 
            FIND B-CLAIMS OF CLAIMS NO-LOCK NO-ERROR.
            
        IF AVAILABLE B-CLAIMS THEN DO:
            ASSIGN LI_InsPIN = POLCOM.PIN.
 
            IF SUB-JOUR = "11" THEN DO:
               ASSIGN LI_InsPIN = (IF CLAIMS.PIN > 0 THEN CLAIMS.PIN ELSE POLCOM.PIN).
            END.
            CREATE CLAIM-BORD.
            ASSIGN CLAIM-OO    = B-CLAIMS.CLAIMNO
                   CLAIM-YEAR  = B-CLAIMS.ClaimYear 
                   CLAIM-NO    = B-CLAIMS.Sub_Journal + "/" + 
                                 STRING(B-CLAIMS.ClaimYear) + "/" + 
                                 STRING(B-CLAIMS.ClaimNo,"999999")  
                   CLAIM-SerNo = B-CLAIMS.ClaimSerNo
                   POL-Serno   = B-CLAIMS.Pol_SerNo 
                   Policy-No   = B-CLAIMS.Product + "/" + STRING(B-CLAIMS.Policy_No)           
                   Date-Occ    = B-CLAIMS.DateOccured           
                   Date-Dec    = B-CLAIMS.DateDeclared
                   OUTST       = B-CLAIMS.ClaimEval[rd_cur] + CLAIMS.FeesEval[rd_cur]
                   Ins-Pin     = LI_INSPin
                   Mdindex     = B-CLAIMS.MedIndex
                   EXP-FEES    = B-CLAIMS.XFeesPaid[rd_cur]           
                   PAID-AMNT   = B-CLAIMS.ClaimPaid[rd_cur]
                   CLM-RECOV   = B-CLAIMS.RecoveryAmt[rd_cur]                    
                   CURR-DESC   = (IF RD_CUR = 1 THEN B-CLAIMS.Cur_Code ELSE cCur)
                   Exp-NAME    = TRIM(STRING(B-CLAIMS.ExpertPin,">>>>>>>>9"))                   
                   PAY-DATE    = /*(IF VoidClaim THEN "Void" ELSE*/ STRING(CLAIMDET.RecDate,"99/99/9999")/*)*/.
        END.
    END.        
    IF CLAIMDET.RecType = "2" AND CLAIMS.EXPERTPIN = 0 THEN DO: 
       IF CLAIMDET.PIN <> 0 THEN 
          ASSIGN Exp-Name = TRIM(STRING(CLAIMDET.PIN,">>>>>>>>9")).
       ELSE
          ASSIGN Exp-Name = "|" + CLAIMDET.ClaimantName.   
    END.   
END.

FOR EACH CLAIM-BORD NO-LOCK,
    EACH POLCOM     NO-LOCK WHERE POLCOM.Pol_SerNo  = CLAIM-BORD.POL-Serno,
    EACH AGENTS     NO-LOCK WHERE AGENTS.Agt_Code   = POLCOM.Agt_Code,
    EACH PERSONS    NO-LOCK WHERE PERSONS.PIN       = AGENTS.PIN,
    EACH B2-PERSONS NO-LOCK WHERE B2-PERSONS.PIN    = CLAIM-BORD.INS-PIN ,
    EACH CURRENCY   NO-LOCK WHERE CURRENCY.Cur_Code = CLAIM-BORD.CURR-DESC:
    ASSIGN /*CLAIM-BORD.PERS-NAME = POLCOM.POLICYNAME                                  */
           CLAIM-BORD.AGT-NAME  = TRIM(PERSONS.FirstName + " " + PERSONS.Family)
           CLAIM-BORD.INSR-NAME = TRIM(B2-PERSONS.FirstName + " " + B2-PERSONS.Family)
           CLAIM-BORD.CURR-DESC = CURRENCY.Cur_Short.
    IF ENTRY(1,CLAIM-BORD.MDINDEX," ") <> "" THEN DO:
       IF SUB-JOUR = "02" THEN DO:
                      LC_PIN = ENTRY(1,CLAIM-BORD.MDINDEX," ").
                      LI_PIN = INT(ENTRY(2,LC_PIN,"$")).
                      FIND B-PERSONS WHERE B-PERSONS.PIN = LI_PIN NO-LOCK NO-ERROR.
                      IF AVAILABLE B-PERSONS THEN DO:
                         CLAIM-BORD.AGT-NAME = B-PERSONS.FirstName.
                      END.
        END.    
    END.
                   
                 
    IF CLAIM-BORD.Exp-Name BEGINS "|" THEN DO:
       ASSIGN CLAIM-BORD.Exp-NAME  = SUBSTRING(CLAIM-BORD.Exp-NAME,2).
    END.   
    ELSE DO:   
       IF CLAIM-BORD.Exp-Name <> "0" THEN DO:
          FIND B-PERSONS  NO-LOCK WHERE B-PERSONS.PIN = INTEGER(CLAIM-BORD.Exp-Name) NO-ERROR.
          IF AVAILABLE B-PERSONS THEN
             ASSIGN CLAIM-BORD.Exp-NAME  = TRIM(B-PERSONS.FirstName + " " + B-PERSONS.Family).            
       END.
       ELSE DO:
          ASSIGN CLAIM-BORD.Exp-NAME = "---".
       END.      
    END.
END.

/* temp table completed *********************************************/


DISPLAY STREAM R-STREAM WITH FRAME REP-Header2.

FOR EACH CLAIM-BORD BREAK BY CLAIM-BORD.CLAIM-BStat:

    IF FIRST-OF(CLAIM-BORD.CLAIM-BStat) THEN DO:
       IF CLAIM-BORD.CLAIM-BStat = "" THEN 
          DISPLAY STREAM R-STREAM WITH FRAME REP-Header2.
       ELSE
          DISPLAY STREAM R-STREAM WITH FRAME REP-Header3.
    END.
    
    DISPLAY STREAM R-STREAM
            Claim-No                       
            CLAIM-BORD.Policy-No           
           /* CLAIM-BORD.PERS-NAME           */
            CLAIM-BORD.INSR-NAME
           /* CLAIM-BORD.AGT-NAME            */
            CLAIM-BORD.OUTST 
            CLAIM-BORD.Date-Occ            
            CLAIM-BORD.Date-Dec            
            CLAIM-BORD.Exp-NAME            
            CLAIM-BORD.EXP-FEES            
            CLAIM-BORD.PAID-AMNT           
            CLAIM-BORD.CLM-RECOV           
            CLAIM-BORD.CURR-DESC           
            CLAIM-BORD.PAY-DATE            
       WITH FRAME REP-Detail.
       DOWN STREAM R-STREAM  WITH FRAME REP-Detail.

END.

display stream R-STREAM   
    skip(1)
WITH FRAME emp-Detail.
    DOWN STREAM R-STREAM  WITH FRAME emp-Detail.

display stream R-STREAM   
    skip(1)
WITH FRAME emp-Detail.
    DOWN STREAM R-STREAM  WITH FRAME emp-Detail.



OUTPUT STREAM R-STREAM CLOSE.

ASSIGN  REP-MSG1 = "Printing ..." 
        REP-MSG2 = "Printing Terminated.".

DISPLAY REP-MSG1
        REP-MSG2
   WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

IF {&STOP-AT-END} THEN
   MESSAGE "Report Terminated."
      VIEW-AS ALERT-BOX INFORMATION
       IN WINDOW REPORT-WIN.

&IF DEFINED(TEST-MODE) &THEN
    ASSIGN REPORT-WIN:VISIBLE = no.
    RUN util\ViewFile.w (LC_RepName).
    ASSIGN REPORT-WIN:VISIBLE = yes.
&ENDIF
DELETE WIDGET REPORT-WIN.
RETURN "".



/* REPORT LAYOUT DESIGN:    *************************************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   *************************************************************************/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg  _DEFAULT-ENABLE
PROCEDURE enable_UI :
/*------------------------------------------------------------------------------
  Purpose:     ENABLE the User Interface
  Parameters:  <none>
  Notes:       Here we display/view/enable the widgets in the
               user-interface.  In addition, OPEN all queries
               associated with each FRAME and BROWSE.
               These statements here are based on the "Other 
               Settings" section of the widget Property Sheets.
------------------------------------------------------------------------------*/
  DISPLAY FL-CLAIMNO beg_Date end_Date Rd_Cur 
      WITH FRAME Main-Dlg.
  ENABLE MAIN-BRW FL-CLAIMNO beg_Date end_Date Rd_Cur Btn_Cancel Btn_Print 
         RECT-4 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FlipDateForm Main-Dlg 
PROCEDURE FlipDateForm :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER   NormDate    AS DATE NO-UNDO.
DEF OUTPUT PARAMETER  ForeignDate AS CHAR NO-UNDO.

DEF VAR EDAY    AS INT  NO-UNDO.
DEF VAR EMON    AS INT  NO-UNDO.
DEF VAR EYEAR   AS INT  NO-UNDO.

ASSIGN  EDAY = DAY(NormDate)
        EMON = MONTH(NormDate)
        EYEAR = YEAR(NormDate)
        ForeignDate = STRING(EMON,"99") + "/" + STRING(EDAY,"99") + "/" + STRING(EYEAR,"9999").

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_RepLib       AS CHAR NO-UNDO.
DEF VAR LC_RepName      AS CHAR NO-UNDO.
DEF VAR LC_Filter       AS CHAR NO-UNDO FORMAT "X(512)" INIT "".
DEF VAR LC_FilterType   AS CHAR NO-UNDO.
DEF VAR LC_Title        AS CHAR NO-UNDO.
DEF VAR LC_OtherParameters AS CHAR NO-UNDO.
DEF VAR LI_Copies       AS INT  NO-UNDO.
DEF VAR REC_NBR         AS INT  NO-UNDO.
DEF VAR INS_TYPE        AS CHAR NO-UNDO.
DEF VAR NewBegDate      AS CHAR NO-UNDO.
DEF VAR NewEndDate      AS CHAR NO-UNDO.

ASSIGN REC_NBR = 0
       INS_TYPE = "".

DO WITH FRAME MAIN-DLG:
  /* Set the report parameters: */
   ASSIGN
        LC_RepLib = {&REP_LIB}
        LC_RepName = {&REP_NAME}
        LC_Title = {&Rep_Desc}
        LC_RepName = "C:\IMS\ClaimBrd.PRN".
        
   RUN FlipDateForm(beg_Date, OUTPUT NewBegDate).
   RUN FlipDateForm(end_Date, OUTPUT NewEndDate).
 
    ASSIGN FRAME MAIN-DLG:VISIBLE = no.
    RUN ClaimsBord (beg_Date, end_Date, LC_BRANCH, FL-CLAIMNO, OUTPUT LC_RepName).
    ASSIGN FRAME MAIN-DLG:VISIBLE = yes.   
    APPLY "CHOOSE" TO Btn_Cancel.
    
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateForm Main-Dlg 
PROCEDURE ValidateForm :
/*------------------------------------------------------------------------------
  Purpose: 
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
              
     ASSIGN beg_Date
          end_Date
          FL-CLAIMNO
          LC_BRANCH =  JOURNAL.Sub_Journal
          Rd_cur.
     
   if trim(beg_Date:screen-value) = "/  /"  or beg_date > today or beg_date < today - 3600 then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     RETURN "ERROR".
   end.
   
   if trim(end_Date:screen-value) = "/  /" or end_date > today or end_date < beg_date then do:
     message "Pls. Enter a valid Date" view-as alert-box error.
     RETURN "ERROR".
   end.
   
   IF TRIM(JOURNAL.Sub_Journal) = "" THEN DO:
        MESSAGE "Journal Cannot be empty !" VIEW-AS ALERT-BOX ERROR.
        RETURN "ERROR".
   END.
   
   IF FL-CLAIMNO < 0 THEN DO:
      MESSAGE "Claim No. Cannot be negative !" VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   
   ASSIGN beg_Date
          end_Date
          FL-CLAIMNO
          LC_BRANCH =  JOURNAL.Sub_Journal.
            
                      
END.
RETURN "".  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

