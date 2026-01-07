&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-SUBFYL FOR SUBFYL.
DEFINE TEMP-TABLE T_SUBMLL NO-UNDO LIKE SUBMLL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: acc\gl\D-SubJrn.w
 Description: Print Subscription Journals
      Author: N. Salloum
     Created: 17/06/98 -  8:23 am
------------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}

&SCOPED-DEFINE DOCUMENTS-DIR        "_DOCUMENTS-DIR"

&SCOPED-DEFINE REP_NAME     "SUBJRNL"
&SCOPED-DEFINE REP_DESC     "Printing Subscription Journals"
&SCOPED-DEFINE REP_TABLE    SUBMLL
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   250
&SCOPED-DEFINE PAGE_LENGTH  55
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "acc\reports\"
&SCOPED-DEFINE PROG_NAME    "D-SUBJRN.W"
&SCOPED-DEFINE REP_TEMP     "SUBJRN.PRN"

/* &SCOPED-DEFINE TEST-MODE    yes   COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(UIB_is_Running) NE 0 &THEN
  DEF VAR PI_Month       AS INT   NO-UNDO.
  DEF VAR PI_Year        AS INT   NO-UNDO.
  ASSIGN PI_Month = 9
         PI_Year  = 1999.
  {incl\UIBisRun.i}
&ELSE
  DEF INPUT  PARAMETER PI_Month  AS INT  NO-UNDO.
  DEF INPUT  PARAMETER PI_Year   AS INT  NO-UNDO.
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_Empty        AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LL_Started      AS LOG  NO-UNDO.
DEF VAR LL_Stopped      AS LOG  NO-UNDO.
DEF VAR LI_Printed      AS INT  NO-UNDO.
DEF VAR LC_FilesLoc     AS CHAR NO-UNDO.
DEF VAR LD_Date         AS DATE NO-UNDO.
DEF VAR LD_StartedOn    AS DATE NO-UNDO.

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

DEF STREAM R-STREAM.

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

                                       
/* Local Variable Definitions ---                                       */

DEF VAR LC_Filename AS CHAR NO-UNDO.
DEF VAR LC_HdrDate  AS CHAR NO-UNDO.

DEFINE TEMP-TABLE TEMP-SUBMLL LIKE SUBMLL.

DEF VAR LC_NEW          AS      CHAR    NO-UNDO init "59".
DEF VAR LC_NOTASIS      AS      CHAR    NO-UNDO init "78".
DEF VAR LC_ASIS         AS      CHAR    NO-UNDO init "0136".
DEF VAR LC_POS          AS      CHAR    NO-UNDO init "0138".
DEF VAR LC_NEG          AS      CHAR    NO-UNDO init "67".
DEF VAR LC_JOURNALDESC  AS      CHAR    NO-UNDO.
DEF VAR LI_DAY          AS      INT     NO-UNDO.
DEF VAR LC_PRODUCT      AS      CHAR    NO-UNDO.
DEF VAR LI_POLICY       AS      INT     NO-UNDO.
DEF VAR LI_ENDORS       AS      INT     NO-UNDO.
DEF VAR LI_DUREE        AS      INT     NO-UNDO.
DEF VAR LC_POLICYHOLDER AS      CHAR    NO-UNDO.
DEF VAR LD_NET          AS      DEC     NO-UNDO.
DEF VAR LD_PRMTXB       AS      DEC     NO-UNDO.
DEF VAR LD_TIMBREFIXE   AS      DEC     NO-UNDO.
DEF VAR LD_TXEMUNICIPALE AS      DEC     NO-UNDO.
DEF VAR LC_STRING       AS      CHAR    NO-UNDO.
DEF VAR LC_STRING2      AS      CHAR    NO-UNDO.
DEF VAR LD_TIMBREPROP   AS      DEC     NO-UNDO.
DEF VAR LD_TIMBRETOTAL  AS      DEC     NO-UNDO.
DEF VAR LD_PRIMETOTALE  AS      DEC     NO-UNDO.
DEF VAR LD_TNET         AS      DEC     NO-UNDO.
DEF VAR LD_TPRMTXB      AS      DEC     NO-UNDO.
DEF VAR LD_TTIMBREFIXE  AS      DEC     NO-UNDO.
DEF VAR LD_TTXEMUNICIPALE   AS  DEC     NO-UNDO.
DEF VAR LD_TTIMBREPROP      AS      DEC     NO-UNDO.
DEF VAR LD_TTIMBRETOTAL     AS      DEC     NO-UNDO.
DEF VAR LD_TPRIMETOTALE     AS      DEC     NO-UNDO.
DEF VAR LC_STRING3      AS      CHAR    NO-UNDO.
DEF VAR LC_STRING4      AS      CHAR    NO-UNDO.
DEF VAR LD_NEXT         AS      DEC     NO-UNDO.
DEF VAR LC_STY          AS      CHAR    NO-UNDO.
DEF VAR LL_FLAG         AS      LOG     NO-UNDO.
DEF VAR LC_ST           AS      CHAR    NO-UNDO.
DEF VAR LC_DT           AS      CHAR    NO-UNDO.
DEF VAR REPORT-NAME     AS      CHAR    NO-UNDO.
DEF VAR LC_ISSUED       AS      CHAR    NO-UNDO.
DEF VAR LL_OK           AS      LOG     NO-UNDO.
DEF VAR LD_COST         AS      DEC     NO-UNDO.
DEF VAR LD_CHARGES      AS      DEC     NO-UNDO.
DEF VAR LD_TCHARGES     AS      DEC     NO-UNDO.
DEF VAR LD_TCOST        AS      DEC     NO-UNDO.
DEF VAR LD_BegMonth     AS      DATE    NO-UNDO.
DEF VAR LD_EndMonth     AS      DATE    NO-UNDO.
DEF VAR LI_LastDay      AS      INT     NO-UNDO.
DEF VAR LD_FIX          AS      DEC     NO-UNDO.
DEF VAR LL_Errors       AS      LOG     NO-UNDO.
DEF VAR LL_Missing      AS      LOG     NO-UNDO.
DEF VAR LL_PrintIt      AS      LOG     NO-UNDO.
DEF VAR LL_CheckJrn     AS      LOG     NO-UNDO.
DEF VAR LL_CheckPrv     AS      LOG     NO-UNDO.
DEF VAR LC_Journals     AS      CHAR    NO-UNDO.
DEF VAR LI_VoidPIN      AS      INT     NO-UNDO.
DEF VAR LL_Created      AS      LOG     NO-UNDO.
DEF VAR LL_Printed      AS      LOG     NO-UNDO.
DEF VAR LC_LogMsg       AS      CHAR    NO-UNDO.
DEF VAR LC_JrnlDate     AS      CHAR    NO-UNDO.

DEF VAR LC_GenCodes     AS      CHAR    NO-UNDO.
DEF VAR LC_GenPolNo     AS      CHAR    NO-UNDO.
DEF VAR LC_GenEndNo     AS      CHAR    NO-UNDO.
DEF VAR LC_GenRenNo     AS      CHAR    NO-UNDO.

DEF VAR LC_NGenCodes    AS      CHAR    NO-UNDO.

DEF VAR LC_NGenPolNo    AS      CHAR    NO-UNDO.
DEF VAR LC_NGenEndNo    AS      CHAR    NO-UNDO.
DEF VAR LC_NGenRenNo    AS      CHAR    NO-UNDO.

DEF VAR LC_FGenPolNo    AS      CHAR    NO-UNDO.
DEF VAR LC_FGenEndNo    AS      CHAR    NO-UNDO.
DEF VAR LC_FGenRenNo    AS      CHAR    NO-UNDO.

DEF VAR i                AS      INT     NO-UNDO.
DEF VAR LD_PrvMonth      AS      DATE    NO-UNDO.
DEF VAR LC_PrvMonth      AS      CHAR    NO-UNDO.
DEF VAR LL_UseRenewalNos AS      LOG     NO-UNDO.

/* END VARIABLES.           *****************************************/

/*----------------- FORMS DEFINITION -----------------------------*/

FORM HEADER
       LC_ST                         AT 100  FORMAT "X(15)"
       CAPS(ENTRY(PI_MONTH , {incl\Months.i})) + " " + STRING(PI_YEAR) AT 170   FORMAT "X(25)"       
       LC_JOURNALDESC                AT 170 FORMAT "X(40)"
       SKIP(5)
       WITH FRAME REP-HEADER PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO .

/* WITH 2 Decimals */
FORM
       LC_PRODUCT       AT 1   FORMAT "X(3)"
       LI_POLICY        AT 5   FORMAT ">>>>>>>>"
       LI_ENDORS        AT 25  FORMAT ">>>>>>>>"
       LI_DAY           AT 37  FORMAT "99"
       LC_POLICYHOLDER  AT 40  FORMAT "X(24)"
       LD_NET           TO 80  FORMAT ">>>>>>>>>>>9.99"
       LD_CHARGES       TO 99  FORMAT ">>>>>>>>>>>9.99"
       LD_COST          TO 116 FORMAT ">>>>>>>>9.99"
       LD_PRMTXB        TO 134 FORMAT ">>>>>>>>>>>9.99"
       LD_TIMBREPROP    TO 158 FORMAT ">>>>>>>>>>9.99"
       LD_TIMBREFIXE    TO 168 FORMAT ">>>>>9.99"
       LD_TIMBRETOTAL   TO 183 FORMAT ">>>>>>>>>>9.99"
       LD_TXEMUNICIPALE TO 205 FORMAT ">>>>>>>>>>>9.99"  
       LD_PRIMETOTALE   TO 222 FORMAT ">>>>>>>>>>>9.99" 
   WITH FRAME REP-DETAIL DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO. 


