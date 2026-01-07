&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
  Description: EXTRACTION OF COMMISSIONS FOR SPRING SYSTEM.
       Author: E. BITAR 
------------------------------------------------------------------------*/
{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     no
&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
    DEF VAR P_CCID          AS CHAR NO-UNDO.
    DEF VAR P_CCDate        AS DATE NO-UNDO.
&ELSE
    DEF INPUT PARAM P_CCID          AS CHAR .
    DEF INPUT PARAM P_CCDate        AS DATE. 

    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ************************ DEFINE REPORT HERE  *********************** */
DEF VAR LL_HALTED   AS LOG NO-UNDO.
DEF VAR LC_PROGRAM AS CHAR NO-UNDO.
DEF VAR LC_WORK  AS CHAR NO-UNDO.
DEF VAR LC_TYPE  AS CHAR NO-UNDO.
DEF VAR LC_AGT   AS CHAR NO-UNDO.
DEF VAR LI_DATE  AS INT  NO-UNDO.
DEF VAR LI_CTR   AS INT  NO-UNDO INIT 0.

DEF VAR LC_Agent            AS CHAR     NO-UNDO.
DEF VAR LC_Output           AS CHAR     NO-UNDO.
DEF VAR LD_RDATE            AS DATE     NO-UNDO.
DEF VAR LC_Holder           AS CHAR     NO-UNDO.
DEF VAR LD_Fromdate         AS DATE     NO-UNDO.
DEF VAR LC_Address          AS CHAR     NO-UNDO.
DEF VAR Lc_Expiry           AS CHAR     NO-UNDO.
DEF VAR Lc_CArdNo           AS CHAR     NO-UNDO.
DEF VAR LC_name             AS CHAR     NO-UNDO.

DEF TEMP-TABLE T-CCExpirY 
    FIELD CArdId     AS CHAR 
    FIELD CardNO     AS CHAR
    FIELD ExpiryDate AS CHAR
    FIELD Pin        AS INT
    FIELD Per_Title  AS CHAR
    FIELD FirstName  AS CHAR
    FIELD LastName   AS CHAR
    FIELD Gender     AS CHAR
    FIELD Family     AS CHAR
    FIELD Mobile     AS CHAR
    FIELD Email      AS CHAR 
    FIELD Address    AS CHAR
    FIELD Agt_Type   AS CHAR
    FIELD Agt_Code   AS CHAR 
    FIELD Agt_Name   AS CHAR 
    INDEX  Expiry IS PRIMARY UNIQUE CArdId CardNO Agt_Code .

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES COLLECTOR

/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define QUERY-STRING-Main-Dlg FOR EACH COLLECTOR SHARE-LOCK
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH COLLECTOR SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg COLLECTOR
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg COLLECTOR


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Print LD_from LD_To Btn_Cancel RECT-136 
&Scoped-Define DISPLAYED-OBJECTS LD_from LD_To 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 12 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     LABEL "Print" 
     SIZE 12 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LD_from AS DATE FORMAT "99/99/9999":U 
     LABEL "From" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05 NO-UNDO.

DEFINE VARIABLE LD_To AS DATE FORMAT "99/99/9999":U 
     LABEL "To" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1.05 NO-UNDO.

DEFINE VARIABLE REP-MSG1 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 68 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE REP-MSG2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 68 BY 1.05
     BGCOLOR 7 FGCOLOR 11 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-136
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 71.4 BY 5.95.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Dlg FOR 
      COLLECTOR SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Print AT ROW 1.76 COL 60.6 HELP
          "Generate Report"
     LD_from AT ROW 2.48 COL 10.2 COLON-ALIGNED
     LD_To AT ROW 2.48 COL 38.4 COLON-ALIGNED
     Btn_Cancel AT ROW 3 COL 60.6
     REP-MSG1 AT ROW 4.33 COL 3 COLON-ALIGNED NO-LABEL
     REP-MSG2 AT ROW 5.43 COL 3 COLON-ALIGNED NO-LABEL
     RECT-136 AT ROW 1.33 COL 2.8
     SPACE(0.99) SKIP(0.33)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "List of Expired Credit Cards"
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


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
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG1 IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG1:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* SETTINGS FOR FILL-IN REP-MSG2 IN FRAME Main-Dlg
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       REP-MSG2:HIDDEN IN FRAME Main-Dlg           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _TblList          = "ims.COLLECTOR"
     _Options          = "SHARE-LOCK"
     _Query            is OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON END-ERROR OF FRAME Main-Dlg /* List of Expired Credit Cards */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* List of Expired Credit Cards */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* List of Expired Credit Cards */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Main-Dlg
ON CHOOSE OF Btn_Cancel IN FRAME Main-Dlg /* Cancel */
DO:
   IF SELF:LABEL = "Stop" THEN DO:
      LL_Halted = yes.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print */
DO:
   /*RUN PrintReport.*/
    ASSIGN LD_Fromdate = DATE(LD_From:SCREEN-VALUE IN FRAME MAIN-DLG)
        LD_RDATE = DATE(LD_To:SCREEN-VALUE IN FRAME MAIN-DLG).
    RUN VALIDATEData.
    IF RETURN-VALUE = "" THEN
        RUN ExcelExport.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_from
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_from Main-Dlg
ON ENTRY OF LD_from IN FRAME Main-Dlg /* From */
DO:
    HIDE REP-MSG1 REP-MSG2.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_from Main-Dlg
ON LEAVE OF LD_from IN FRAME Main-Dlg /* From */
DO:
  IF STRING (LD_From) <> LD_From:SCREEN-VALUE THEN
       RUN deleteTemp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_To
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_To Main-Dlg
ON ENTRY OF LD_To IN FRAME Main-Dlg /* To */
DO:
  HIDE REP-MSG1 REP-MSG2 .
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_To Main-Dlg
ON LEAVE OF LD_To IN FRAME Main-Dlg /* To */
DO:
  IF STRING (LD_To) <> LD_TO:SCREEN-VALUE THEN
       RUN deleteTemp.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
   RUN enable_UI.
   LD_To:SCREEN-VALUE = STRING(P_CCDate) .
   LD_From:SCREEN-VALUE = STRING(P_CCDate).
   WAIT-FOR CHOOSE OF Btn_Cancel IN FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CreateTemp Main-Dlg 
PROCEDURE CreateTemp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

FOR EACH CRCARDS WHERE CRCARDS.CC_ID = P_CCID 
    AND CRCARDS.CC_EXPIRY <= LD_RDATE 
    AND CRCARDS.CC_EXPIRY >= LD_Fromdate  NO-LOCK 
    BY CRCARDS.CC_EXPIRY:
     IF CRCARDS.CC_Stopped THEN NEXT.
    RUN lib\GetPName.p (CRCARDS.PIN, no, OUTPUT LC_Holder).
    FIND PERSONS WHERE PERSONS.pin = CRCards.PIN      NO-LOCK NO-ERROR.
    FIND address WHERE address.pin = CRCARDS.PIN 
        AND PERSONS.Col_Adr = ADDRESS.Adr_Seq NO-LOCK NO-ERROR.
    IF AVAILABLE ADDRESS THEN 
        ASSIGN LC_Address = ADDRESS.Adr_Line1 
                          + " " + ADDRESS.Adr_Line2
                          + " " + ADDRESS.Adr_Line3 
                          + "  " + ADDRESS.Adr_Phone[1] 
                          + "  " + ADDRESS.Adr_Phone[2] 
                          + "  " + ADDRESS.Adr_Phone[3].
    ELSE ASSIGN LC_Address = "".
    
    ASSIGN Lc_Expiry = " " + STRING (CRCARDS.CC_EXPIRY,"99/99/9999")   
           LC_CArdNO = STRING (CRCARDS.CC_NO   ,"9999-9999-9999-9999")
           LC_Name   = CAPS (SUBSTR (TRIM(PERSONS.Per_Title) , 1 , 1)) 
                     + LOWER (SUBSTR (TRIM(PERSONS.Per_Title) , 2)) 
                     + " " + CAPS (SUBSTR (TRIM(PERSONS.Family) , 1 , 1)) 
                     + LOWER (SUBSTR (TRIM(PERSONS.Family) , 2)).
        
    FOR EACH polcom WHERE polcom.pin = CRCARDS.pin  
        AND LOOKUP (POLCOM.STATUS_CODE, "I,A") > 0
        AND POLCOM.Pay_Mode =  "k" 
        AND POLCOM.Acc_PIN = CRCARDS.pin
        AND polcom.cc_seq = CRCARDS.CC_Seq NO-LOCK :
        IF POLCOM.Rec_Type <> "1" THEN NEXT.
        FIND AGENTS WHERE AGENTS.agt_code = polcom.agt_code NO-LOCK NO-ERROR.
        IF AVAILABLE AGENTS THEN
            RUN lib\GetAName.p (AGENTS.Agt_Code, no, OUTPUT LC_Agent).
        FIND T-CCExpiry WHERE T-CCExpiry.CardID = CRCARDS.CC_ID
            AND T-CCExpiry.CardNo = LC_CArdNO
            AND T-CCExpiry.Agt_Code = Agents.Agt_code NO-LOCK NO-ERROR.
        IF AVAILABLE T-CCExpiry THEN NEXT.
        ELSE DO:
            CREATE T-CCExpiry.
            ASSIGN 
                T-CCExpiry.CArdId     = CRCARDS.CC_ID 
                T-CCExpiry.CardNO     = LC_CArdNO
                T-CCExpiry.ExpiryDate = Lc_Expiry
                T-CCExpiry.Pin        = CRCards.PIN
                T-CCExpiry.Per_TITLe  = CAPS (SUBSTR (TRIM(PERSONS.Per_Title) , 1 , 1)) + LOWER (SUBSTR (TRIM(PERSONS.Per_Title) , 2))
                T-CCExpiry.FirstName  = PERSONS.FirstName
                T-CCExpiry.LastName   = PERSONS.Family 
                T-CCExpiry.Gender     = PERSONS.Gender
                T-CCExpiry.Family     = LC_Name  
                T-CCExpiry.Mobile     = PERSONS.Mobile
                T-CCExpiry.Email      = PERSONS.Email
                T-CCExpiry.Address    = LC_Address
                T-CCExpiry.Agt_Type   = AGENTS.Agt_Type
                T-CCExpiry.Agt_Code   = AGENTS.Agt_CODE
                T-CCExpiry.Agt_Name   = LC_AGENT .
        END.
    END.
    FIND FIRST polcom WHERE POLCOM.Rec_Type = "1" 
        AND polcom.pin = CRCARDS.pin 
        AND polcom.cc_seq = CRCARDS.CC_Seq NO-LOCK NO-ERROR.
    IF AVAILABLE polcom THEN NEXT.
    FIND T-CCExpiry WHERE T-CCExpiry.CardID = CRCARDS.CC_ID
        AND T-CCExpiry.CardNo = LC_CArdNO   NO-LOCK NO-ERROR.
    IF AVAILABLE T-CCExpiry THEN NEXT.
    ELSE DO:
        CREATE T-CCExpiry.
        ASSIGN
            T-CCExpiry.CArdId     = CRCARDS.CC_ID
            T-CCExpiry.CardNO     = LC_CArdNO
            T-CCExpiry.ExpiryDate = Lc_Expiry
            T-CCExpiry.Pin        = CRCards.PIN
            T-CCExpiry.Per_TITLe  = PERSONS.per_title
            T-CCExpiry.FirstName  = PERSONS.FirstName
            T-CCExpiry.LastName   = PERSONS.Family 
            T-CCExpiry.Gender     = PERSONS.Gender
            T-CCExpiry.Family     = LC_Name
            T-CCExpiry.Mobile     = PERSONS.Mobile
            T-CCExpiry.Email      = PERSONS.Email
            T-CCExpiry.Address    = LC_Address
            T-CCExpiry.Agt_Type   =  ""
            T-CCExpiry.Agt_Code   =  ""
            T-CCExpiry.Agt_Name   =  "".
    END.
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE deleteTemp Main-Dlg 
PROCEDURE deleteTemp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
FOR EACH T-CCExpirY EXCLUSIVE-LOCK:
    DELETE T-CCExpirY.
END.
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

  {&OPEN-QUERY-Main-Dlg}
  GET FIRST Main-Dlg.
  DISPLAY LD_from LD_To 
      WITH FRAME Main-Dlg.
  ENABLE Btn_Print LD_from LD_To Btn_Cancel RECT-136 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExcelExport Main-Dlg 
PROCEDURE ExcelExport :
ASSIGN LC_Output = "C:\IMS\ExpiredCC" 
                    + string(day(LD_RDATE)) 
                    + STRING(MONTH(LD_RDate)) 
                    + STRING(YEAR(LD_RDate)) 
                    + ".csv".
SESSION:SET-WAIT-STATE ("General").
RUN CreateTemp.
SESSION:SET-WAIT-STATE ("").
FIND FIRST T-CCExpiry  NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-CCExpiry THEN DO:
    ASSIGN REP-MSG1 = "There Were No Data To Export "
           REP-MSG2 = "Pls Change The Criteria".
    DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-DLG.
    RETURN NO-APPLY.
END.
    
IF AVAILABLE T-CCExpiry THEN DO:
    OUTPUT  TO VALUE(LC_OUTPUT).
    EXPORT DELIMITER ","
        "Card ID"                                        
        "Card #"                                       
        "Expiry Date"                              
        "Pin Card Holder"                                      
        "Title"
        "First Name"
        "Last Name"
        "Gender"
        "Title & Family"
        "Mobile"
        "Email"
        "Contact Address"
        "Agent Type"
        "Agent Code"
        "Agent Name"   .                              
    FOR EACH T-CCExpiry NO-LOCK:
        EXPORT DELIMITER "," 
            T-CCExpiry.CARDID 
            T-CCExpiry.CArdNO  
            T-CCExpiry.EXpiry
            T-CCExpiry.PIN
            T-CCExpiry.Per_Title
            T-CCExpiry.FirstName 
            T-CCExpiry.LastName
            T-CCExpiry.Gender 
            T-CCExpiry.Family
            T-CCExpiry.Mobile
            T-CCExpiry.Email
            T-CCExpiry.Address       
            T-CCExpiry.Agt_Type
            T-CCExpiry.Agt_Code
            T-CCExpiry.Agt_Name.  
    END.
    OUTPUT CLOSE.   
    RUN DeleteTemp.
END.
ASSIGN REP-MSG1 = "Export Normally Terminated To : "
    REP-MSG2 = LC_Output.
DISPLAY REP-MSG1 REP-MSG2 WITH FRAME MAIN-DLG.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReport Main-Dlg 
PROCEDURE PrintReport :
/*DEF VAR LC_Output           AS CHAR     NO-UNDO.
DEF VAR LD_RDATE            AS DATE     NO-UNDO.
DEF VAR LC_Holder           AS CHAR     NO-UNDO.
DEF VAR LG_PRINT            AS LOG      NO-UNDO.
DEF VAR LC_Agent            AS CHAR     NO-UNDO.
DEF VAR LD_Fromdate         AS DATE     NO-UNDO.
ASSIGN 
    LC_RepDate  = STRING(TODAY, "99/99/9999")
    LC_RepTime  = STRING(TIME, "HH:MM")
    LD_Fromdate = DATE(LD_From:SCREEN-VALUE IN FRAME MAIN-DLG)
    LD_RDATE = DATE(LD_To:SCREEN-VALUE IN FRAME MAIN-DLG)
    LC_Output = "C:\IMS\ExpiredCC" + string(day(LD_RDATE)) + STRING(MONTH(LD_RDate)) + STRING(YEAR(LD_RDate)) + ".TXT".
    
OUTPUT STREAM R-STREAM TO VALUE(LC_OUTPUT).
DISPLAY STREAM R-STREAM
    GC_CoName                           FORMAT "X(80)"
    "Date:"                                             AT 100
    LC_RepDate                          FORMAT "X(10)"  
    SKIP(1)
    P_CCID                              FORMAT "X(4)"   AT 25 
    " EXPIRED CREDIT CARDS LIST for period between: " AT 29
    LD_Fromdate                         FORMAT "99/99/9999"
    LD_RDate                            FORMAT "99/99/9999"  
    /*SKIP(1)*/
/*    "Page:"                                             AT 100
    STRING(PAGE-NUMBER(R-STREAM),">>,>>9")   FORMAT "X(6)" */
    SKIP(1)
         WITH FRAME EHEAD DOWN STREAM-IO  WIDTH 315
          NO-LABELS NO-BOX USE-TEXT .

DISPLAY STREAM R-STREAM 
    "PIN"                                        AT 3
    "NAME"                                       AT 20
    "CREDIT CARD #"                              AT 65
    "AGENT"                                      AT 85
    "EXPIRY DATE"                                AT 125 

    FILL('=', 10)            FORMAT "X(10)"      AT 3
    FILL('=', 40)            FORMAT "X(40)"      AT 20
    FILL('=', 16)            FORMAT "X(16)"      AT 65
    FILL('=', 38)            FORMAT "X(38)"      AT 85
    FILL('=', 13)            FORMAT "X(13)"      AT 125
        WITH FRAME EMENU DOWN STREAM-IO WIDTH 315 NO-LABELS NO-BOX USE-TEXT.

LG_PRINT = FALSE.

FOR EACH CRCARDS WHERE CRCARDS.CC_ID = P_CCID AND CRCARDS.CC_EXPIRY <= LD_RDATE AND CRCARDS.CC_EXPIRY > lD_Fromdate  NO-LOCK BY CRCARDS.CC_EXPIRY:
    RUN lib\GetPName.p (CRCARDS.PIN, no, OUTPUT LC_Holder).
    FIND FIRST CCollect WHERE CCollect.PIN = CRCards.PIN AND CCollect.CC_ID = CRCards.CC_ID NO-LOCK NO-ERROR.
    IF AVAIL CCollect THEN DO:
        FIND FIRST SUBFYL WHERE SUBFYL.CC_Seq = CCollect.CC_Seq AND SUBFYL.Sub_SerNo = CCollect.Sub_SerNo NO-LOCK NO-ERROR.
        IF AVAIL SUBFYL THEN DO:
            RUN lib\GetAName.p (SUBFYL.Agt_Code, no, OUTPUT LC_Agent).
        END.
    END.
    
    LG_PRINT = TRUE.

    ASSIGN REP-MSG1 = "Expiry Date: " + STRING(CRCARDS.CC_EXPIRY, "99/99/9999") 
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 60 THEN "" ELSE REP-MSG2) + ">>>>>>".

    DISPLAY REP-MSG1
           REP-MSG2
      WITH FRAME MAIN-DLG.

    DISPLAY STREAM R-STREAM 
            CRCARDS.PIN                                 AT 3
            LC_Holder           FORMAT "X(40)"          AT 20
            CRCARDS.CC_NO       FORMAT "X(16)"          AT 65
            LC_AGENT            FORMAT "X(40)"          AT 85
            CRCARDS.CC_EXPIRY   FORMAT "99/99/9999"     AT 125 
      WITH FRAME EDET DOWN STREAM-IO WIDTH 315
        NO-LABELS NO-BOX USE-TEXT.