FORM 
       LC_STRING3        AT 30  FORMAT "X(10)"
       LD_TNET           TO 80  FORMAT ">>>>>>>>>>>9.99"       
       LD_TCHARGES       TO 99  FORMAT ">>>>>>>>>>>9.99"
       LD_TCOST          TO 116 FORMAT ">>>>>>>>>>>9.99" 
       LD_TPRMTXB        TO 134 FORMAT ">>>>>>>>>>>9.99"
       LD_TTIMBREPROP    TO 158 FORMAT ">>>>>>>>>>>9.99"
       LD_TTIMBREFIXE    TO 168 FORMAT ">>>>>>>>>>>9.99"
       LD_TTIMBRETOTAL   TO 183 FORMAT ">>>>>>>>>>>9.99"
       LD_TTXEMUNICIPALE TO 205 FORMAT ">>>>>>>>>>>9.99"
       LD_TPRIMETOTALE   TO 222 FORMAT ">>>>>>>>>>>9.99"
   WITH FRAME  REP-REPORTER WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.  

/* WITHOUT DECIMALS 
FORM
       LC_PRODUCT       AT 1   FORMAT "X(3)"
       LI_POLICY        AT 5   FORMAT ">>>>>>>>"
       LI_ENDORS        AT 25  FORMAT ">>>>>>>>"
       LI_DAY           AT 37  FORMAT "99"
       LC_POLICYHOLDER  AT 40  FORMAT "X(24)"
       LD_NET           TO 80  FORMAT ">>>>>>>>>>>>>>>"
       LD_CHARGES       TO 99  FORMAT ">>>>>>>>>>>>>>>"
       LD_COST          TO 116 FORMAT ">>>>>>>>>>>>"
       LD_PRMTXB        TO 134 FORMAT ">>>>>>>>>>>>>>>"
       LD_TIMBREPROP    TO 158 FORMAT ">>>>>>>>>>>>>>"
       LD_TIMBREFIXE    TO 168 FORMAT ">>>>>>>>>"
       LD_TIMBRETOTAL   TO 183 FORMAT ">>>>>>>>>>>>>>"
       LD_TXEMUNICIPALE TO 205 FORMAT ">>>>>>>>>>>>>>>"  
       LD_PRIMETOTALE   TO 222 FORMAT ">>>>>>>>>>>>>>>" 
   WITH FRAME REP-DETAIL DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO. 


FORM 
       LC_STRING3        AT 30  FORMAT "X(10)"
       LD_TNET           TO 80  FORMAT ">>>>>>>>>>>>>>>"       
       LD_TCHARGES       TO 99  FORMAT ">>>>>>>>>>>>>>>"
       LD_TCOST          TO 116 FORMAT ">>>>>>>>>>>>>>>" 
       LD_TPRMTXB        TO 134 FORMAT ">>>>>>>>>>>>>>>"
       LD_TTIMBREPROP    TO 158 FORMAT ">>>>>>>>>>>>>>>"
       LD_TTIMBREFIXE    TO 168 FORMAT ">>>>>>>>>>>>>>>"
       LD_TTIMBRETOTAL   TO 183 FORMAT ">>>>>>>>>>>>>>>"
       LD_TTXEMUNICIPALE TO 205 FORMAT ">>>>>>>>>>>>>>>"
       LD_TPRIMETOTALE   TO 222 FORMAT ">>>>>>>>>>>>>>>"
   WITH FRAME  REP-REPORTER WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.  
*/

FORM             
    LC_DT               AT 1 FORMAT "X(10)"
   WITH FRAME REP-DATE DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.  
   
   
/*-------------   END FORMS DEFINITION     -------------------------*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES JOURNAL T_SUBMLL

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW JOURNAL.Sub_Journal JOURNAL.Descr 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH JOURNAL NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH JOURNAL NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW JOURNAL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW JOURNAL


/* Definitions for BROWSE MISSING-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-MISSING-BRW T_SUBMLL.Policy_No ~
IF (T_SUBMLL.Sub_Type = "0") THEN ("New")  ELSE (IF (T_SUBMLL.Sub_Type = "1") THEN ("End") ELSE ("Rec")) ~
T_SUBMLL.Endors_No 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MISSING-BRW 
&Scoped-define QUERY-STRING-MISSING-BRW FOR EACH T_SUBMLL ~
      WHERE T_SUBMLL.Sub_Journal = JOURNAL.Sub_Journal NO-LOCK
&Scoped-define OPEN-QUERY-MISSING-BRW OPEN QUERY MISSING-BRW FOR EACH T_SUBMLL ~
      WHERE T_SUBMLL.Sub_Journal = JOURNAL.Sub_Journal NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MISSING-BRW T_SUBMLL
&Scoped-define FIRST-TABLE-IN-QUERY-MISSING-BRW T_SUBMLL


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Cancel MAIN-BRW MISSING-BRW ~
Bn_CreateSubmll Bn_PrintJournals 
&Scoped-Define DISPLAYED-OBJECTS LC_UserID LC_Station LD_Today LC_Month ~
LI_Year LC_Status 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_CreateSubmll 
     LABEL "Create Journals" 
     SIZE 19 BY 1.14 TOOLTIP "Create Journals"
     FONT 4.

DEFINE BUTTON Bn_FlagVoid 
     LABEL "Void No" 
     SIZE 19 BY 1.14 TOOLTIP "Flag as  Void No"
     FONT 4.

DEFINE BUTTON Bn_Print 
     LABEL "&View Journal":L 
     SIZE 19 BY 1.1
     FONT 4.

DEFINE BUTTON Bn_PrintJournals 
     LABEL "Print Journals" 
     SIZE 19 BY 1.14 TOOLTIP "Create Journal Reports"
     FONT 4.

DEFINE BUTTON Btn_Cancel DEFAULT 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Month AS CHARACTER FORMAT "X(14)":U 
     LABEL "Month" 
     VIEW-AS FILL-IN 
     SIZE 19.2 BY 1.05
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Station AS CHARACTER FORMAT "X(256)":U 
     LABEL "Station" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1.05
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status" 
     VIEW-AS FILL-IN 
     SIZE 57 BY 1.05
     BGCOLOR 15 FGCOLOR 12 FONT 23 NO-UNDO.

DEFINE VARIABLE LC_UserID AS CHARACTER FORMAT "X(256)":U 
     LABEL "User" 
     VIEW-AS FILL-IN 
     SIZE 26.6 BY 1.05
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Today AS DATE FORMAT "99/99/9999":U 
     LABEL "Today" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05
     BGCOLOR 3 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT "9999":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1.05
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Processing" 
     VIEW-AS FILL-IN 
     SIZE 70.2 BY 1.05
     BGCOLOR 1 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Progress" 
     VIEW-AS FILL-IN 
     SIZE 70.2 BY 1.05
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 107 BY 1.67
     FGCOLOR 9 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 86.8 BY 3.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      JOURNAL SCROLLING.

DEFINE QUERY MISSING-BRW FOR 
      T_SUBMLL SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      JOURNAL.Sub_Journal COLUMN-LABEL "No." FORMAT "XX":U
      JOURNAL.Descr COLUMN-LABEL "Subscription Journal" FORMAT "X(40)":U
            COLUMN-FONT 4
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 48.8 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8.

DEFINE BROWSE MISSING-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MISSING-BRW MAIN-FRAME _STRUCTURED
  QUERY MISSING-BRW DISPLAY
      T_SUBMLL.Policy_No COLUMN-LABEL "Policy Nos" FORMAT ">>>>>>>>":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15
      IF (T_SUBMLL.Sub_Type = "0") THEN ("New") 
ELSE (IF (T_SUBMLL.Sub_Type = "1") THEN ("End") ELSE ("Rec")) COLUMN-LABEL "Type" FORMAT "X(3)":U
            COLUMN-FGCOLOR 12 COLUMN-FONT 4
      T_SUBMLL.Endors_No COLUMN-LABEL "End/Receipt#" FORMAT ">>>>>>>>":U
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 37.2 BY 11.29
         BGCOLOR 15 FGCOLOR 1 FONT 8 TOOLTIP "Journal Missing Nos".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Btn_Cancel AT ROW 1.29 COL 102.2
     LC_UserID AT ROW 1.43 COL 8 COLON-ALIGNED
     LC_Station AT ROW 1.43 COL 49.4 COLON-ALIGNED
     LD_Today AT ROW 1.43 COL 72.6 COLON-ALIGNED
     LC_Month AT ROW 2.95 COL 8 COLON-ALIGNED
     LI_Year AT ROW 2.95 COL 27.6 COLON-ALIGNED NO-LABEL
     LC_Status AT ROW 2.95 COL 49.4 COLON-ALIGNED
     MAIN-BRW AT ROW 4.1 COL 1.8
     MISSING-BRW AT ROW 4.1 COL 51.4
     Bn_FlagVoid AT ROW 4.1 COL 89.4
     Bn_CreateSubmll AT ROW 14.81 COL 89.4
     REP-MSG1 AT ROW 15.71 COL 15.6 COLON-ALIGNED
     Bn_PrintJournals AT ROW 16.1 COL 89.4
     REP-MSG2 AT ROW 17.24 COL 15.6 COLON-ALIGNED
     Bn_Print AT ROW 17.43 COL 89.4 HELP
          "Print Report"
     RECT-2 AT ROW 15.52 COL 2
     RECT-1 AT ROW 1.14 COL 1.6
     SPACE(0.79) SKIP(15.80)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Printing Subscription Journals":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: B-SUBFYL B "?" ? ims SUBFYL
      TABLE: T_SUBMLL T "?" NO-UNDO ims SUBMLL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LC_Status MAIN-FRAME */
/* BROWSE-TAB MISSING-BRW MAIN-BRW MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_FlagVoid IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Print IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Month IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Station IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserID IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LD_Today IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LI_Year IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.JOURNAL"
     _FldNameList[1]   > ims.JOURNAL.Sub_Journal
"JOURNAL.Sub_Journal" "No." ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.JOURNAL.Descr
"JOURNAL.Descr" "Subscription Journal" ? "character" ? ? 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MISSING-BRW
/* Query rebuild information for BROWSE MISSING-BRW
     _TblList          = "Temp-Tables.T_SUBMLL"
     _Where[1]         = "Temp-Tables.T_SUBMLL.Sub_Journal = JOURNAL.Sub_Journal"
     _FldNameList[1]   > Temp-Tables.T_SUBMLL.Policy_No
"T_SUBMLL.Policy_No" "Policy Nos" ">>>>>>>>" "integer" 15 12 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"IF (T_SUBMLL.Sub_Type = ""0"") THEN (""New"") 
ELSE (IF (T_SUBMLL.Sub_Type = ""1"") THEN (""End"") ELSE (""Rec""))" "Type" "X(3)" ? ? 12 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > Temp-Tables.T_SUBMLL.Endors_No
"T_SUBMLL.Endors_No" "End/Receipt#" ">>>>>>>>" "integer" 15 12 ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MISSING-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Printing Subscription Journals */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_CreateSubmll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_CreateSubmll MAIN-FRAME
ON CHOOSE OF Bn_CreateSubmll IN FRAME MAIN-FRAME /* Create Journals */
DO:
   IF LC_Journals <> "" THEN DO:
      LL_Work = no.
      MESSAGE "Journals Already Created!" SKIP(1)
              "Would you like to Recreate them?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   RUN DeleteJournals.
   
   FOR EACH TEMP-SUBMLL:
       DELETE TEMP-SUBMLL.
   END.
   ASSIGN LC_Status = "Printing Journals..."
          LC_Status:FGCOLOR = 15
          LC_Status:BGCOLOR = 3.
   DISPLAY LC_Status WITH FRAME MAIN-FRAME.
   DISABLE Bn_FlagVoid Bn_PrintJournals Bn_PrintJournals WITH FRAME MAIN-FRAME.

   RUN GenerateSUBMLL.
   
   ASSIGN Bn_PrintJournals:SENSITIVE = yes
          Bn_Print:SENSITIVE = no
          REP-MSG1 = "Done"
          REP-MSG2 = "".
   DISPLAY REP-MSG1
           REP-MSG2
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FlagVoid
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FlagVoid MAIN-FRAME
ON CHOOSE OF Bn_FlagVoid IN FRAME MAIN-FRAME /* Void No */
DO:
   ASSIGN LL_Work = no.
   IF T_SUBMLL.Policy_No = 0 THEN 
      LC_LogMsg = "Endorsement No: " + TRIM(STRING(T_SUBMLL.Endors_No)). 
   ELSE 
      LC_LogMsg = "Policy No: " + TRIM(STRING(T_SUBMLL.Policy_No)).
   MESSAGE "Sure you want to Create" LC_LogMsg " As VOID?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN FlagAsVoidNo.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Print MAIN-FRAME
ON CHOOSE OF Bn_Print IN FRAME MAIN-FRAME /* View Journal */
DO:
   ASSIGN FRAME MAIN-FRAME:VISIBLE = no.
   RUN util\ViewFilD.w (LC_FileName).
   ASSIGN FRAME MAIN-FRAME:VISIBLE = yes.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PrintJournals
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PrintJournals MAIN-FRAME
ON CHOOSE OF Bn_PrintJournals IN FRAME MAIN-FRAME /* Print Journals */
DO:
   RUN CreateJournals.
   RUN JrnExist.
   ASSIGN REP-MSG1 = "Done"
          REP-MSG2 = ""
          Bn_PrintJournals:SENSITIVE = no.
   DISPLAY REP-MSG1
           REP-MSG2
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Close */
DO:
   IF NOT LL_Started THEN RETURN.
   ASSIGN LL_Work = no.
   MESSAGE "Report is being Generated" SKIP(1)
           "You wish to Stop Printing?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     UPDATE LL_Work.
   IF NOT LL_WORK THEN RETURN NO-APPLY.
   ASSIGN LL_Stopped = yes.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   ASSIGN Bn_FlagVoid:SENSITIVE = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF LL_CheckJrn THEN DO:
      OPEN QUERY MISSING-BRW
             FOR EACH T_SUBMLL 
                 WHERE T_SUBMLL.Sub_Journal = JOURNAL.Sub_Journal NO-LOCK.
      DISPLAY MISSING-BRW
         WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      MISSING-BRW:VISIBLE = no.
   END.
   ASSIGN LL_Missing = CAN-FIND (FIRST T_SUBMLL WHERE T_SUBMLL.Sub_Journal = JOURNAL.Sub_Journal NO-LOCK)
          LL_PrintIt = CAN-FIND (FIRST TEMP-SUBMLL WHERE TEMP-SUBMLL.Sub_Journal = JOURNAL.Sub_Journal NO-LOCK) OR
                       (LOOKUP(JOURNAL.Sub_Journal,LC_Journals) > 0).
   IF LL_Missing THEN
      ASSIGN MISSING-BRW:TOOLTIP = JOURNAL.Descr + " Journal has No Missing Nos."
             Bn_Print:SENSITIVE = LL_PrintIt AND LL_Created.
   ELSE
      ASSIGN Bn_Print:SENSITIVE = LL_PrintIt AND LL_Created.
   ASSIGN LC_FileName = LC_FilesLoc + "SJ" + 
                        STRING(PI_YEAR,"9999") + STRING(PI_MONTH,"99") + 
                        ".J" + JOURNAL.SUB_JOURNAL.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MISSING-BRW
&Scoped-define SELF-NAME MISSING-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MISSING-BRW MAIN-FRAME
ON VALUE-CHANGED OF MISSING-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T_SUBMLL THEN DO:
      ASSIGN Bn_FlagVoid:SENSITIVE = yes.
   END.
   ELSE DO:
      ASSIGN Bn_FlagVoid:SENSITIVE = no.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
/* DO NOT CHANGE THIS CODE ************************/
ASSIGN LI_User     = GI_UserNo
       LC_UserID   = GC_UserID
       LD_Today    = TODAY
       LC_Station  = GC_Station
       LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 130)
       LI_Printed  = 0.