END.

OUTPUT STREAM R-STREAM CLOSE.
IF LG_PRINT = TRUE THEN RUN util\ViewFilD.w (LC_output).


REP-MSG1 = (IF LG_PRINT = TRUE THEN "Printing Normally Terminated."
                               ELSE "Nothing to Print!").
DISPLAY REP-MSG1 WITH FRAME MAIN-DLG.
HIDE REP-MSG2 .

RETURN "".*/
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetProgressBar Main-Dlg 
PROCEDURE SetProgressBar :
/*------------------------------------------------------------------------------
  Note: IF iIncrementValue = 0 Then Reser P-Bar to 0.
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER iIncrementValue AS INT   NO-UNDO.
DO WITH FRAME Main-Dlg:
 /*  IF iIncrementValue = 0 THEN
      ASSIGN chCtrlFrame:CONTROLS:ITEM(1):Value = 0
             pb_nrecords = 0.
   ELSE
      ASSIGN PB_NRecords = PB_NRecords + iIncrementValue
             chCtrlFrame:CONTROLS:ITEM(1):Value = (PB_NRecords * 100) / PB_Total.*/
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Main-Dlg 
PROCEDURE ValidateData :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-dlg:
/*   IF LD_TO = ? OR LD_From = ? THEN DO:
      MESSAGE "Missing Date!" VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LD_From IN FRAME Main-dlg.
      RETURN NO-APPLY.
   END.*/
    ASSIGN LD_TO = DATE (LD_To:SCREEN-VALUE)
        LD_From = DATE (LD_From:SCREEN-VALUE) .
    
IF LD_TO < LD_From  THEN DO:
      MESSAGE   "Invalid Date!" VIEW-AS ALERT-BOX ERROR.
      APPLY "ENTRY" TO LD_From IN FRAME Main-dlg.
      RETURN "error".
   END.
/*   IF LD_Date > TODAY THEN DO:
      RUN ErrorMsg ("Invalid Starting Date!").
      APPLY "ENTRY" TO LD_From.
      RETURN "ERROR".
   END.*/
   RETURN "".
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