RUN lib\SysParam.p ("_SYSTEM.INI", "_RECEIPTS-USE-RNWNO", OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN LC_Work = "no".
LL_UseRenewalNos = (LC_Work = "yes").

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN lib\GetParam.p ("_SYSTEM.INI", {&DOCUMENTS-DIR}, OUTPUT LC_FilesLoc).
   ASSIGN LC_FilesLoc = LC_FilesLoc + "\acc\eom\"
          LL_Errors   = no.
   RUN lib\GetParam.p ("_SYSTEM.INI", "_UNUSED-NO-PIN", OUTPUT LC_Work).
   ASSIGN LI_VoidPIN = INTEGER(LC_Work).
   RUN lib\GetStart.p (GC_CoDir, OUTPUT LD_StartedOn).

   /* Report Code ***********************************************/
   ASSIGN LC_Month     = ENTRY(PI_Month,{incl\Months.i})
          LI_Year      = PI_Year
          LD_Date      = DATE(PI_Month,1,PI_Year)
          LD_PrvMonth  = LD_Date - 1
          LC_PrvMonth  = STRING(YEAR(LD_PrvMonth),"9999") + "/" + STRING(MONTH(LD_PrvMonth),"99")
          LL_CheckJrn  = (LD_Date >= LD_StartedOn)
          LL_CheckPrv  = (LD_Date >  LD_StartedOn)
          LC_JrnlDate  = STRING(PI_Year,"9999") + "/" + STRING(PI_Month,"99")
          LL_Started   = no
          LC_GenCodes  = ""
          LC_GenPolNo  = ""
          LC_GenEndNo  = ""
          LC_NGenCodes = ""
          LC_NGenPolNo = ""
          LC_NGenEndNo = ""
          LL_Printed   = no.
   RUN GetPrvNos.       /* Get Previous Month Last Generated Nos */
   RUN enable_UI.
   RUN JrnExist.
   RUN SetStatus.

   ASSIGN REP-MSG1 = "Done"
          REP-MSG2 = ""
          Bn_PrintJournals:SENSITIVE = no.
   DISPLAY REP-MSG1
           REP-MSG2
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF Btn_Cancel.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckJournal MAIN-FRAME 
PROCEDURE CheckJournal :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Journal AS CHAR NO-UNDO.

DEF VAR LI_PolicyNo  AS INT  NO-UNDO.
DEF VAR LI_PolCK     AS INT  NO-UNDO.
DEF VAR LI_Prev      AS INT  NO-UNDO.
DEF VAR LI_PEnd      AS INT  NO-UNDO.
DEF VAR LI_PRen      AS INT  NO-UNDO.
DEF VAR LI_FPolicy   AS INT  NO-UNDO.
DEF VAR LI_FEndNo    AS INT  NO-UNDO.   
DEF VAR LI_FRenNo    AS INT  NO-UNDO.   
DEF VAR LI_From      AS INT  NO-UNDO.   
DEF VAR i            AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Errors  = no
          REP-MSG2   = ""
          LI_FPolicy = -1
          LI_FEndNo  = -1
          LI_FRenNo  = -1.
   FOR EACH TEMP-SUBMLL WHERE TEMP-SUBMLL.SUB_JOURNAL = PC_Journal  
                          AND TEMP-SUBMLL.SUB_TYPE < "04" 
                          AND TEMP-SUBMLL.Sub_oType <> "8" NO-LOCK
       BREAK BY TEMP-SUBMLL.Product      /* Contains POLGEN.PolGenerator */
             BY TEMP-SUBMLL.SUB_TYPE
             BY TEMP-SUBMLL.Endors_No
             BY TEMP-SUBMLL.Policy_No:
             
       ASSIGN REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.

       IF FIRST-OF (TEMP-SUBMLL.Product) THEN DO:   /* Get Generator PREVIOUS Month Nos */
          IF LL_CheckPrv THEN DO:
             ASSIGN i = LOOKUP(TEMP-SUBMLL.Product, LC_GenCodes).
             IF i = 0 THEN
                ASSIGN LI_Prev = -1
                       LI_Pend = -1
                       LI_PRen = -1.
             ELSE
                ASSIGN LI_Prev = INTEGER(ENTRY(i, LC_GenPolNo))
                       LI_PEnd = INTEGER(ENTRY(i, LC_GenEndNo))
                       LI_PRen = INTEGER(ENTRY(i, LC_GenRenNo)).
          END.
          ELSE DO:
             ASSIGN LI_Prev = -1
                    LI_PEnd = -1
                    LI_PRen = -1.
          END.
       END.

       /* Process Record */
       IF TEMP-SUBMLL.ENDORS_NO = 0 THEN DO:
          ASSIGN LI_PolicyNo = INTEGER(SUBSTR(STRING(TEMP-SUBMLL.POLICY_NO, "99999999"),1,7)).
          IF LI_Prev    = -1 THEN LI_Prev    = LI_PolicyNo - 1.
          IF LI_FPolicy = -1 THEN LI_FPolicy = LI_Prev.
          IF LI_PolicyNo <> (LI_Prev + 1) THEN DO:
             LI_From = LI_Prev + 1.
             DO i = LI_From TO (LI_PolicyNo - 1):
                ASSIGN REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">"
                       LI_PolCK = i.
                DISPLAY REP-MSG2
                   WITH FRAME MAIN-FRAME.
                RUN lib\CkGld.p(INPUT-OUTPUT LI_PolCK).
                CREATE T_SUBMLL.
                ASSIGN T_SUBMLL.Sub_Journal = PC_Journal
                       T_SUBMLL.Product     = TEMP-SUBMLL.Product
                       T_SUBMLL.Policy_No   = LI_PolCK
                       T_SUBMLL.Endors_No   = 0
                       T_SUBMLL.Sub_Type    = "0".
             END.
          END.
          LI_Prev = LI_PolicyNo.
       END.
       ELSE DO:
          IF LL_UseRenewalNos = no OR
             TEMP-SUBMLL.SUB_TYPE = "1" THEN DO:  /* Endorsements */
             IF LI_PEnd   = -1 THEN LI_PEnd   = TEMP-SUBMLL.ENDORS_NO - 1.
             IF LI_FEndNo = -1 THEN LI_FEndNo = LI_PEnd.          
             IF TEMP-SUBMLL.ENDORS_NO <> (LI_PEnd + 1) THEN DO:
                LI_From = LI_PEnd + 1.
                DO i = LI_From TO (TEMP-SUBMLL.ENDORS_NO - 1):
                   ASSIGN REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
                   DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
                   CREATE T_SUBMLL.
                   ASSIGN T_SUBMLL.Sub_Journal = PC_Journal
                          T_SUBMLL.Product     = TEMP-SUBMLL.Product
                          T_SUBMLL.Policy_No   = 0
                          T_SUBMLL.Endors_No   = i
                          T_SUBMLL.Sub_Type    = "1".
                END.
             END.
             LI_PEnd = TEMP-SUBMLL.ENDORS_NO.
          END.
          ELSE DO:    /* Receipts */
             IF LI_PRen   = -1 THEN LI_PRen   = TEMP-SUBMLL.ENDORS_NO - 1.
             IF LI_FRenNo = -1 THEN LI_FRenNo = LI_PRen.          
             IF TEMP-SUBMLL.ENDORS_NO <> (LI_PRen + 1) THEN DO:
                LI_From = LI_PRen + 1.
                DO i = LI_From TO (TEMP-SUBMLL.ENDORS_NO - 1):
                   ASSIGN REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
                   DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
                   CREATE T_SUBMLL.
                   ASSIGN T_SUBMLL.Sub_Journal = PC_Journal
                          T_SUBMLL.Product     = TEMP-SUBMLL.Product
                          T_SUBMLL.Policy_No   = 0
                          T_SUBMLL.Endors_No   = i
                          T_SUBMLL.Sub_Type    = "3".
                END.
             END.
             LI_PRen = TEMP-SUBMLL.ENDORS_NO.
          END.
       END.

       IF LAST-OF (TEMP-SUBMLL.Product) THEN DO:   /* Save Generator END of Month Nos */
          ASSIGN LC_NGenCodes = LC_NGenCodes + "," + TEMP-SUBMLL.Product
                 LC_FGenPolNo = LC_FGenPolNo + "," + TRIM(STRING(LI_FPolicy,"->>>>>>>>9"))
                 LC_NGenPolNo = LC_NGenPolNo + "," + TRIM(STRING(LI_Prev,"->>>>>>>>9"))
                 LC_FGenEndNo = LC_FGenEndNo + "," + TRIM(STRING(LI_FEndNo,"->>>>>>>>9"))
                 LC_NGenEndNo = LC_NGenEndNo + "," + TRIM(STRING(LI_PEnd,"->>>>>>>>9"))
                 LC_FGenRenNo = LC_FGenRenNo + "," + TRIM(STRING(LI_FRenNo,"->>>>>>>>9"))
                 LC_NGenRenNo = LC_NGenRenNo + "," + TRIM(STRING(LI_PRen,"->>>>>>>>9")).
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckMissingNos MAIN-FRAME 
PROCEDURE CheckMissingNos :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FOR EACH T_SUBMLL:
    DELETE T_SUBMLL.
END.
ASSIGN LC_NGenCodes = ""
       LC_NGenPolNo = ""
       LC_NGenEndNo = ""
       LC_NGenRenNo = ""
       LC_FGenPolNo = ""
       LC_FGenEndNo = ""
       LC_FGenRenNo = "".

FOR EACH JOURNAL NO-LOCK:
    REP-MSG1 = "Checking " + JOURNAL.Descr + " Journal...".
    RUN CheckJournal (JOURNAL.Sub_Journal).
END.

IF CAN-FIND (FIRST T_SUBMLL NO-LOCK) THEN DO:
   ASSIGN LL_Errors = yes
          LC_LogMsg = "Missing Number(s) Exist(s) in Subscription Journals of " +       
                      "Month: " + LC_Month + "/" + STRING(LI_Year,"9999").
   RUN UpdateJrnlStatus (no).
   RUN SysLog IN DQ-LIB1 (LC_LogMsg).
   RUN DBSysLog IN DQ-LIB1 ("SUB","Subsc.Journal",41,LC_LogMsg).
   MESSAGE "  At least one Journal has Missing Number(s)!" SKIP(1)
           "Please Check ALL Journals before Proceeding." SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
ELSE DO:
   RUN UpdateJrnlStatus (yes).
END.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateJournals MAIN-FRAME 
PROCEDURE CreateJournals :
/*------------------------------------------------------------------------------
  Purpose:
------------------------------------------------------------------------------*/
DEF VAR LC_NewISSUED   AS CHAR NO-UNDO.

LL_Printed = no.
FOR EACH JOURNAL NO-LOCK :
    ASSIGN REPORT-NAME = LC_FilesLoc + "SJ" + STRING(PI_YEAR,"9999") + STRING(PI_MONTH,"99") + ".J" + JOURNAL.SUB_JOURNAL
           REP-MSG1 = "Printing " + JOURNAL.Descr + " Journal...".
    DISPLAY REP-MSG1 WITH FRAME MAIN-FRAME.
    /* START PRINTING */
    OUTPUT STREAM R-STREAM TO VALUE(REPORT-Name) PAGED PAGE-SIZE {&PAGE_LENGTH}.        
        ASSIGN LD_TNET        = 0
               LD_TPRMTXB     = 0
               LD_TTIMBREFIXE = 0 
               LD_TTXEMUNICIPALE = 0
               LD_TTIMBREPROP = 0
               LD_TTIMBRETOTAL = 0
               LD_TCHARGES    = 0
               LD_TCOST       = 0
               LL_FLAG        = FALSE
               LL_OK          = FALSE
               LD_TPRIMETOTALE         = 0
               LC_JOURNALDESC = JOURNAL.DESCR
               LC_ST          = " "
               LC_ISSUED      = " "
               LC_DT          = " " .
        VIEW STREAM R-STREAM FRAME REP-HEADER.        
        FOR EACH TEMP-SUBMLL WHERE TEMP-SUBMLL.SUB_JOURNAL = JOURNAL.SUB_JOURNAL NO-LOCK:
            FIND SUBFYL WHERE TEMP-SUBMLL.SUB_SERNO = SUBFYL.SUB_SERNO NO-LOCK NO-ERROR.
            IF AVAILABLE SUBFYL THEN DO:
               ASSIGN REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">".
               DISPLAY REP-MSG2 WITH FRAME MAIN-FRAME.
               IF NOT LL_OK THEN LL_OK = TRUE.           
               IF SUBSTR(TEMP-SUBMLL.SUB_TYPE,1,1) = "0" AND 
                  LL_FLAG = FALSE THEN LL_FLAG = TRUE. /* AFIN D'IMPRIMER */
               IF SUBSTR(TEMP-SUBMLL.SUB_TYPE,1,1) = "1" AND 
                  LL_FLAG  THEN DO:         /**LES TOTAUX DE LA PARTIE >0 **/
                  LC_STRING3 = "TOTALS".
                  DISPLAY STREAM R-STREAM 
                          LC_STRING3  LD_TNET  LD_TCHARGES  LD_TCOST  LD_TPRMTXB   LD_TTIMBREPROP  LD_TTIMBREFIXE
                          LD_TTIMBRETOTAL      LD_TTXEMUNICIPALE   LD_TPRIMETOTALE
                     WITH FRAME REP-REPORTER.
                  DOWN STREAM R-STREAM 1 WITH FRAME REP-REPORTER.
                  VIEW STREAM R-STREAM FRAME REP-HEADER.
                  LC_ST = "ANNULATIONS".
                  IF LINE-COUNTER (R-STREAM) < {&PAGE_LENGTH} - 1 THEN
                     PAGE STREAM R-STREAM.
                  VIEW STREAM R-STREAM FRAME REP-HEADER.
                  ASSIGN LD_TNET             = 0
                         LD_TPRMTXB          = 0
                         LD_TTIMBREFIXE      = 0
                         LD_TTXEMUNICIPALE   = 0
                         LD_TTIMBREPROP      = 0
                         LD_TTIMBRETOTAL     = 0
                         LD_TPRIMETOTALE     = 0
                         LD_TCHARGES         = 0
                         LD_TCOST            = 0
                         LL_FLAG             = FALSE.
               END. /*IF TMPSBJ >= 6 .... */
               ASSIGN LC_NewISSUED = (IF LENGTH(TEMP-SUBMLL.LC_ISSUED) = 8 
                                         THEN TEMP-SUBMLL.LC_ISSUED
                                         ELSE SUBSTR(TEMP-SUBMLL.LC_ISSUED,1,8)).
        
               IF SUBSTR(TEMP-SUBMLL.SUB_TYPE,1,1) = "1" AND LC_ISSUED <> LC_NewISSUED THEN DO:
                  ASSIGN LC_ISSUED = (IF LENGTH(TEMP-SUBMLL.LC_ISSUED) = 8 
                                         THEN TEMP-SUBMLL.LC_ISSUED
                                         ELSE SUBSTR(TEMP-SUBMLL.LC_ISSUED,1,8))
                         LC_DT = STRING(LC_ISSUED,"9999/99/99").
                  DISPLAY STREAM R-STREAM 
                          LC_DT 
                     WITH FRAME REP-DATE.            
                  DOWN STREAM R-STREAM 1 WITH FRAME REP-DATE.
                  IF LINE-COUNTER (R-STREAM) > {&PAGE_LENGTH} - 1  THEN DO:
                     LC_STRING3 = "SUB-TOTALS".       
                     DISPLAY STREAM R-STREAM 
                             LC_STRING3 LD_TNET  LD_TCHARGES  LD_TCOST  LD_TPRMTXB  LD_TTIMBREPROP  LD_TTIMBREFIXE  
                             LD_TTIMBRETOTAL     LD_TTXEMUNICIPALE   LD_TPRIMETOTALE
                        WITH FRAME REP-REPORTER.
                     DOWN STREAM R-STREAM 1 WITH FRAME REP-REPORTER.
                     /* PAGE STREAM R-STREAM. */
                     VIEW STREAM R-STREAM FRAME REP-HEADER.
                     LC_STRING3 = "SUB-TOTALS".
                     DISPLAY STREAM R-STREAM 
                             LC_STRING3 LD_TNET  LD_TCHARGES  LD_TCOST  LD_TPRMTXB   LD_TTIMBREPROP LD_TTIMBREFIXE
                             LD_TTIMBRETOTAL     LD_TTXEMUNICIPALE   LD_TPRIMETOTALE
                        WITH FRAME REP-REPORTER.
                     DOWN STREAM R-STREAM 1 WITH FRAME REP-REPORTER.
                  END.
               END.

               IF INDEX(LC_ASIS,SUBFYL.SUB_TYPE) <> 0 THEN DO: /* type = 0,1,3,6  */
                  ASSIGN LI_DAY           = DAY(SUBFYL.ISSUED)
                         LC_PRODUCT       = SUBFYL.PRODUCT
                         LI_POLICY        = SUBFYL.POLICY_NO
                         LI_ENDORS        = SUBFYL.ENDORS_NO
                         LD_NET           = ABSOLUTE(SUBFYL.LC_NET)
                         LD_TIMBREFIXE    = ABSOLUTE(SUBFYL.LC_FIXED)
                         LD_TXEMUNICIPALE = ABSOLUTE(SUBFYL.LC_TAX)
                         LD_CHARGES       = ABSOLUTE(SUBFYL.LC_CHARGES)
                         LD_COST          = ABSOLUTE(SUBFYL.LC_COST)
                         LD_PRMTXB        = ABSOLUTE(SUBFYL.LC_NET + SUBFYL.LC_CHARGES + SUBFYL.LC_COST)
                         LD_TIMBREPROP    = ABSOLUTE(SUBFYL.LC_STAMPS)
                         LD_TIMBRETOTAL   = ABSOLUTE(SUBFYL.LC_STAMPS + SUBFYL.LC_FIXED)  
                         LD_PRIMETOTALE   = ABSOLUTE(SUBFYL.LC_NET + SUBFYL.LC_CHARGES + SUBFYL.LC_COST + SUBFYL.LC_STAMPS + SUBFYL.LC_FIXED + SUBFYL.LC_TAX)
                         LD_TNET          = LD_TNET  + LD_NET 
                         LD_TPRMTXB       = LD_TPRMTXB + LD_PRMTXB
                         LD_TTXEMUNICIPALE = LD_TTXEMUNICIPALE + LD_TXEMUNICIPALE
                         LD_TCHARGES       = LD_TCHARGES + LD_CHARGES 
                         LD_TCOST          = LD_TCOST +  LD_COST 
                         LD_TTIMBREPROP    = LD_TTIMBREPROP  + LD_TIMBREPROP 
                         LD_TTIMBREFIXE    = LD_TTIMBREFIXE  + LD_TIMBREFIXE
                         LD_TTIMBRETOTAL   = LD_TTIMBRETOTAL + LD_TIMBRETOTAL 
                         LD_TPRIMETOTALE   = LD_TPRIMETOTALE + LD_PRIMETOTALE.
               END.
            
               IF TEMP-SUBMLL.SUB_OTYPE = "7" THEN DO: 
                   ASSIGN LI_DAY           = (IF LC_DT = " " 
                                                 THEN LI_DAY 
                                                 ELSE DAY(SUBFYL.ISSUED))
                          LC_PRODUCT       = SUBFYL.PRODUCT
                          LI_POLICY        = SUBFYL.POLICY_NO
                          LI_ENDORS        = SUBFYL.ENDORS_NO
                          LD_NET           = (IF SUBFYL.LC_NET < 0  THEN ABSOLUTE(SUBFYL.LC_NET) ELSE 0)
                          LD_TIMBREFIXE    = (IF SUBFYL.LC_FIXED < 0 THEN ABSOLUTE(SUBFYL.LC_FIXED) ELSE 0)
                          LD_TXEMUNICIPALE = (IF SUBFYL.LC_TAX < 0 THEN  (ABSOLUTE(SUBFYL.LC_TAX) + ABSOLUTE(SUBFYL.LC_TAXCOST)) ELSE 0)
                          LD_CHARGES       = (IF SUBFYL.LC_CHARGES < 0 THEN ABSOLUTE(SUBFYL.LC_CHARGES) ELSE 0)
                          LD_COST          = (IF SUBFYL.LC_COST < 0 THEN ABSOLUTE(SUBFYL.LC_COST) ELSE 0)
                          LD_PRMTXB        = LD_NET + LD_CHARGES + LD_COST
                          LD_TIMBREPROP    = (IF SUBFYL.LC_STAMPS < 0 THEN  (ABSOLUTE(SUBFYL.LC_STAMPS)+ ABSOLUTE(SUBFYL.LC_STPCOST)) ELSE 0)
                          LD_TIMBRETOTAL   = LD_TIMBREPROP
                          LD_PRIMETOTALE   = LD_NET + LD_CHARGES + LD_COST + LD_TIMBREFIXE + LD_TXEMUNICIPALE + LD_TIMBREPROP 
                          LD_TNET          = LD_TNET  + LD_NET 
                          LD_TPRMTXB       = LD_TPRMTXB + LD_PRMTXB  
                          LD_TTXEMUNICIPALE= LD_TTXEMUNICIPALE + LD_TXEMUNICIPALE
                          LD_TCHARGES      = LD_TCHARGES + LD_CHARGES 
                          LD_TCOST         = LD_TCOST +  LD_COST 
                          LD_TTIMBREPROP   = LD_TTIMBREPROP  + LD_TIMBREPROP 
                          LD_TTIMBREFIXE   = LD_TTIMBREFIXE  + LD_TIMBREFIXE
                          LD_TTIMBRETOTAL  = LD_TTIMBRETOTAL + LD_TIMBRETOTAL 
                          LD_TPRIMETOTALE  = LD_TPRIMETOTALE + LD_PRIMETOTALE.
               END.

               IF TEMP-SUBMLL.SUB_OTYPE = "8"  THEN DO:
                  ASSIGN LI_DAY           = (IF LC_DT = " " 
                                                 THEN LI_DAY 
                                                 ELSE DAY(SUBFYL.ISSUED))
                         LC_PRODUCT       = SUBFYL.PRODUCT
                         LI_POLICY        = SUBFYL.POLICY_NO
                         LI_ENDORS        = SUBFYL.ENDORS_NO
                         LD_NET           = (IF SUBFYL.LC_NET > 0  THEN ABSOLUTE(SUBFYL.LC_NET) ELSE 0)
                         LD_TIMBREFIXE    = (IF SUBFYL.LC_FIXED > 0 THEN ABSOLUTE(SUBFYL.LC_FIXED) ELSE 0)
                         LD_TXEMUNICIPALE = (IF SUBFYL.LC_TAX > 0 THEN (ABSOLUTE(SUBFYL.LC_TAX) + ABSOLUTE(SUBFYL.LC_TAXCOST)) ELSE 0)
                         LD_CHARGES       = (IF SUBFYL.LC_CHARGES > 0 THEN ABSOLUTE(SUBFYL.LC_CHARGES) ELSE 0)
                         LD_COST          = (IF SUBFYL.LC_COST > 0 THEN ABSOLUTE(SUBFYL.LC_COST) ELSE 0)
                         LD_PRMTXB        = LD_NET + LD_CHARGES + LD_COST
                         LD_TIMBREPROP    = (IF SUBFYL.LC_STAMPS > 0 THEN (ABSOLUTE(SUBFYL.LC_STAMPS) + ABSOLUTE(SUBFYL.LC_STPCOST)) ELSE 0)
                         LD_TIMBRETOTAL   = LD_TIMBREPROP
                         LD_PRIMETOTALE   = LD_NET + LD_CHARGES + LD_COST + LD_TIMBREFIXE + LD_TXEMUNICIPALE + LD_TIMBREPROP 
                         LD_TNET          = LD_TNET  + LD_NET 
                         LD_TPRMTXB       = LD_TPRMTXB + LD_PRMTXB  
                         LD_TTXEMUNICIPALE= LD_TTXEMUNICIPALE + LD_TXEMUNICIPALE
                         LD_TCHARGES      = LD_TCHARGES + LD_CHARGES 
                         LD_TCOST         = LD_TCOST +  LD_COST 
                         LD_TTIMBREPROP   = LD_TTIMBREPROP  + LD_TIMBREPROP 
                         LD_TTIMBREFIXE   = LD_TTIMBREFIXE  + LD_TIMBREFIXE
                         LD_TTIMBRETOTAL  = LD_TTIMBRETOTAL + LD_TIMBRETOTAL 
                         LD_TPRIMETOTALE  = LD_TPRIMETOTALE + LD_PRIMETOTALE.
               END. 

               IF TEMP-SUBMLL.SUB_OTYPE = "5" THEN DO:
                  ASSIGN LI_DAY           = DAY(SUBFYL.ISSUED)
                         LC_PRODUCT       = SUBFYL.PRODUCT
                         LI_POLICY        = SUBFYL.POLICY_NO
                         LI_ENDORS        = SUBFYL.ENDORS_NO
                         LD_NET           = (IF SUBFYL.LC_NET > 0 THEN ABSOLUTE(SUBFYL.LC_NET) ELSE 0)
                         LD_TIMBREFIXE    = (IF SUBFYL.LC_FIXED > 0 THEN ABSOLUTE(SUBFYL.LC_FIXED) ELSE 0)
                         LD_TXEMUNICIPALE = ABSOLUTE(SUBFYL.LC_TAXCOST)
                         LD_CHARGES       = (IF SUBFYL.LC_CHARGES > 0 THEN ABSOLUTE(SUBFYL.LC_NET) ELSE 0)
                         LD_COST          = (IF SUBFYL.LC_COST > 0 THEN ABSOLUTE(SUBFYL.LC_COST) ELSE 0)
                         LD_PRMTXB        = LD_NET + LD_CHARGES + LD_COST
                         LD_TIMBREPROP    = ABSOLUTE(SUBFYL.LC_STPCOST)
                         LD_TIMBRETOTAL   = LD_TIMBREFIXE + LD_TIMBREPROP
                         LD_PRIMETOTALE   = LD_NET + LD_CHARGES + LD_COST + LD_TIMBREFIXE + LD_TXEMUNICIPALE + LD_TIMBREPROP 
                         LD_TNET          = LD_TNET  + LD_NET 
                         LD_TPRMTXB       = LD_TPRMTXB + LD_PRMTXB  
                         LD_TTXEMUNICIPALE= LD_TTXEMUNICIPALE + LD_TXEMUNICIPALE
                         LD_TCHARGES      = LD_TCHARGES + LD_CHARGES 
                         LD_TCOST         = LD_TCOST +  LD_COST 
                         LD_TTIMBREPROP   = LD_TTIMBREPROP  + LD_TIMBREPROP 
                         LD_TTIMBREFIXE   = LD_TTIMBREFIXE  + LD_TIMBREFIXE
                         LD_TTIMBRETOTAL  = LD_TTIMBRETOTAL + LD_TIMBRETOTAL 
                         LD_TPRIMETOTALE  = LD_TPRIMETOTALE + LD_PRIMETOTALE.
               END.

               IF TEMP-SUBMLL.SUB_OTYPE = "9" THEN DO:
                  ASSIGN LI_DAY           = DAY(SUBFYL.ISSUED)
                         LC_PRODUCT       = SUBFYL.PRODUCT
                         LI_POLICY        = SUBFYL.POLICY_NO
                         LI_ENDORS        = SUBFYL.ENDORS_NO
                         LD_NET           = (IF SUBFYL.LC_NET < 0 THEN ABSOLUTE(SUBFYL.LC_NET) ELSE 0)
                         LD_TIMBREFIXE    = (IF SUBFYL.LC_FIXED < 0 THEN ABSOLUTE(SUBFYL.LC_FIXED) ELSE 0)
                         LD_TXEMUNICIPALE = ABSOLUTE(SUBFYL.LC_TAXCOST)
                         LD_CHARGES       = (IF SUBFYL.LC_CHARGES < 0 THEN ABSOLUTE(SUBFYL.LC_CHARGES) ELSE 0)
                         LD_COST          = (IF SUBFYL.LC_COST < 0 THEN ABSOLUTE(SUBFYL.LC_COST) ELSE 0)
                         LD_PRMTXB        = LD_NET + LD_CHARGES + LD_COST
                         LD_TIMBREPROP    = ABSOLUTE(SUBFYL.LC_STPCOST)
                         LD_TIMBRETOTAL   = LD_TIMBREFIXE + LD_TIMBREPROP
                         LD_PRIMETOTALE   = LD_NET + LD_CHARGES + LD_COST + LD_TIMBREFIXE + LD_TXEMUNICIPALE + LD_TIMBREPROP 
                         LD_TNET          = LD_TNET  + LD_NET 
                         LD_TPRMTXB       = LD_TPRMTXB + LD_PRMTXB  
                         LD_TTXEMUNICIPALE= LD_TTXEMUNICIPALE + LD_TXEMUNICIPALE
                         LD_TCHARGES      = LD_TCHARGES + LD_CHARGES 
                         LD_TCOST         = LD_TCOST +  LD_COST 
                         LD_TTIMBREPROP   = LD_TTIMBREPROP  + LD_TIMBREPROP 
                         LD_TTIMBREFIXE   = LD_TTIMBREFIXE  + LD_TIMBREFIXE
                         LD_TTIMBRETOTAL  = LD_TTIMBRETOTAL + LD_TIMBRETOTAL 
                         LD_TPRIMETOTALE  = LD_TPRIMETOTALE + LD_PRIMETOTALE.
               END. 
               CASE SUBFYL.PAY_FRQ:
                    WHEN "M" THEN LI_DUREE =  30.
                    WHEN "Q" THEN LI_DUREE =  90.
                    WHEN "H" THEN LI_DUREE = 180.
                    WHEN "Y" THEN LI_DUREE = 360.
                    OTHERWISE     LI_DUREE = 0.
               END CASE.
               ASSIGN LC_STRING  = (IF SUBFYL.PAY_MODE = "A" THEN "C/C" ELSE "")
                      LC_STRING4 = (IF SUBFYL.SRC_OF_BUS <> "0" THEN "RE" ELSE "").
               FIND PERSONS WHERE PERSONS.PIN = SUBFYL.PIN NO-LOCK NO-ERROR.
               IF AVAILABLE PERSONS THEN 
                  LC_POLICYHOLDER = PERSONS.FIRSTNAME + " " + PERSONS.FAMILY.
               ELSE
                  LC_POLICYHOLDER = "".
               RUN lib\GetAName.p(SUBFYL.AGT_CODE, no, OUTPUT LC_STRING2).
               IF RETURN-VALUE <> "" THEN LC_STRING2 = "".
               DISPLAY STREAM R-STREAM 
                       LC_PRODUCT       WHEN SUBFYL.PIN <> LI_VoidPIN
                       LI_POLICY  
                       LI_ENDORS  
                       LI_DAY           WHEN SUBFYL.PIN <> LI_VoidPIN
                       LC_POLICYHOLDER  
                       LD_NET  LD_CHARGES  LD_COST
                       LD_PRMTXB   LD_TIMBREPROP  LD_TIMBREFIXE  LD_TIMBRETOTAL  LD_TXEMUNICIPALE  LD_PRIMETOTALE
                  WITH FRAME REP-DETAIL.
                DOWN STREAM R-STREAM 1 WITH FRAME REP-DETAIL.
                IF LINE-COUNTER (R-STREAM) > {&PAGE_LENGTH} - 1  THEN DO:
                   LC_STRING3 = "SUB-TOTALS".       
                   DISPLAY STREAM R-STREAM 
                           LC_STRING3 LD_TNET  LD_TCHARGES  LD_TCOST  LD_TPRMTXB   LD_TTIMBREPROP  LD_TTIMBREFIXE  
                           LD_TTIMBRETOTAL     LD_TTXEMUNICIPALE   LD_TPRIMETOTALE
                      WITH FRAME REP-REPORTER.
                   DOWN STREAM R-STREAM 1 WITH FRAME REP-REPORTER.
                   /* PAGE STREAM R-STREAM. */
                   VIEW STREAM R-STREAM FRAME REP-HEADER.
                   LC_STRING3 = "SUB-TOTALS".
                   DISPLAY STREAM R-STREAM 
                           LC_STRING3 LD_TNET  LD_TCHARGES  LD_TCOST  LD_TPRMTXB   LD_TTIMBREPROP  LD_TTIMBREFIXE  
                           LD_TTIMBRETOTAL     LD_TTXEMUNICIPALE   LD_TPRIMETOTALE
                      WITH FRAME REP-REPORTER.
                   DOWN STREAM R-STREAM 1 WITH FRAME REP-REPORTER.
                END.      
                IF LINE-COUNTER (R-STREAM) > {&PAGE_LENGTH} - 1  THEN DO:
                    LC_STRING3 = "SUB-TOTALS".       
                    DISPLAY STREAM R-STREAM 
                            LC_STRING3 LD_TNET  LD_TCHARGES  LD_TCOST  LD_TPRMTXB   LD_TTIMBREPROP  LD_TTIMBREFIXE
                            LD_TTIMBRETOTAL     LD_TTXEMUNICIPALE   LD_TPRIMETOTALE
                       WITH FRAME REP-REPORTER.
                    DOWN STREAM R-STREAM 1 WITH FRAME REP-REPORTER.
                    LC_STRING3 = "SUB-TOTALS".
                    /* PAGE STREAM R-STREAM. */
                    VIEW STREAM R-STREAM FRAME REP-HEADER.
                    DISPLAY STREAM R-STREAM 
                            LC_STRING3 LD_TNET  LD_TCHARGES  LD_TCOST  LD_TPRMTXB   LD_TTIMBREPROP  LD_TTIMBREFIXE  
                            LD_TTIMBRETOTAL     LD_TTXEMUNICIPALE   LD_TPRIMETOTALE
                       WITH FRAME REP-REPORTER.
                    DOWN STREAM R-STREAM 1 WITH FRAME REP-REPORTER.
                END.      
            END. /*IF AVAILABLE */     
        END. /* FOR EACH */        
        IF LL_OK THEN DO: /* PRINT LAST TOTALS */
            LC_STRING3 = "TOTALS".            
            DISPLAY STREAM R-STREAM 
                    LC_STRING3 LD_TNET  LD_TCHARGES  LD_TCOST  LD_TPRMTXB   LD_TTIMBREPROP  LD_TTIMBREFIXE  
                    LD_TTIMBRETOTAL     LD_TTXEMUNICIPALE   LD_TPRIMETOTALE
               WITH FRAME REP-REPORTER.
            DOWN STREAM R-STREAM 1 WITH FRAME REP-REPORTER.
        END . /* IF LL_OK */
        /* ELSE DO :
            DISPLAY STREAM R-STREAM LC_DT WITH FRAME REP-DATE. 
            DOWN STREAM R-STREAM 1 WITH FRAME REP-DATE.
        END. */
    OUTPUT STREAM R-STREAM CLOSE.
    /* END PRINTING */
END. /* FOR EACH JOURNAL */

DO TRANSACTION
   ON ERROR UNDO, LEAVE:
   FIND CODES WHERE CODES.Tbl_Name = "_SUB-JOURNALS" 
                AND CODES.Code     = LC_JrnlDate EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      CREATE CODES.
      ASSIGN CODES.Tbl_Name  = "_SUB-JOURNALS" 
             CODES.Code      = LC_JrnlDate
             CODES.Eng_Full  = "ERRORS"
             CODES.Eng_Short = "no"
             CODES.Arb_Short = "no".
   END.
   ASSIGN CODES.Arb_Short = "yes"
          LL_Printed = yes.
   FIND CODES WHERE CODES.Tbl_Name = "_SUB-JOURNALS" 
                AND CODES.Code     = LC_JrnlDate NO-LOCK NO-ERROR.
END.
RUN SetStatus.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteJournals MAIN-FRAME 
PROCEDURE DeleteJournals :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_Files        AS CHAR NO-UNDO.
DEF VAR LC_FName        AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Files = "".
   FOR EACH JOURNAL NO-LOCK:
       ASSIGN LC_FName    = "SJ" + STRING(PI_YEAR,"9999") + STRING(PI_MONTH,"99") + 
                            ".J" + JOURNAL.SUB_JOURNAL
              LC_FileName = LC_FilesLoc + LC_FName.
       IF SEARCH(LC_FileName) <> ? THEN DO:
          OS-DELETE VALUE(LC_FileName).
          ASSIGN LC_Files = LC_Files + ", " + LC_FName.
       END.
   END.
   IF LC_Files <> "" THEN DO:
      ASSIGN LC_Files = SUBSTR(LC_Files,2)
             LC_FName = "The Files:" + LC_Files + " were Deleted from Folder: " + LC_FilesLoc +
                        " in order to Recereate them.".
      RUN DBSysLog IN DQ-LIB1 ("SUB","Subsc.Journal",11,LC_FName).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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
  HIDE FRAME MAIN-FRAME.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  DISPLAY LC_UserID LC_Station LD_Today LC_Month LI_Year LC_Status 
      WITH FRAME MAIN-FRAME.
  ENABLE Btn_Cancel MAIN-BRW MISSING-BRW Bn_CreateSubmll Bn_PrintJournals 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-FRAME 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
  {incl\ErrorMsg.i}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FlagAsVoidNo MAIN-FRAME 
PROCEDURE FlagAsVoidNo :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_SubSerNo AS INT NO-UNDO.

DO WITH FRAME MAIN-FRAME
   ON ERROR UNDO, RETURN "ERROR":
   REPEAT:
      FIND LAST B-SUBFYL USE-INDEX SUBSER EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE B-SUBFYL THEN DO:
         IF LOCKED B-SUBFYL THEN DO:
            LL_Work = yes.
            MESSAGE "Another User is Currently Issuing a Subscription," SKIP
                    "and is Locking Resources Required to Issue Void No." SKIP(1)
                    "             Would you like to Retry?" SKIP(1)
               VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
              TITLE "Resources Locked by another User..."
             UPDATE LL_Work.
            IF NOT LL_Work THEN 
               UNDO, RETURN "ERROR".
            NEXT.
         END.
         LI_SubSerNo = 1.
         LEAVE.
      END.
      ELSE DO:
         LI_SubSerNo = B-SUBFYL.Sub_SerNo + 1.
         LEAVE.
      END.
   END.
   
   FIND CURRENT B-SUBFYL NO-LOCK NO-ERROR.
   FIND CURRENT T_SUBMLL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   FIND FIRST BRANCH WHERE BRANCH.Sub_Journal = T_SUBMLL.Sub_Journal NO-LOCK NO-ERROR.
     IF NOT AVAILABLE BRANCH  THEN UNDO, RETURN "ERROR".
   FIND FIRST PRODUCT WHERE PRODUCT.Br_Code = BRANCH.Br_Code NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODUCT THEN UNDO, RETURN "ERROR".
   CREATE SUBFYL.
   ASSIGN SUBFYL.Sub_Type    = (IF T_SUBMLL.Policy_No = 0 
                                   THEN T_SUBMLL.Sub_Type 
                                   ELSE "0")
          SUBFYL.Product     = PRODUCT.Product
          SUBFYL.Policy_No   = T_SUBMLL.Policy_No 
          SUBFYL.Endors_No   = T_SUBMLL.Endors_No
          SUBFYL.Sub_SerNo   = LI_SubSerNo
          SUBFYL.Pol_SerNo   = 0
          SUBFYL.Sub_Journal = T_SUBMLL.Sub_Journal
          SUBFYL.PIN         = LI_VoidPIN
          SUBFYL.Acc_PIN     = LI_VoidPIN
          SUBFYL.Issued      = LD_EndMonth
          SUBFYL.Is_Issued   = yes
          SUBFYL.Sub_Status  = "P".
      ASSIGN LC_LogMsg = LC_LogMsg + " Flagged as Void on Subscription Journal#" + T_SUBMLL.Sub_Journal.
      RUN SysLog IN DQ-LIB1 (LC_LogMsg).
      RUN DBSysLog IN DQ-LIB1 ("SUB","Subsc.Journal",41,LC_LogMsg).
   DELETE T_SUBMLL.
   LL_Printed = no.
END.
MESSAGE "You need to Re-Create Journals" SKIP(1)
        "Once ALL Void Nos are Created." SKIP(1)
   VIEW-AS ALERT-BOX INFORMATION.
APPLY "ENTRY" TO MAIN-BRW.
APPLY "VALUE-CHANGED" TO MAIN-BRW.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateSUBMLL MAIN-FRAME 
PROCEDURE GenerateSUBMLL :
/*------------------------------------------------------------------------------
  Purpose: PREPARING TEMPORARY TABLE SUBMLL (TEMP-SUBMLL)
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LD_BegMonth = DATE(PI_Month,1,PI_Year).
   RUN lib\LastDay.p(LD_BegMonth, OUTPUT LI_LastDay).
   ASSIGN LD_EndMonth = DATE(PI_Month, LI_LastDay, PI_Year)
          REP-MSG2 = "".

   FOR EACH JOURNAL NO-LOCK , 
       EACH SUBFYL WHERE SUBFYL.Sub_Journal = JOURNAL.Sub_Journal
                     AND SUBFYL.ISSUED     >= LD_BegMonth
                     AND SUBFYL.ISSUED     <= LD_EndMonth NO-LOCK:
       ASSIGN REP-MSG1 = "Creating " + JOURNAL.Descr + " Journal...".
              REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) +
                          ">".
       DISPLAY REP-MSG1
               REP-MSG2
          WITH FRAME MAIN-FRAME.

       CREATE TEMP-SUBMLL.
       RUN PROC-ASSIGN (SUBFYL.SUB_TYPE).
    
       IF INDEX(LC_POS, SUBFYL.SUB_TYPE) > 0 THEN DO:   /* Positive: 0,1,3,8 */
          IF SUBFYL.SUB_TYPE = "8" THEN DO:
             ASSIGN TEMP-SUBMLL.SUB_TYPE = "01"
                    TEMP-SUBMLL.SUB_BDD  = STRING(DAY(SUBFYL.ISSUED),"99").
          END.
          ELSE DO:
             ASSIGN TEMP-SUBMLL.SUB_TYPE = "0" + 
                           (IF SUBFYL.SUB_TYPE = "3" AND NOT LL_UseRenewalNos 
                               THEN "1" 
                               ELSE SUBFYL.SUB_TYPE).
          END.
       END.
       
       IF INDEX(LC_NEG, SUBFYL.SUB_TYPE) > 0 THEN DO:   /* Negative: 6,7 */
          FIND POLCOM  WHERE  POLCOM.POL_SERNO = SUBFYL.POL_SERNO NO-LOCK NO-ERROR.
          IF AVAILABLE POLCOM THEN DO:
             ASSIGN TEMP-SUBMLL.LC_ISSUED = STRING( YEAR(POLCOM.ISSUED),"9999") +
                                            STRING(MONTH(POLCOM.ISSUED),"99")   +
                                            STRING(  DAY(POLCOM.ISSUED),"99") + "a"
                                            /* "-" + STRING(SUBFYL.Sub_SerNo,"999999999") */
                    TEMP-SUBMLL.SUB_TYPE = "1".
          END.          
          ELSE DO:
             IF SUBFYL.PIN = LI_VoidPIN THEN DO:
                ASSIGN TEMP-SUBMLL.LC_ISSUED = ""
                       TEMP-SUBMLL.SUB_TYPE = "10".                                          
             END.
             ELSE DO:
                MESSAGE "Could not find Policy:" SUBFYL.Product "/" SUBFYL.Policy_No
                   VIEW-AS ALERT-BOX ERROR.
             END.
          END.   
       END.

       IF SUBFYL.SUB_TYPE = "7" THEN DO:
          CREATE TEMP-SUBMLL.
          RUN PROC-ASSIGN ("0").
          ASSIGN TEMP-SUBMLL.SUB_TYPE  = "01"
                 TEMP-SUBMLL.SUB_OTYPE = "5"
                 TEMP-SUBMLL.LC_ISSUED = ""
                 TEMP-SUBMLL.SUB_BDD   = STRING(DAY(POLCOM.ISSUED),"99").
       END.

       IF SUBFYL.SUB_TYPE = "8" THEN DO:
          CREATE TEMP-SUBMLL.
          RUN PROC-ASSIGN ("8").
          FIND POLCOM  WHERE  POLCOM.POL_SERNO = SUBFYL.POL_SERNO NO-LOCK NO-ERROR.
          IF AVAILABLE POLCOM THEN DO:
             ASSIGN TEMP-SUBMLL.LC_ISSUED = STRING( YEAR(POLCOM.ISSUED),"9999") +
                                            STRING(MONTH(POLCOM.ISSUED),"99")   +
                                            STRING(  DAY(POLCOM.ISSUED),"99") + "a"
                    TEMP-SUBMLL.SUB_TYPE  = "1"
                    TEMP-SUBMLL.SUB_OTYPE = "9"
                    TEMP-SUBMLL.SUB_BDD   = STRING(DAY(POLCOM.ISSUED),"99").
          END.
          ELSE DO:
             MESSAGE "Could not find Policy:" SUBFYL.Product "/" SUBFYL.Policy_No
                VIEW-AS ALERT-BOX ERROR.
             ASSIGN TEMP-SUBMLL.LC_ISSUED = STRING( YEAR(SUBFYL.ISSUED),"9999") +
                                            STRING(MONTH(SUBFYL.ISSUED),"99")   +
                                            STRING(  DAY(SUBFYL.ISSUED),"99")
                    TEMP-SUBMLL.SUB_TYPE  = "1"
                    TEMP-SUBMLL.SUB_OTYPE = "9".
          END.
       END.
   END. /* FOR EACH */
   IF LL_CheckJrn THEN DO:
      RUN CheckMissingNos.
   END.
   ELSE DO:
     MISSING-BRW:VISIBLE = no.
   END.
   RUN SetStatus.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetPrvNos MAIN-FRAME 
PROCEDURE GetPrvNos :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_JNo      AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF NOT LL_CheckPrv THEN RETURN "".
   FIND CODES WHERE CODES.Tbl_Name = "_SUB-JOURNALS" 
                AND CODES.Code     = LC_PrvMonth NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      MESSAGE "Journals for Previous Month:" LC_PrvMonth "NOT CREATED YET!" SKIP(1)
              "            You Cannot Proceed!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.

   IF CODES.Eng_Short <> "yes" THEN DO:
      MESSAGE "Journals for Previous Month:" LC_PrvMonth "CONTAIN ERROR(s)!" SKIP(1)
              "            You Cannot Proceed!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF CODES.Arb_Full <> "" THEN DO:
      ASSIGN LI_Work = NUM-ENTRIES(CODES.Arb_Full).
      DO i = 1 TO LI_Work:
         ASSIGN LC_Work     = ENTRY(i, CODES.Arb_Full)
                LC_GenCodes = LC_GenCodes + "," + ENTRY(1,LC_Work,":")
                LC_GenPolNo = LC_GenPolNo + "," + ENTRY(2,LC_Work,":")
                LC_GenEndNo = LC_GenEndNo + "," + ENTRY(3,LC_Work,":").
         IF NUM-ENTRIES(LC_Work) = 4 THEN
            LC_GenRenNo = LC_GenRenNo + "," + ENTRY(4,LC_Work,":").
         ELSE
            LC_GenRenNo = LC_GenRenNo + ",".
      END.
      ASSIGN LC_GenCodes = SUBSTR(LC_GenCodes, 2)       /* Generator  Codes List */
             LC_GenPolNo = SUBSTR(LC_GenPolNo, 2)       /* Last Policy  Nos List */
             LC_GenEndNo = SUBSTR(LC_GenEndNo, 2)       /* Last Endors. Nos List */
             LC_GenRenNo = SUBSTR(LC_GenRenNo, 2).      /* Last Receipt Nos List */
             

   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE JrnExist MAIN-FRAME 
PROCEDURE JrnExist :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN LC_Journals = ""
          LL_Created  = no.
   FOR EACH JOURNAL NO-LOCK:
       ASSIGN LC_FileName = LC_FilesLoc + "SJ" + 
                            STRING(PI_YEAR,"9999") + STRING(PI_MONTH,"99") + 
                            ".J" + JOURNAL.SUB_JOURNAL.
       IF SEARCH(LC_FileName) <> ? THEN DO:
          ASSIGN LC_Journals = LC_Journals + "," + JOURNAL.SUB_JOURNAL.
       END.
   END.
   IF LC_Journals <> "" THEN
      ASSIGN LC_Journals = SUBSTR(LC_Journals,2)
             LL_Created  = yes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PROC-ASSIGN MAIN-FRAME 
PROCEDURE PROC-ASSIGN :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_SubType   AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FIND PRODUCT WHERE PRODUCT.Product = SUBFYL.PRODUCT NO-LOCK NO-ERROR.
   /* FIND POLGEN  WHERE POLGEN.POLGENERATOR = PRODUCT.POLGENERATOR NO-LOCK NO-ERROR. */
   ASSIGN TEMP-SUBMLL.SUB_JOURNAL = SUBFYL.SUB_JOURNAL
          TEMP-SUBMLL.SUB_TYPE    = PC_SubType
          TEMP-SUBMLL.LC_ISSUED   = ""
          TEMP-SUBMLL.PRODUCT     = PRODUCT.PolGenerator
          TEMP-SUBMLL.ENDORS_NO   = SUBFYL.ENDORS_NO
          TEMP-SUBMLL.POLICY_NO   = SUBFYL.POLICY_NO
                                    /* (IF SUBFYL.SUB_TYPE = "7"
                                        THEN (SUBFYL.POLICY_NO - 1) /* ((SUBFYL.POLICY_NO * 10) + 1) */
                                        ELSE SUBFYL.POLICY_NO) */
          TEMP-SUBMLL.SUB_BDD     = ""
          TEMP-SUBMLL.SUB_OTYPE   = SUBFYL.SUB_TYPE
          TEMP-SUBMLL.SUB_SERNO   = SUBFYL.SUB_SERNO.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetStatus MAIN-FRAME 
PROCEDURE SetStatus :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT LL_CheckJrn THEN DO:
      ASSIGN LC_Status = "Journals NOT Created by IMS.2 !"
             LC_Status:FGCOLOR = 15
             LC_Status:BGCOLOR = 12.
      DISPLAY LC_Status WITH FRAME MAIN-FRAME.
      RETURN "".
   END.
   LC_Status:BGCOLOR = 15.
   FIND CODES WHERE CODES.Tbl_Name = "_SUB-JOURNALS" 
                AND CODES.Code     = LC_JrnlDate NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      ASSIGN LC_Status = "Journals Not Created Yet"
             LC_Status:FGCOLOR = 12.
   END.
   ELSE DO:
      IF CODES.Eng_Short <> "yes" THEN DO:
         ASSIGN LC_Status = "Journals Contain Error(s)!"
                LC_Status:FGCOLOR = 12.
      END.
      ELSE DO:
         IF CODES.Arb_Short = "yes" THEN
            ASSIGN LC_Status = "Journals Are OK and Printed."
                   LC_Status:FGCOLOR = 9.
         ELSE
            ASSIGN LC_Status = "Journals Are OK, but NOT Printed!"
                   LC_Status:FGCOLOR = 12.
      END.
   END.
   DISPLAY LC_Status WITH FRAME MAIN-FRAME.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateJrnlStatus MAIN-FRAME 
PROCEDURE UpdateJrnlStatus :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PL_Status   AS LOG  NO-UNDO.
DEF VAR LC_LastNos              AS CHAR NO-UNDO.
DEF VAR LC_FirstNos             AS CHAR NO-UNDO.

IF NOT LL_CheckJrn THEN RETURN "".

ASSIGN LC_NGenCodes = SUBSTR(LC_NGenCodes, 2)
       LC_NGenPolNo = SUBSTR(LC_NGenPolNo, 2)
       LC_NGenEndNo = SUBSTR(LC_NGenEndNo, 2)
       LC_NGenRenNo = SUBSTR(LC_NGenRenNo, 2)
       LC_FGenPolNo = SUBSTR(LC_FGenPolNo, 2)
       LC_FGenEndNo = SUBSTR(LC_FGenEndNo, 2)
       LC_FGenRenNo = SUBSTR(LC_FGenRenNo, 2).

DO TRANSACTION
   ON ERROR UNDO, RETURN "ERROR":
   FIND CODES WHERE CODES.Tbl_Name = "_SUB-JOURNALS" 
                AND CODES.Code     = LC_JrnlDate EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE CODES THEN DO:
      CREATE CODES.
      ASSIGN CODES.Tbl_Name  = "_SUB-JOURNALS" 
             CODES.Code      = LC_JrnlDate.
   END.
   ASSIGN CODES.Eng_Full  = STRING(PL_Status,"OK/ERRORS")
          CODES.Eng_Short = STRING(PL_Status,"yes/no")
          LI_Work         = NUM-ENTRIES(LC_NGenCodes)
          LC_FirstNos     = ""
          LC_LastNos      = "".
          
   DO i = 1 TO LI_Work:
      ASSIGN LC_FirstNos = LC_FirstNos + "," +
                              ENTRY(i,LC_NGenCodes) + ":" +
                              ENTRY(i,LC_FGenPolNo) + ":" +
                              ENTRY(i,LC_FGenEndNo) + ":" +
                              ENTRY(i,LC_FGenRenNo)
             LC_LastNos  = LC_LastNos + "," +
                              ENTRY(i,LC_NGenCodes) + ":" +
                              ENTRY(i,LC_NGenPolNo) + ":" +
                              ENTRY(i,LC_NGenEndNo) + ":" +
                              ENTRY(i,LC_NGenRenNo).
   END.
   ASSIGN CODES.Frn_Full  = SUBSTR(LC_FirstNos, 2)
          CODES.Arb_Full  = SUBSTR(LC_LastNos,  2)
          CODES.Arb_Short = "no".
   
   FIND CODES WHERE CODES.Tbl_Name = "_SUB-JOURNALS" 
                AND CODES.Code     = LC_JrnlDate NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

