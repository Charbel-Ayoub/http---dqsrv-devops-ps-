&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.      */
/*----------------------------------------------------------------------*/

/* Create an unnamed pool to store all the widgets created 
     by this procedure. This is a good default which assures
     that this procedure's triggers and internal procedures 
     will execute in this procedure's storage, and that proper
     cleanup will occur on deletion of the procedure. */

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */


{incl\sysvar.i}
{incl\Dialog.i}
{TheCompanyname.i}

&SCOPED-DEFINE MODULE      RestoreINI
&SCOPED-DEFINE PATH_INI    "UTIL\Backup\" /*+ gc_codir + "\" */

DEFINE VARIABLE LC_DBK_Path   AS CHARACTER  NO-UNDO.
DEFINE VARIABLE LC_IniFile  AS CHARACTER  NO-UNDO.
DEFINE VARIABLE LL_Save      AS LOGICAL    NO-UNDO.
DEFINE VARIABLE LL_FirstLoad AS LOGICAL    NO-UNDO.

DEFINE VARIABLE LC_DefaultTest AS CHARACTER  NO-UNDO.
DEFINE VARIABLE LC_DefaultNew AS CHARACTER  NO-UNDO.

/*DEFINE STREAM R-Stream. */
DEFINE STREAM R-Get_Files.
DEFINE STREAM R-RestoreW.
DEFINE STREAM R-Parameters.

DEFINE STREAM R-streamIni.


DEF VAR LR_RECID  AS RECID        NO-UNDO.
/*DEFINE VARIABLE LL_Change AS LOGICAL    NO-UNDO.*/
DEFINE VARIABLE LC_Selected AS CHAR  NO-UNDO.

DEFINE NEW SHARED TEMP-TABLE T-OffLine 
    FIELD T_Name  AS CHARACTER
    FIELD T_Date  AS DATE
    FIELD T_Time  AS INTEGER
    FIELD T_cTime AS CHARACTER
    FIELD T_Day   AS CHARACTER
    FIELD T_FileSize AS DECIMAL
    INDEX T_index IS PRIMARY T_Date T_Time .

DEFINE NEW SHARED TEMP-TABLE T-OLI 
    FIELD T_Name  AS CHARACTER
    FIELD T_Date  AS DATE
    FIELD T_Time  AS INTEGER
    FIELD T_cTime AS CHARACTER
    FIELD T_Day   AS CHARACTER
    FIELD T_FileSize AS DECIMAL
    INDEX T_index IS PRIMARY T_Date DESCENDING T_Time DESCENDING.

DEFINE NEW SHARED TEMP-TABLE T-AllOLI 
    FIELD T_Name  AS CHARACTER
    FIELD T_Date  AS DATE
    FIELD T_Time  AS INTEGER
    FIELD T_cTime AS CHARACTER
    FIELD T_Day   AS CHARACTER
    FIELD T_FileSize AS DECIMAL
    INDEX T_index IS PRIMARY T_Date T_Time.

DEFINE NEW SHARED TEMP-TABLE T-Parameter
    FIELD T_SEQ   AS INT
    FIELD T_Name  AS CHARACTER
    FIELD T_Value AS CHARACTER
    FIELD T_EnableBRW AS CHARACTER
    FIELD T_Locked    AS LOGICAL
    FIELD T_Original  AS CHARACTER
    FIELD T_Mandatory  AS CHARACTER
    FIELD T_HelpValue  AS CHARACTER /*R = Read, D = Default(read from OfflineBackup-... .ini*/
    INDEX T_index IS PRIMARY T_Name
    INDEX T_SEQ T_SEQ.

DEFINE NEW SHARED TEMP-TABLE T-AllParameter
    FIELD T_Name  AS CHARACTER
    FIELD T_Value AS CHARACTER
    INDEX T_index IS PRIMARY T_Name.

DEFINE NEW SHARED TEMP-TABLE T-StFile
    FIELD T_Line  AS CHARACTER
    FIELD T_Seq   AS INT
    INDEX T_Seq T_SEQ.

/*DEF VAR LC_weekday AS CHAR INIT "Sunday,Monday,Tuesday,Wednesday,Thursday,Friday,Saturday" NO-UNDO.*/
DEF VAR LC_weekday AS CHAR INIT "Sun,Mon,Tue,Wed,Thu,Fri,Sat" NO-UNDO.
DEFINE VARIABLE LC_Unit  AS CHARACTER  INIT "MB"  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME DEFAULT-FRAME
&Scoped-define BROWSE-NAME OffLine-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-OffLine T-OLI T-Parameter

/* Definitions for BROWSE OffLine-BRW                                   */
&Scoped-define FIELDS-IN-QUERY-OffLine-BRW T-OffLine.T_Date T-OffLine.T_cTime T-OffLine.T_DAY T-OffLine.T_Name T-OffLine.T_FileSize /*FORMAT 999999.99*/ /*STRING (LC_Unit)*/   
&Scoped-define ENABLED-FIELDS-IN-QUERY-OffLine-BRW   
&Scoped-define SELF-NAME OffLine-BRW
&Scoped-define QUERY-STRING-OffLine-BRW FOR EACH T-OffLine BY t_date DESC BY t_time DESC
&Scoped-define OPEN-QUERY-OffLine-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-OffLine BY t_date DESC BY t_time DESC.
&Scoped-define TABLES-IN-QUERY-OffLine-BRW T-OffLine
&Scoped-define FIRST-TABLE-IN-QUERY-OffLine-BRW T-OffLine


/* Definitions for BROWSE OLI-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-OLI-BRW T-OLI.T_Date T-OLI.T_cTime T-OLI.T_DAY T-OLI.T_Name T-OLI.T_FileSize   
&Scoped-define ENABLED-FIELDS-IN-QUERY-OLI-BRW   
&Scoped-define SELF-NAME OLI-BRW
&Scoped-define QUERY-STRING-OLI-BRW FOR EACH T-OLI
&Scoped-define OPEN-QUERY-OLI-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-OLI .
&Scoped-define TABLES-IN-QUERY-OLI-BRW T-OLI
&Scoped-define FIRST-TABLE-IN-QUERY-OLI-BRW T-OLI


/* Definitions for BROWSE Param-BRW                                     */
&Scoped-define FIELDS-IN-QUERY-Param-BRW T-Parameter.T_Name T-Parameter.T_Value   
&Scoped-define ENABLED-FIELDS-IN-QUERY-Param-BRW   
&Scoped-define SELF-NAME Param-BRW
&Scoped-define QUERY-STRING-Param-BRW FOR EACH T-Parameter BY T_SEQ
&Scoped-define OPEN-QUERY-Param-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-Parameter BY T_SEQ.
&Scoped-define TABLES-IN-QUERY-Param-BRW T-Parameter
&Scoped-define FIRST-TABLE-IN-QUERY-Param-BRW T-Parameter


/* Definitions for FRAME DEFAULT-FRAME                                  */
&Scoped-define OPEN-BROWSERS-IN-QUERY-DEFAULT-FRAME ~
    ~{&OPEN-QUERY-OffLine-BRW}~
    ~{&OPEN-QUERY-OLI-BRW}~
    ~{&OPEN-QUERY-Param-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_close LC_DBKPath Btn_LoadOffline OLI-BRW ~
OffLine-BRW Param-BRW RADIO-SET-1 F_Param OK-Btn Cancel-Btn Brw-Btn ~
LC_IniPath Rect_Label LC_Error RECT-4 RECT-5 RECT-6 RECT-7 RECT-8 RECT-9 
&Scoped-Define DISPLAYED-OBJECTS LC_coname LC_DBKPath RADIO-SET-1 F_Param ~
LC_IniPath Rect_Label LC_Error 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 Btn_LoadOffline OLI-BRW OffLine-BRW Param-BRW ~
Btn_Build RADIO-SET-1 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD getDateTime C-Win 
FUNCTION getDateTime RETURNS CHARACTER
  ( INPUT pd_date AS DATE, INPUT pi_time AS INT )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Brw-Btn 
     LABEL "Browse" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_Build 
     LABEL "Build Restore-File" 
     SIZE 23.2 BY 1.14.

DEFINE BUTTON Btn_close 
     IMAGE-UP FILE "icons/close_u.bmp":U
     IMAGE-DOWN FILE "icons/close_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/close_h.bmp":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON Btn_LoadOffline 
     LABEL "..." 
     SIZE 6.2 BY 1
     FONT 10.

DEFINE BUTTON Btn_open 
     LABEL "..." 
     SIZE 6.2 BY 1.14
     FONT 10.

DEFINE BUTTON Btn_save 
     LABEL "Save" 
     SIZE 10.6 BY 1.14.

DEFINE BUTTON Cancel-Btn 
     LABEL "Cancel" 
     SIZE 15 BY 1.14.

DEFINE BUTTON OK-Btn 
     LABEL "OK" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE F_Param AS CHARACTER FORMAT "X(256)":U 
     LABEL "Fill 1" 
     VIEW-AS FILL-IN 
     SIZE 38.8 BY 1
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_coname AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 55.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 6 NO-UNDO.

DEFINE VARIABLE LC_DBKPath AS CHARACTER FORMAT "X(256)":U 
     LABEL "Location" 
     VIEW-AS FILL-IN 
     SIZE 59.8 BY 1
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE LC_Error AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 53.4 BY 1.1
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LC_IniPath AS CHARACTER FORMAT "X(256)":U 
     LABEL "INI Path" 
     VIEW-AS FILL-IN 
     SIZE 49.4 BY 1.1
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE Rect_Label AS CHARACTER FORMAT "X(256)":U INITIAL " Edit Parameters" 
      VIEW-AS TEXT 
     SIZE 19.6 BY .62
     FGCOLOR 4 FONT 6 NO-UNDO.

DEFINE VARIABLE RADIO-SET-1 AS INTEGER INITIAL 1 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Replace Original", 1,
"Other One (Test DB)", 2,
"Create New", 3
     SIZE 25.6 BY 3
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 63 BY 4.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 74.8 BY 15.24.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.6 BY 15.24.

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.6 BY 9.33.

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 69.2 BY 7.67.

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 69.2 BY 1.86.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY OffLine-BRW FOR 
      T-OffLine SCROLLING.

DEFINE QUERY OLI-BRW FOR 
      T-OLI SCROLLING.

DEFINE QUERY Param-BRW FOR 
      T-Parameter SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE OffLine-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS OffLine-BRW C-Win _FREEFORM
  QUERY OffLine-BRW DISPLAY
      T-OffLine.T_Date     FORMAT "99/99/9999" LABEL "Date"
    T-OffLine.T_cTime    FORMAT "x(10)"      LABEL "Time"  
    T-OffLine.T_DAY      FORMAT "x(5)"       LABEL "Day"
    T-OffLine.T_Name     FORMAT "X(50)"      LABEL "Name"
    T-OffLine.T_FileSize /*FORMAT 999999.99*/ FORMAT "->,>>>,>>9.99" LABEL "Size(MB)"  /*STRING (LC_Unit)*/
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 79.6 BY 13.1
         FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .76 EXPANDABLE.

DEFINE BROWSE OLI-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS OLI-BRW C-Win _FREEFORM
  QUERY OLI-BRW DISPLAY
      T-OLI.T_Date  FORMAT "99/99/9999"  LABEL "Date"
    T-OLI.T_cTime FORMAT "x(10)"  LABEL "Time"  
    T-OLI.T_DAY   FORMAT "x(5)"  LABEL "Day"
    T-OLI.T_Name  FORMAT "X(40)" LABEL "Name"
    T-OLI.T_FileSize FORMAT ">,>>>,>>9.99" LABEL "Size(MB)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 72 BY 14.48
         FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .67 EXPANDABLE.

DEFINE BROWSE Param-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Param-BRW C-Win _FREEFORM
  QUERY Param-BRW DISPLAY
      T-Parameter.T_Name  FORMAT "x(20)"  LABEL "Parameter" 
    T-Parameter.T_Value FORMAT "x(100)" LABEL "Value"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 79 BY 6.81
         FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .76 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME DEFAULT-FRAME
     Btn_close AT ROW 1.29 COL 152.4
     LC_coname AT ROW 1.29 COL 51.4 COLON-ALIGNED NO-LABEL
     LC_DBKPath AT ROW 16.71 COL 12.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Btn_LoadOffline AT ROW 16.71 COL 76
     OLI-BRW AT ROW 3.24 COL 87.4
     OffLine-BRW AT ROW 3.29 COL 3.4
     Param-BRW AT ROW 19.19 COL 3.4
     Btn_Build AT ROW 19.1 COL 89.6
     RADIO-SET-1 AT ROW 18.86 COL 124.6 NO-LABEL
     F_Param AT ROW 23 COL 105 COLON-ALIGNED
     OK-Btn AT ROW 24.48 COL 95.4
     Cancel-Btn AT ROW 24.48 COL 113.2
     Brw-Btn AT ROW 24.48 COL 131
     LC_IniPath AT ROW 26.33 COL 10.6 COLON-ALIGNED
     Btn_open AT ROW 26.24 COL 63.6
     Btn_save AT ROW 26.24 COL 72.2
     Rect_Label AT ROW 21.71 COL 88.4 COLON-ALIGNED NO-LABEL
     LC_Error AT ROW 26.57 COL 90.8 COLON-ALIGNED NO-LABEL
     RECT-4 AT ROW 22.05 COL 88
     RECT-5 AT ROW 2.86 COL 85.8
     RECT-6 AT ROW 2.86 COL 1.8
     RECT-7 AT ROW 18.67 COL 1.8
     RECT-8 AT ROW 18.67 COL 85.8
     RECT-9 AT ROW 26.24 COL 85.8
     " Online Incremental BackUp Files" VIEW-AS TEXT
          SIZE 39.4 BY .62 AT ROW 2.48 COL 88.4
          FGCOLOR 4 FONT 6
     " Full BackUp Files" VIEW-AS TEXT
          SIZE 22 BY .62 AT ROW 2.48 COL 4.4
          FGCOLOR 4 FONT 6
     " Parameters" VIEW-AS TEXT
          SIZE 14.6 BY .62 AT ROW 18.29 COL 4.6
          FGCOLOR 4 FONT 6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 160.4 BY 27.29
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Restore"
         HEIGHT             = 27.29
         WIDTH              = 160.4
         MAX-HEIGHT         = 34.33
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 34.33
         VIRTUAL-WIDTH      = 204.8
         MAX-BUTTON         = no
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME DEFAULT-FRAME
   Custom                                                               */
/* BROWSE-TAB OLI-BRW Btn_LoadOffline DEFAULT-FRAME */
/* BROWSE-TAB OffLine-BRW OLI-BRW DEFAULT-FRAME */
/* BROWSE-TAB Param-BRW OffLine-BRW DEFAULT-FRAME */
/* SETTINGS FOR BUTTON Btn_Build IN FRAME DEFAULT-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR BUTTON Btn_LoadOffline IN FRAME DEFAULT-FRAME
   1                                                                    */
/* SETTINGS FOR BUTTON Btn_open IN FRAME DEFAULT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Btn_save IN FRAME DEFAULT-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_coname IN FRAME DEFAULT-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_coname:READ-ONLY IN FRAME DEFAULT-FRAME        = TRUE.

ASSIGN 
       LC_Error:READ-ONLY IN FRAME DEFAULT-FRAME        = TRUE.

ASSIGN 
       LC_IniPath:READ-ONLY IN FRAME DEFAULT-FRAME        = TRUE.

/* SETTINGS FOR BROWSE OffLine-BRW IN FRAME DEFAULT-FRAME
   1                                                                    */
/* SETTINGS FOR BROWSE OLI-BRW IN FRAME DEFAULT-FRAME
   1                                                                    */
/* SETTINGS FOR BROWSE Param-BRW IN FRAME DEFAULT-FRAME
   1                                                                    */
/* SETTINGS FOR RADIO-SET RADIO-SET-1 IN FRAME DEFAULT-FRAME
   1                                                                    */
ASSIGN 
       RECT-4:HIDDEN IN FRAME DEFAULT-FRAME           = TRUE.

IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE OffLine-BRW
/* Query rebuild information for BROWSE OffLine-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-OffLine BY t_date DESC BY t_time DESC.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE OffLine-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE OLI-BRW
/* Query rebuild information for BROWSE OLI-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-OLI .
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE OLI-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Param-BRW
/* Query rebuild information for BROWSE Param-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-Parameter BY T_SEQ.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE Param-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* Restore */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* Restore */
DO:
  /* This event will close the window and terminate the procedure.  */
  /*APPLY "CLOSE":U TO THIS-PROCEDURE.*/
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Brw-Btn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Brw-Btn C-Win
ON CHOOSE OF Brw-Btn IN FRAME DEFAULT-FRAME /* Browse */
DO:                                                     
    DEFINE VARIABLE LC_File      AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LL_PressSave AS LOGICAL    NO-UNDO.

    DEFINE VARIABLE pFolder AS CHARACTER NO-UNDO.
    DEFINE VARIABLE pOK     AS LOGICAL   NO-UNDO.

    DEFINE VARIABLE LC_Filter1 AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_Filter2 AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_DefaultExt AS CHARACTER  NO-UNDO.
    
    IF T-Parameter.T_EnableBRW BEGINS "Folder" THEN DO:
        /*RUN util\GetFolder.p ("Path" ,OUTPUT pFolder , OUTPUT pOK ).     
        IF pOK = TRUE THEN
            F_Param:SCREEN-VALUE = RIGHT-TRIM (pFolder,"\").
        RETURN.*/
        RUN lib\getfoldr.p ("Path" ,OUTPUT pFolder). /*, OUTPUT pOK )*/
        IF pFolder = "" THEN
            RETURN NO-APPLY.
        ELSE F_Param:SCREEN-VALUE = RIGHT-TRIM (pFolder,"\").
    END.

    IF T-Parameter.T_EnableBRW BEGINS "File" THEN DO:
        IF NUM-ENTRIES(T-Parameter.T_EnableBRW,"-") > 1 THEN DO:
            ASSIGN LC_DefaultExt = "." + ENTRY(2,T-Parameter.T_EnableBRW,"-")
                   LC_Filter2 = "*" + LC_DefaultExt
                   LC_Filter1 = "Files (" + LC_Filter2 + ")".
        END.
        ELSE DO:
            ASSIGN LC_Filter1 = "Text Documents (*.txt)"
                   LC_Filter2 = "*.txt"
                   LC_DefaultExt = ".txt".                         
        END.
        SYSTEM-DIALOG GET-FILE LC_File 
                             UPDATE LL_PressSave 
                             FILTERS LC_Filter1  LC_Filter2
                             SAVE-AS
                             ASK-OVERWRITE
                             /*INITIAL-DIR "C:\"*/
                             INITIAL-DIR {&PATH_INI}
                             USE-FILENAME
                             DEFAULT-EXTENSION LC_DefaultExt.

        IF LL_PressSave = TRUE THEN
            F_Param:SCREEN-VALUE = LC_File.
        RETURN "".
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Build
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Build C-Win
ON CHOOSE OF Btn_Build IN FRAME DEFAULT-FRAME /* Build Restore-File */
DO:
    DEFINE VARIABLE LC_BatPathW AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_BatPath AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_YesFile AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_NoFile  AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_IniLine  AS CHARACTER  FORMAT "x(150)" NO-UNDO.
    DEFINE VARIABLE LC_ConfigName      AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_DBAdminName     AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_DBName          AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_hostname        AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_LogFile         AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_port            AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_DLCPath         AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_DBPath          AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_DataBase        AS CHARACTER  NO-UNDO.  /*%1*/
    DEFINE VARIABLE LC_WSBroker        AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_ASBroker        AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_DataBaseOff     AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LI_OLI             AS INT        NO-UNDO.
    DEFINE VARIABLE Lc_SelectedTime    AS CHAR       NO-UNDO.
    DEFINE VARIABLE LC_Value AS CHARACTER  NO-UNDO.

    RUN CHECK_DB.
    IF RETURN-VALUE = "ERROR" THEN DO:
        RETURN NO-APPLY.
    END.

    FOR EACH T-Parameter:
        IF NOT AVAILABLE T-Parameter THEN DO:
            MESSAGE "MISSED PARAMETERS!" VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
            RETURN NO-APPLY.
        END.
        ELSE 
        IF (T-parameter.T_Mandatory = "mandatory") AND (T-parameter.T_Value = "" OR SUBSTRING (T-Parameter.T_value,1,2) = "<<") THEN DO:

            MESSAGE "Sorry, you Can't build Batch File." SKIP 
                "Fill the values of the mandatory parameter :" T-Parameter.T_name
                VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
            RETURN NO-APPLY.
        END.
    END.

    IF LL_Save = TRUE THEN DO:
         MESSAGE "you should save the .INI file before building the batch."
                VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
         RETURN NO-APPLY.
    END.

    MESSAGE "Sure you want to build the batch file?"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO 
        TITLE "BUILD?" UPDATE choice AS LOGICAL.
        CASE choice:
             WHEN FALSE THEN /* No */
                 RETURN NO-APPLY.
         END CASE.

    FOR EACH T-Parameter:
        IF SUBSTRING (T-Parameter.T_value,1,2) = "<<" THEN
            ASSIGN LC_Value = "".
        ELSE
            ASSIGN LC_Value = T-Parameter.T_value.

        CASE T-Parameter.T_name:
            WHEN "DLCPath" THEN DO:
                LC_DLCPath = RIGHT-TRIM (LC_Value, "\") + "\".
                LC_DLCPath = LC_DLCPath + "BIN\".
            END.
            WHEN "ConfigName" THEN 
                LC_ConfigName = LC_Value.
            WHEN "DBAdminName" THEN
                LC_DBAdminName = LC_Value.
            WHEN "hostname" THEN
                LC_hostname = LC_Value.
            WHEN "LogFile" THEN
                LC_LogFile = LC_Value.
            WHEN "port" THEN
                LC_port = LC_Value.
            WHEN "dbpath" THEN
                LC_DBPath = RIGHT-TRIM (LC_Value, "\") + "\".
            WHEN "SaveBatchFile" THEN
                LC_BatPathW = LC_Value.
            WHEN "DBName" THEN
                LC_DBName = LC_Value.
            WHEN "WSBroker" THEN
                LC_WSBroker = LC_Value.
            WHEN "ASBroker" THEN
                LC_ASBroker = LC_Value.
            WHEN "DataBaseOff" THEN
                LC_DataBaseOff = LC_Value.
        END CASE.
    END.
    IF INDEX(LC_BatPathw,".bat") = 0 THEN DO:
        MESSAGE "Wrong batch file name!!" SKIP "Extension differ from .bat" VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
        RETURN NO-APPLY.
    END.
    LC_DBK_Path = RIGHT-TRIM (LC_DBK_Path, "\") + "\".
    LC_DataBase = LC_DBK_Path + T-OffLine.T_Name.
    LC_BatPath = TRIM (LC_BatPathw,ENTRY(NUM-ENTRIES(LC_BatPathw, "\"),LC_BatPathw,"\")).

    RUN Valid_Path (INPUT LC_BatPath).
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE LC_BatPath SKIP (1) "is an invalid path" VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
        RETURN NO-APPLY.
    END.
    /*create the file no.txt*/
    LC_NoFile = LC_BatPath + "no.txt".
    IF SEARCH(LC_noFile) = ? THEN DO:
        OUTPUT STREAM R-RestoreW TO VALUE(LC_noFile).
        PUT  STREAM R-RestoreW "n" FORMAT "x(1)" SKIP.
        OUTPUT STREAM R-RestoreW CLOSE.
    END.
    /*create the file yes.txt*/
    LC_YesFile = LC_BatPath + "yes.txt".
    IF SEARCH(LC_YesFile) = ? THEN DO:
        OUTPUT STREAM R-RestoreW TO VALUE(LC_YesFile).
        PUT  STREAM R-RestoreW "y" FORMAT "x(1)" SKIP.
        OUTPUT STREAM R-RestoreW CLOSE.
    END.

    OUTPUT STREAM R-RestoreW TO VALUE(LC_BatPathw + "x").
    IF (INTEGER (Radio-set-1:SCREEN-VALUE) = 1) OR (INTEGER (Radio-set-1:SCREEN-VALUE) = 2) THEN DO:

        PUT  STREAM R-RestoreW "@echo off" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO AUTOMATED OFF-LINE RESTORE SCRIPT FOR " + LC_DBName + " DATABASE >" + LC_LogFile  FORMAT "x(200)" SKIP . 
        PUT  STREAM R-RestoreW "ECHO (c) 2000-2007, Data Quest sal. All rights reserved.>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO SCRIPT GENERATED ON: " + STRING(TODAY,"99/99/9999") + ">>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO SCRIPT  EXECUTED ON: %date%   AT: %time%>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        IF LC_DataBaseOff <> "yes" THEN DO:
            RUN build_broker("WS",LC_WSBroker,LC_DLCPath,LC_LogFile,"stop").
            RUN build_broker("AS",LC_ASBroker,LC_DLCPath,LC_LogFile,"stop").
            PUT  STREAM R-RestoreW "ECHO [ ---- UNCONDITIONAL DATABASE SHUTDOWN ---->>" + LC_LogFile  FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW "CALL   " + CHR(34) + LC_DLCPath + "dbman" + CHR(34) + " -host " + LC_hostname + " -port " + LC_port + " -database " + LC_DBAdminName + " -config " + LC_ConfigName + " -stop>>" + LC_LogFile  FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW "ECHO ]>>" + LC_LogFile  FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW "set ctr=0" FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW ":checkbusy" FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW CHR(34) + LC_DLCPath + "_proutil" + CHR(34) + " " + LC_DBPath + LC_DBName + " -C busy>NUL" FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW " if " + CHR(34) + "%errorlevel%" + CHR(34) + "==" + CHR(34) + "0" + CHR(34) + " goto isdown" FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW " set /a Value=%ctr%" FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW " set /a value+=1" FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW " set ctr=%value$" FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW " if %ctr%==" + CHR(34) + "60" + CHR(34) + " goto enough" FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW " goto checkbusy" FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW ":enough" FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW "ECHO %ctr% Attempts were made and DB is STILL BUSY!>>" + LC_LogFile  FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW "if " + CHR(34) + "%errorlevel%" + CHR(34) + "==" + CHR(34) + "64" + CHR(34) + " goto starting" FORMAT "x(200)" SKIP.
            PUT  STREAM R-RestoreW "if " + CHR(34) + "%errorlevel%" + CHR(34) + "==" + CHR(34) + "6" + CHR(34) + " goto online" FORMAT "x(200)" SKIP.
        END.

        PUT  STREAM R-RestoreW ":isdown" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO [ ---- DATABASE IS DOWN ---- %date% - %time%]>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "set ctr=" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO [ ---- RESTORE PROGRESS DB USING PROREST ---- %date% - %time%>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        /*offline*/
        PUT STREAM R-RestoreW CHR(34) + LC_DLCPath + "_dbutil" + CHR(34) + " prorest " + LC_DBPath + LC_DBName + " " + LC_DataBase + "<yes.txt>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        /*online Inc*/
        IF (OLI-BRW:NUM-SELECTED-ROWS <> 0) THEN DO:
            Lc_SelectedTime = getDateTime(T-OLI.T_Date,T-OLI.T_Time).
            LI_OLI = 0.
            FIND LAST T-OLI.
            REPEAT:
                IF (NOT AVAILABLE T-OLI) OR (Lc_SelectedTime < getDateTime(T-OLI.T_Date,T-OLI.T_Time))  THEN
                   LEAVE.
                ELSE DO:
                   PUT  STREAM R-RestoreW "ECHO   .>>" + LC_LogFile  FORMAT "x(200)" SKIP.
                   PUT  STREAM R-RestoreW "ECHO   ---- RESTORE PROGRESS DB USING PROREST OLI ---- %date% - %time%>>" + LC_LogFile  FORMAT "x(200)" SKIP.
                   LC_DataBase = LC_DBK_Path + T-OLI.T_Name.
                   PUT STREAM R-RestoreW CHR(34) + LC_DLCPath + "_dbutil" + CHR(34) + " prorest " + LC_DBPath + LC_DBName + " " + LC_DataBase + "<no.txt>>" + LC_LogFile  FORMAT "x(200)" SKIP.
                   LI_OLI = LI_OLI + 1.
                   PUT STREAM R-RestoreW " if " + CHR(34) + "%errorlevel%" + CHR(34) + "==" + CHR(34) + "0" + CHR(34) + " goto donext" + STRING(LI_OLI) FORMAT "x(200)" SKIP.
                   PUT STREAM R-RestoreW "goto olierror" FORMAT "x(200)" SKIP.
                   PUT STREAM R-RestoreW ":donext" + STRING(LI_OLI) FORMAT "x(200)" SKIP.

                   FIND PREV T-OLI NO-ERROR.
               END.
            END.   
        END.
        PUT  STREAM R-RestoreW "ECHO   .>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO   ---- RESTORE DONE ---- %date% - %time%]>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW ":restart-db" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO [ ---- RESTARTING THE DATABASE ---- %date% - %time%>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "CALL   " + CHR(34) + LC_DLCPath + "dbman" + CHR(34) + " -host " + LC_hostname + " -port " + LC_port + " -database " + LC_DBAdminName + " -config " + LC_ConfigName + " -start>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO ]>>" + LC_LogFile  FORMAT "x(200)" SKIP.

        RUN build_broker("WS",LC_WSBroker,LC_DLCPath,LC_LogFile,"Start").
        RUN build_broker("AS",LC_ASBroker,LC_DLCPath,LC_LogFile,"Start").

        PUT  STREAM R-RestoreW "goto end" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW ":starting" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO .>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO ************************>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO * DATABASE IS STARTING *>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO ************************>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "goto end" FORMAT "x(200)" SKIP.

        PUT  STREAM R-RestoreW ":olierror" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO .>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO ***************************>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO * OLI restore error" + CHR(34) + "%errorlevel%" + CHR(34) +  "*>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO ***************************>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "goto end" FORMAT "x(200)" SKIP.

        PUT  STREAM R-RestoreW ":online" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO .>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO ********************>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO * DATABASE IS BUSY *>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO ********************>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW ":end" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO [ AUTOMATED RESTORE ENDED ON: %date% AT: %time% ]>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO .>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "goto exit" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW ":syntax" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "@echo on" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "echo " + CHR (34) + "Syntax Usage: Restoring " + ENTRY (1, ENTRY (NUM-ENTRIES(LC_BatPathW, "\") ,LC_BatPathW,"\") ,".") + CHR(34) FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "@echo off" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "goto exit" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW ":exit" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "set Value=" FORMAT "x(200)" SKIP.
    END.
    ELSE
    IF INTEGER (Radio-set-1:SCREEN-VALUE) = 3 THEN DO:

        PUT  STREAM R-RestoreW "@echo off" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO AUTOMATED OFF-LINE RESTORE SCRIPT FOR " + LC_DBName + " DATABASE >" + LC_LogFile  FORMAT "x(200)" SKIP .
        PUT  STREAM R-RestoreW "ECHO (c) 2000-2007, Data Quest sal. All rights reserved.>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO SCRIPT GENERATED ON: " + STRING(TODAY) + ">>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO SCRIPT  EXECUTED ON: %date%   AT: %time%>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW ":isdown" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO [ ---- DATABASE IS DOWN ---- %date% - %time%]>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "set ctr=" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO [ ---- RESTORE PROGRESS DB USING PROREST ---- %date% - %time%>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        /*offline*/
        PUT STREAM R-RestoreW CHR(34) + LC_DLCPath + "_dbutil" + CHR(34) + " prorest " + LC_DBPath + LC_DBName + " " + LC_DataBase + "<yes.txt>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        /*online Inc*/
        IF (OLI-BRW:NUM-SELECTED-ROWS <> 0) THEN DO:
            Lc_SelectedTime = getDateTime(T-OLI.T_Date,T-OLI.T_Time).
            FIND LAST T-OLI.
            REPEAT:
                IF (NOT AVAILABLE T-OLI) OR (Lc_SelectedTime < getDateTime(T-OLI.T_Date,T-OLI.T_Time))  THEN
                   LEAVE.
               ELSE DO:
                   LC_DataBase = LC_DBK_Path + T-OLI.T_Name.
                   PUT STREAM R-RestoreW CHR(34) + LC_DLCPath + "_dbutil" + CHR(34) + " prorest " + LC_DBPath  + LC_DBName + " " + LC_DataBase + "<yes.txt>>" + LC_LogFile  FORMAT "x(200)" SKIP.
                   FIND PREV T-OLI NO-ERROR.
               END.
            END.   
        END.
        PUT  STREAM R-RestoreW "ECHO   .>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO   ---- RESTORE DONE ---- %date% - %time%]>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        
        PUT  STREAM R-RestoreW ":end" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO [ AUTOMATED RESTORE ENDED ON: %date% AT: %time% ]>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "ECHO .>>" + LC_LogFile  FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "goto exit" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW ":syntax" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "@echo on" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "echo " + CHR (34) + "Syntax Usage: Restoring " + ENTRY (1, ENTRY (NUM-ENTRIES(LC_BatPathW, "\")  ,LC_BatPathW,"\") ,".") FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "@echo off" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "goto exit" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW ":exit" FORMAT "x(200)" SKIP.
        PUT  STREAM R-RestoreW "set Value=" FORMAT "x(200)" SKIP.
    END.
    OUTPUT STREAM R-RestoreW CLOSE.
    /*ST File*/
    IF /*(INTEGER (Radio-set-1:SCREEN-VALUE) = 2) OR*/ (INTEGER (Radio-set-1:SCREEN-VALUE) = 3) THEN DO:
        RUN Create_StFile(LC_BatPath,LC_DBPath).
        IF RETURN-VALUE <> "" THEN
            MESSAGE "Creating the ST file failed." VIEW-AS ALERT-BOX WARNING TITLE "WARNING".
    END.
    /*End ST File*/
  
    IF INTEGER (Radio-set-1:SCREEN-VALUE) = 3 THEN
        MESSAGE "         **BUILDING BATCH FINISHED**" SKIP(1)
                /*"Check the batch file under the Path:" SKIP LC_BatPathw SKIP*/
                "You can get the batch file under the path: " SKIP LC_BatPathW + "x" SKIP(1)
                "Before running the batch file:" SKIP 
                " 1- Rename it with extention: .bat" SKIP 
                " 2- Copy the ST file created in the same path to the DataBase path: " SKIP
                "     " + LC_DBPath SKIP
                " 3- Be sure that the two files:" CHR(34) "yes.txt" CHR(34) " and " CHR(34) "no.txt" CHR(34) SKIP 
                "     are located under the same path with the batch file." SKIP
                VIEW-AS ALERT-BOX INFORMATION TITLE "FINISHED".
    ELSE 
        MESSAGE "         *BUILDING BATCH FINISHED*" SKIP(1)
                "You can get the batch file under the path: " SKIP LC_BatPathW + "x" SKIP(1)
                "To run the batch rename it with extention: .bat" SKIP
                "NOTE: Before running, be sure that the two files:" CHR(34) "yes.txt" CHR(34) " and " CHR(34) "no.txt" CHR(34) SKIP 
                "           are located under the same path with the batch file." SKIP
                VIEW-AS ALERT-BOX INFORMATION TITLE "FINISHED".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_close C-Win
ON CHOOSE OF Btn_close IN FRAME DEFAULT-FRAME /* Close */
DO:
    DEFINE VARIABLE LC_msg AS CHARACTER  NO-UNDO.
    IF LL_Save = TRUE THEN DO:

        MESSAGE "You didn't save the INI file." SKIP "Sure you want to close?"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO 
        TITLE "Exit?" UPDATE choice AS LOGICAL.
        CASE choice:
             WHEN TRUE THEN /* Yes */
                 APPLY "CLOSE":U TO THIS-PROCEDURE.
             WHEN FALSE THEN /* No */
                 RETURN NO-APPLY.
         END CASE.
    END.
    ELSE DO:
        MESSAGE "Sure you want to close?"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO 
            TITLE "Exit?" UPDATE choice1 AS LOGICAL.
        CASE choice1:
            WHEN TRUE THEN /* Yes */
                APPLY "CLOSE":U TO THIS-PROCEDURE.
            WHEN FALSE THEN /* No */
                RETURN NO-APPLY.

        END CASE.

    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_LoadOffline
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_LoadOffline C-Win
ON CHOOSE OF Btn_LoadOffline IN FRAME DEFAULT-FRAME /* ... */
DO:
    DEFINE VARIABLE pFolder AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE pOK AS LOGICAL    NO-UNDO.

    /*RUN util\GetFolder.p ("Path for Databases" ,OUTPUT pFolder , OUTPUT pOK ).*/ /*lib\getfolder.p
    
    IF pOK = TRUE THEN
        LC_DBK_Path = pFolder.
    ELSE
        RETURN NO-APPLY.*/

    RUN lib\getfoldr.p ("Path for Databases" ,OUTPUT pFolder). /*, OUTPUT pOK )*/
    IF pFolder = "" THEN
        RETURN NO-APPLY.
    LC_DBK_Path = pFolder.
    ASSIGN Btn_build:SENSITIVE   = NO.

    RUN LOAD_DBK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_open
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_open C-Win
ON CHOOSE OF Btn_open IN FRAME DEFAULT-FRAME /* ... */
DO:
    DEFINE VARIABLE LL_OkPressed AS LOGICAL  NO-UNDO.
    
    SYSTEM-DIALOG GET-FILE LC_IniFile
    UPDATE LL_OkPressed 
    INITIAL-DIR {&PATH_INI}
    FILTERS "INI Files (*.ini)"  "*.ini".
                  
    IF LL_OkPressed = FALSE THEN
        RETURN NO-APPLY.
    ELSE DO:
        IF INTEGER(Radio-Set-1:SCREEN-VALUE) = 2 THEN
            ASSIGN LC_DefaultTest = LC_IniFile.
        ELSE IF INTEGER(Radio-Set-1:SCREEN-VALUE) = 3 THEN
            ASSIGN LC_DefaultNew = LC_IniFile.

        RUN LOAD_INI.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_save C-Win
ON CHOOSE OF Btn_save IN FRAME DEFAULT-FRAME /* Save */
DO:
    DEFINE VARIABLE LL_SavePressed AS LOGICAL    NO-UNDO.
    DEFINE VARIABLE LC_IniLine     AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_FileName    AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_Value       AS CHARACTER  NO-UNDO.
    
    FOR EACH T-Parameter:
        IF T-Parameter.T_value = "" OR (SUBSTRING (T-Parameter.T_value,1,2) = "<<") THEN DO:
            MESSAGE "one or more parameter has null value" VIEW-AS ALERT-BOX WARNING TITLE "WARNING".
            LEAVE.
        END.
    END.
    SYSTEM-DIALOG GET-FILE LC_IniFile 
    UPDATE LL_SavePressed 
    FILTERS "INI Files (*.ini)"  "*.ini"
    SAVE-AS
    ASK-OVERWRITE
    INITIAL-DIR LC_IniFile
    USE-FILENAME
    DEFAULT-EXTENSION ".ini".

    IF LL_SavePressed = TRUE THEN DO:

        ASSIGN LC_FileName = ENTRY (NUM-ENTRIES(LC_IniFile,"\"),LC_IniFile,"\") .
    
        IF LC_FileName = "Restore.ini" THEN DO:
            MESSAGE "You can not save the file with name: Restore.ini" SKIP (1) VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
            RETURN NO-APPLY.
        END.
        IF (INTEGER(Radio-Set-1:SCREEN-VALUE) <> 1 ) AND LC_FileName = "Restore-" + GC_CoDir + ".INI" THEN DO:
            MESSAGE "You can not save the file with name: Restore-" + GC_CoDir + ".INI for a new or test DB" SKIP (1) VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
            RETURN NO-APPLY.
        END.
        ASSIGN LC_IniPath:SCREEN-VALUE = LC_IniFile.

        IF INTEGER(Radio-Set-1:SCREEN-VALUE) = 2 THEN
            ASSIGN LC_DefaultTest = LC_IniFile.
        ELSE IF INTEGER(Radio-Set-1:SCREEN-VALUE) = 3 THEN
            ASSIGN LC_DefaultNew = LC_IniFile.

        OUTPUT STREAM R-streamIni TO VALUE(LC_IniFile).
        FOR EACH T-Parameter BY T_SEQ:
            /*MESSAGE  "1: " T-Parameter.T_name T-Parameter.T_value.*/
            IF SUBSTRING (T-Parameter.T_value,1,2) = "<<" THEN
                ASSIGN LC_Value = "".
            ELSE
                ASSIGN LC_Value = T-Parameter.T_value.

            /*MESSAGE "2: " T-Parameter.T_name T-Parameter.T_value.*/
            ASSIGN LC_IniLine = T-Parameter.T_name + " | " + STRING (T-Parameter.T_EnableBRW) + " | " + LC_Value + " | " + T-Parameter.T_original + " | " + T-Parameter.T_Mandatory + " | " + T-Parameter.T_HelpValue.
                /*MESSAGE  "3: " LC_IniLine.*/
            PUT STREAM R-streamIni  LC_IniLine FORMAT "x(150)" SKIP.
        END.
        PUT STREAM R-streamIni  ";" FORMAT "x(150)" SKIP.
        OUTPUT STREAM R-streamIni CLOSE.

        ASSIGN Btn_save:SENSITIVE = FALSE
           LL_Save = FALSE.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Cancel-Btn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Cancel-Btn C-Win
ON CHOOSE OF Cancel-Btn IN FRAME DEFAULT-FRAME /* Cancel */
DO:
    ASSIGN rect-4:VISIBLE  = FALSE
           F_Param:VISIBLE = FALSE
           Brw-Btn:VISIBLE = FALSE
           OK-Btn:VISIBLE  = FALSE
           Cancel-Btn:VISIBLE = FALSE
           RECT_label:VISIBLE = FALSE
           LC_Error:VISIBLE   = TRUE
           Radio-Set-1:SENSITIVE = YES.
    /*Radio-Set-1:VISIBLE = FALSE.*/

    IF AVAILABLE T-OffLine THEN
        ASSIGN Btn_build:SENSITIVE   = YES.
               

    ASSIGN Btn_loadOffline:SENSITIVE = YES
           Offline-BRW:SENSITIVE     = YES
           OLI-BRW:SENSITIVE    = YES
           Param-BRW:SENSITIVE  = YES
           RECT_label:SENSITIVE = YES
           /*LC_IniPath:SENSITIVE = YES
           Btn_Open:SENSITIVE    = YES*/
           LC_DBKPath:SENSITIVE  = YES
           Btn_save:SENSITIVE    = LL_Save.

    IF INTEGER(Radio-Set-1:SCREEN-VALUE) <> 1 THEN
        ASSIGN Btn_Open:SENSITIVE   = TRUE
               /*LC_IniPath:SENSITIVE = TRUE*/ .
    ELSE
        ASSIGN Btn_Open:SENSITIVE   = FALSE
               /*LC_IniPath:SENSITIVE = FALSE*/ .
    APPLY "ENTRY" TO PARAM-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_DBKPath
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_DBKPath C-Win
ON LEAVE OF LC_DBKPath IN FRAME DEFAULT-FRAME /* Location */
DO:
    ASSIGN Btn_build:SENSITIVE   = NO.
    IF LC_DBKPath:SCREEN-VALUE <> "" THEN DO:
        
        LC_DBK_Path = LC_DBKPath:SCREEN-VALUE.
        RUN Valid_Path (INPUT LC_DBK_Path).
        IF RETURN-VALUE <> "" THEN DO:
            MESSAGE LC_DBK_Path SKIP (1) "is an invalid path" VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
            RETURN NO-APPLY.
        END.
    
        RUN LOAD_dbk.

    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_IniPath
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_IniPath C-Win
ON LEAVE OF LC_IniPath IN FRAME DEFAULT-FRAME /* INI Path */
DO:
    /*IF LC_IniPath:SCREEN-VALUE <> "" THEN DO:

        IF SEARCH(LC_IniPath:SCREEN-VALUE) = ? THEN DO:
            MESSAGE "The File was not found"
                    VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
            RETURN NO-APPLY.
        END.
        LC_IniFile = LC_IniPath:SCREEN-VALUE.
        RUN LOAD_INI.
    END.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME OffLine-BRW
&Scoped-define SELF-NAME OffLine-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL OffLine-BRW C-Win
ON ENTRY OF OffLine-BRW IN FRAME DEFAULT-FRAME
DO:
    OLI-BRW:DESELECT-SELECTED-ROW (1) NO-ERROR.
    Lc_Selected = "".
    OLI-BRW:REFRESH() NO-ERROR.                         
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL OffLine-BRW C-Win
ON ROW-DISPLAY OF OffLine-BRW IN FRAME DEFAULT-FRAME
DO:
  /*  IF AVAILABLE T-OffLine THEN
      Radio-Set-1:SENSITIVE = TRUE.*/
    IF AVAILABLE T-OffLine THEN Btn_Build:SENSITIVE = TRUE.
                           ELSE Btn_Build:SENSITIVE = FALSE.
    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL OffLine-BRW C-Win
ON VALUE-CHANGED OF OffLine-BRW IN FRAME DEFAULT-FRAME
DO:
    DEFINE VARIABLE LD_FromDate AS DATE     NO-UNDO.
    DEFINE VARIABLE LD_ToDate   AS DATE     NO-UNDO.
    DEFINE VARIABLE LI_FromTime AS INTEGER  NO-UNDO.
    DEFINE VARIABLE LI_ToTime   AS INTEGER  NO-UNDO.
    DEF BUFFER bT-OffLine FOR T-OffLine.

    FOR EACH T-OLI:
        DELETE T-OLI.
    END.

    ASSIGN LD_FromDate = T-OffLine.T_Date
           LI_FromTime = T-OffLine.T_Time.
    
    FOR EACH bT-OffLine WHERE bT-OffLine.T_Date >= T-OffLine.T_Date NO-LOCK:
        IF getDateTime(bT-OffLine.T_Date,bT-OffLine.T_Time) > getDateTime(T-OffLine.T_Date,T-OffLine.T_Time) THEN LEAVE.
    END.

    IF AVAILABLE bT-OffLine THEN
        ASSIGN LD_ToDate = bT-OffLine.T_Date
               LI_ToTime = bT-OffLine.T_Time.
    ELSE
        ASSIGN LD_ToDate = TODAY
               LI_ToTime = int(replace(string(TIME,"hh:mm:ss"),":","")).

    FOR EACH T-AllOLI WHERE T-AllOLI.T_Date >= LD_FromDate 
                        AND T-AllOLI.T_Date <= LD_ToDate NO-LOCK:
        IF getDateTime(T-AllOLI.T_Date,T-AllOLI.T_Time) < getDateTime(LD_FromDate,LI_FromTime) THEN NEXT.
        IF getDateTime(T-AllOLI.T_Date,T-AllOLI.T_Time) >= getDateTime(LD_ToDate,LI_ToTime)    THEN NEXT.
        CREATE T-OLI.
        ASSIGN T-OLI.T_Name  = T-AllOLI.T_Name
               T-OLI.T_Date  = T-AllOLI.T_Date
               T-OLI.T_Time  = T-AllOLI.T_Time
               T-OLI.T_cTime = T-AllOLI.T_cTime
               T-OLI.T_Day   = T-AllOLI.T_Day
               T-OLI.T_FileSize = T-AllOLI.T_FileSize.
    END.
    {&OPEN-QUERY-OLI-BRW}
    OLI-BRW:DESELECT-SELECTED-ROW (1) NO-ERROR.
    OLI-BRW:REFRESH() NO-ERROR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME OK-Btn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL OK-Btn C-Win
ON CHOOSE OF OK-Btn IN FRAME DEFAULT-FRAME /* OK */
DO:   
    DEFINE VARIABLE LC_IniLine AS CHARACTER  FORMAT "x(150)" NO-UNDO.

    /*IF T-Parameter.T_EnableBRW BEGINS "Folder" THEN DO:
        RUN Valid_Path (INPUT F_Param:SCREEN-VALUE).
        IF RETURN-VALUE <> "" THEN DO:
            MESSAGE F_Param:SCREEN-VALUE SKIP (1) "is an invalid path" VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
            RETURN NO-APPLY.
        END.
    END.*/

    IF T-Parameter.T_value <> F_Param:SCREEN-VALUE THEN DO:

        FIND CURRENT T-Parameter EXCLUSIVE-LOCK.

        /*ASSIGN T-Parameter.T_value = TRIM (F_Param:SCREEN-VALUE ,"") .*/
    
        /*IF T-Parameter.T_name = "DLCPath" OR T-Parameter.T_name = "dbpath" THEN DO:*/
        /*ASSIGN T-Parameter.T_value  = RIGHT-TRIM(TRIM (T-Parameter.T_value ,""),"\").*/
        ASSIGN T-Parameter.T_value  = RIGHT-TRIM(TRIM (F_Param:SCREEN-VALUE ,""),"\").
        ASSIGN Param-BRW:TOOLTIP = T-Parameter.T_Value.
        /*END.*/
        LL_Save = TRUE.

    END.

    Param-BRW:REFRESH() NO-ERROR.
    
    ASSIGN rect-4:VISIBLE   = FALSE
           F_Param:VISIBLE  = FALSE
           Brw-Btn:VISIBLE  = FALSE
           OK-Btn:VISIBLE   = FALSE
           Cancel-Btn:VISIBLE  = FALSE
           RECT_label:VISIBLE  = FALSE
           LC_Error:VISIBLE    = TRUE
           Radio-Set-1:SENSITIVE     = YES.
    /*Radio-Set-1:VISIBLE     = FALSE.*/

    IF AVAILABLE T-OffLine THEN
        ASSIGN Btn_build:SENSITIVE   = YES.

    ASSIGN Btn_loadOffline:SENSITIVE = YES
           Offline-BRW:SENSITIVE     = YES
           OLI-BRW:SENSITIVE         = YES
           Param-BRW:SENSITIVE       = YES
           RECT_label:SENSITIVE      = YES
           /*LC_IniPath:SENSITIVE = YES
           Btn_Open:SENSITIVE   = YES*/
           LC_DBKPath:SENSITIVE = YES.

    IF LL_Save = TRUE THEN
        Btn_save:SENSITIVE   = YES.

    IF INTEGER(Radio-Set-1:SCREEN-VALUE) <> 1 THEN
        ASSIGN Btn_Open:SENSITIVE   = TRUE
               /*LC_IniPath:SENSITIVE = TRUE*/ .
    ELSE
        ASSIGN Btn_Open:SENSITIVE   = FALSE
               /*LC_IniPath:SENSITIVE = FALSE*/ .

    LC_Error:SCREEN-VALUE = "".
    FOR EACH T-Parameter NO-LOCK:
        IF (T-Parameter.T_value = "" OR SUBSTRING(TRIM(T-Parameter.T_value),1,2) = "<<") AND (T-parameter.T_Mandatory = "mandatory" ) THEN
            LC_Error:SCREEN-VALUE = " ERROR!!! NULL value for mandatory Parameter(s)".
    END.
    APPLY "ENTRY" TO  Param-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME OLI-BRW
&Scoped-define SELF-NAME OLI-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL OLI-BRW C-Win
ON ROW-DISPLAY OF OLI-BRW IN FRAME DEFAULT-FRAME
DO:
    /*IF AVAILABLE T-OffLine THEN Btn_Build:SENSITIVE = TRUE.
                       ELSE Btn_Build:SENSITIVE = FALSE.*/

    IF getDateTime(T-OLI.T_Date,T-OLI.T_Time) < LC_Selected THEN DO:
       ASSIGN T-OLI.T_cTime:BGCOLOR IN BROWSE OLI-BRW = 14
              T-OLI.T_Date:BGCOLOR  IN BROWSE OLI-BRW = 14
              T-OLI.T_day:BGCOLOR   IN BROWSE OLI-BRW = 14
              T-OLI.T_Name:BGCOLOR  IN BROWSE OLI-BRW = 14
              T-OLI.T_FileSize:BGCOLOR  IN BROWSE OLI-BRW = 14.

              /*T-OLI.T_cTime:FGCOLOR IN BROWSE OLI-BRW = 15
              T-OLI.T_Date:FGCOLOR  IN BROWSE OLI-BRW = 15
              T-OLI.T_day:FGCOLOR   IN BROWSE OLI-BRW = 15
              T-OLI.T_Name:FGCOLOR  IN BROWSE OLI-BRW = 15.*/
    END.
    /*ELSE DO:
        ASSIGN T-OLI.T_cTime:BGCOLOR IN BROWSE OLI-BRW = 15
               T-OLI.T_Date:BGCOLOR  IN BROWSE OLI-BRW = 15
               T-OLI.T_day:BGCOLOR   IN BROWSE OLI-BRW = 15
               T-OLI.T_Name:BGCOLOR  IN BROWSE OLI-BRW = 15.
    END.*/
END.

/*T-Parameter.T_name:FGCOLOR = 15*/

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL OLI-BRW C-Win
ON VALUE-CHANGED OF OLI-BRW IN FRAME DEFAULT-FRAME
DO:
    
    DEFINE VARIABLE LR_RecId AS RECID      NO-UNDO.

    
    LR_RecId = RECID (T-OLI).
    Lc_Selected = getDateTime(T-OLI.T_Date,T-OLI.T_Time).
    OLI-BRW:REFRESH() NO-ERROR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Param-BRW
&Scoped-define SELF-NAME Param-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Param-BRW C-Win
ON MOUSE-SELECT-DBLCLICK OF Param-BRW IN FRAME DEFAULT-FRAME
DO:
    IF Param-Brw:NUM-ITERATIONS > 0 THEN DO:

        IF T-Parameter.T_Locked = TRUE THEN
            RETURN NO-APPLY.

        ASSIGN Btn_loadOffline:SENSITIVE = NO
               Btn_build:SENSITIVE   = NO
               Offline-BRW:SENSITIVE = NO
               OLI-BRW:SENSITIVE     = NO
               Param-BRW:SENSITIVE   = NO
               RECT_label:SENSITIVE  = NO
               Radio-Set-1:SENSITIVE = NO
               /*LC_IniPath:SENSITIVE = NO.*/
               Btn_Open:SENSITIVE = NO
               Btn_save:SENSITIVE = NO
               LC_DBKPath:SENSITIVE = NO.
    
        ASSIGN F_Param:LABEL        = T-Parameter.T_name
               F_Param:SCREEN-VALUE = T-Parameter.T_Value.
    
        ASSIGN LC_Error:VISIBLE   = FALSE
               rect-4:VISIBLE     = TRUE
               F_Param:VISIBLE    = TRUE
               Cancel-Btn:VISIBLE = TRUE
               OK-Btn:VISIBLE     = TRUE
               RECT_label:VISIBLE = TRUE.
        /*Radio-Set-1:VISIBLE  = TRUE.*/

        APPLY "ENTRY" TO F_Param.
       /* MESSAGE "T-Parameter.T_EnableBRW" T-Parameter.T_EnableBRW LENGTH(T-Parameter.T_EnableBRW).*/
        Brw-Btn:VISIBLE = (T-Parameter.T_EnableBRW <> "").
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Param-BRW C-Win
ON ROW-DISPLAY OF Param-BRW IN FRAME DEFAULT-FRAME
DO:
    IF (T-Parameter.T_locked = NO AND (T-Parameter.T_Value = "" OR SUBSTRING (T-Parameter.T_value,1,2) = "<<") AND (T-parameter.T_Mandatory = "mandatory")) THEN
        ASSIGN T-Parameter.T_Name:BGCOLOR   IN BROWSE Param-BRW = 12
               T-Parameter.T_Value:BGCOLOR  IN BROWSE Param-BRW = 12
               T-Parameter.T_name:FGCOLOR = 15.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Param-BRW C-Win
ON VALUE-CHANGED OF Param-BRW IN FRAME DEFAULT-FRAME
DO:
    IF AVAILABLE T-Parameter THEN
        ASSIGN Param-BRW:TOOLTIP = T-Parameter.T_Value.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RADIO-SET-1
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RADIO-SET-1 C-Win
ON VALUE-CHANGED OF RADIO-SET-1 IN FRAME DEFAULT-FRAME
DO:
    DEFINE VARIABLE LC_Directory AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_AllLine   AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_IniLine   AS CHARACTER  NO-UNDO.

    IF LL_Save = TRUE THEN DO:

        MESSAGE "You didn't save the INI file." SKIP "Sure you want to proceed?"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO 
        TITLE "Exit?" UPDATE choice AS LOGICAL.
        CASE choice:
             WHEN FALSE THEN DO: /* No */
                   ASSIGN RADIO-SET-1:SCREEN-VALUE =  STRING(INTEGER(radio-set-1) ) .
                   ASSIGN {&self-name}.
                   RETURN "".
             END.
         END CASE.
    END.

    ASSIGN {&self-name}.

    IF INTEGER(Radio-Set-1:SCREEN-VALUE) = 1 THEN DO:
        ASSIGN Btn_Open:SENSITIVE  =  FALSE.
        RUN Load_Default_Ini.
    END.

    ELSE IF INTEGER(Radio-Set-1:SCREEN-VALUE) = 2 THEN DO:

        ASSIGN Btn_Open:SENSITIVE  =  TRUE
                          LL_Save  =  FALSE.

        IF LC_DefaultTest <> "" THEN
            ASSIGN LC_IniFile = LC_DefaultTest.
        ELSE
            ASSIGN LC_IniFile  =  {&PATH_INI} + "Restore-Test-" + GC_CODIR + ".INI".
        
        IF SEARCH(LC_IniFile) = ? THEN DO:
            LC_IniFile = {&PATH_INI} + "Restore" + ".INI".
            IF SEARCH(LC_IniFile) = ? THEN DO:
                MESSAGE "The file: " + LC_IniFile + " was not found"
                    VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
                RETURN NO-APPLY.
            END.
            RUN Load_INI.
            
            ASSIGN LC_IniFile = {&PATH_INI} + "Restore-Test-" + GC_CODIR + ".INI".
            LC_IniPath:SCREEN-VALUE = LC_IniFile.
            /*RUN LOAD_AllParameters.
            RUN overwrite_values.*/              
            LL_Save  =  TRUE.
        END.
        ELSE
            RUN LOAD_INI.
        
        Btn_Save:SENSITIVE = LL_Save.
        {&OPEN-QUERY-Param-BRW} 
    END. /*IF INTEGER(Radio-Set-1:SCREEN-VALUE) = 2*/

    ELSE IF INTEGER(Radio-Set-1:SCREEN-VALUE) = 3 THEN DO:

       ASSIGN Btn_Open:SENSITIVE  =  TRUE
                         LL_Save  =  FALSE.

        IF LC_DefaultNew <> "" THEN
            LC_IniFile = LC_DefaultNew.
        ELSE
            LC_IniFile  =  {&PATH_INI} + "Restore-New-" + GC_CODIR + ".INI".
        
        IF SEARCH(LC_IniFile) = ? THEN DO:
    
            LC_IniFile = {&PATH_INI} + "Restore" + ".INI".
            IF SEARCH(LC_IniFile) = ? THEN DO:
                MESSAGE "The file: " + LC_IniFile + " was not found"
                    VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
                RETURN NO-APPLY.
            END.
            RUN Load_INI.
            
            ASSIGN LC_IniFile = {&PATH_INI} + "Restore-New-" + GC_CODIR + ".INI".
            LC_IniPath:SCREEN-VALUE = LC_IniFile.

            /*RUN LOAD_AllParameters.
            RUN overwrite_values.*/

            LL_Save  =  TRUE.
            
        END.
        ELSE DO:
            RUN LOAD_INI.
        END.
        
        Btn_Save:SENSITIVE = LL_Save.
        {&OPEN-QUERY-Param-BRW}
    END.

    FOR EACH T-Parameter NO-LOCK:
        IF (T-parameter.T_Mandatory = "mandatory") AND (T-Parameter.T_value = "" OR SUBSTRING(TRIM(T-Parameter.T_value),1,2) = "<<") THEN 
            LC_Error:SCREEN-VALUE = " ERROR!!! NULL value for mandatory Parameter(s)".
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME OffLine-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
DO:
   /*RUN disable_UI.*/
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
  
  &ENDIF

  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                               ELSE RETURN.
END.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  LL_FirstLoad = TRUE.
  RUN LOAD_Default.
  
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/*MESSAGE GC_coname.*/
LC_coname:SCREEN-VALUE = GC_coname.
ASSIGN LC_coname.

rect-4:VISIBLE     = FALSE.
F_Param:VISIBLE    = FALSE.
Brw-Btn:VISIBLE    = FALSE.
OK-Btn:VISIBLE     = FALSE.
Cancel-Btn:VISIBLE = FALSE.
RECT_label:VISIBLE     = FALSE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE build_broker C-Win 
PROCEDURE build_broker :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_BROKER   AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_BbkrList AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_DLCPath  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_LogFile  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_action   AS CHAR NO-UNDO.

    DEF VAR LI_NB-WBroker AS INT   NO-UNDO. 
    DEF VAR LC_WorkBroker AS CHAR  NO-UNDO.
    DEF VAR LC_Echo       AS CHAR  NO-UNDO.
    DEF VAR LC_brkNAME    AS CHAR  NO-UNDO.
    DEF VAR LC_brkMAN     AS CHAR  NO-UNDO.

    ASSIGN LC_Echo = (IF PC_ACTION = "Start" THEN "RESTARTING" ELSE "STOP").

    CASE PC_BROKER:
        WHEN "WS" THEN ASSIGN LC_brkNAME = "WebSpeed"
                              LC_brkMAN  = "wtbman".
        WHEN "AS" THEN ASSIGN LC_brkNAME = "Appserver"
                              LC_brkMAN  = "asbman".
    END CASE.

    IF PC_BbkrList <> "" THEN DO:
        DO LI_NB-WBroker = 1 TO NUM-ENTRIES(PC_BbkrList,","):
            LC_WorkBroker = ENTRY(LI_NB-WBroker,PC_BbkrList).
            IF LC_WorkBroker <> "" THEN DO:
                PUT  STREAM R-RestoreW "ECHO [ ---- " + LC_Echo + " " + LC_brkNAME + " Broker ---- %date% - %time%>>" + PC_LogFile  FORMAT "x(200)" SKIP.
                PUT  STREAM R-RestoreW "CALL   " + CHR(34) + PC_DLCPath + LC_brkMAN + CHR(34) + " -name " + LC_WorkBroker + " -" + PC_action + ">>" + PC_LogFile  FORMAT "x(200)" SKIP.
                PUT  STREAM R-RestoreW "ECHO ]>>" + PC_LogFile  FORMAT "x(200)" SKIP.
            END.
        END.
    END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Check_DB C-Win 
PROCEDURE Check_DB :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME DEFAULT-FRAME:

    DEFINE VARIABLE LC_RestoreIniFile AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_PARAM_Val AS CHARACTER  NO-UNDO.
    LC_RestoreIniFile = {&PATH_INI} + "Restore-" + GC_CODIR + ".INI".

    IF INTEGER(Radio-Set-1:SCREEN-VALUE) <> 1 THEN DO:
        INPUT STREAM R-Parameters FROM VALUE(LC_RestoreIniFile).
        REPEAT :
            LC_PARAM_Val  = "".
            IMPORT STREAM R-Parameters DELIMITER "^"  LC_PARAM_Val.
    
            IF (SUBSTRING(TRIM(LC_PARAM_Val),1,1) <> ";") AND NUM-ENTRIES(LC_PARAM_Val,"|") = 6 THEN DO:
               
                IF TRIM (ENTRY (4,LC_Param_Val ,"|"),"") = "original" THEN DO:
    
                    FIND FIRST T-Parameter WHERE T-Parameter.T_Name = TRIM (ENTRY (1,LC_Param_Val ,"|"),"") NO-LOCK NO-ERROR.
                    IF AVAILABLE T-Parameter THEN DO:

                        IF TRIM (ENTRY (3,LC_Param_Val ,"|"),"") = T-Parameter.T_Value THEN DO:
                            INPUT STREAM R-Parameters CLOSE.
                            MESSAGE "Parameter: " T-Parameter.T_Name SKIP 
                                    "should have different value than in the file Restore-" + GC_CoDir + ".ini"
                                    VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
                            RETURN "ERROR".
                        END.
                    END.
                    /*ELSE DO:
                        INPUT STREAM R-Parameters CLOSE.
                        RETURN "ERROR".
                    END.*/
                END.
            END.
        END.
        INPUT STREAM R-Parameters CLOSE.
    END.
    RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Create_StFile C-Win 
PROCEDURE Create_StFile :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
 DEF INPUT PARAM LC_BatPath AS CHAR.
 DEF INPUT PARAM LC_DBPath  AS CHAR.

 DEFINE VARIABLE LI_Seq    AS INTEGER    NO-UNDO.
 DEFINE VARIABLE LC_Path   AS CHARACTER NO-UNDO.
 DEFINE VARIABLE LC_StLine AS CHARACTER  FORMAT "x(150)" NO-UNDO.

 FOR EACH T-StFile NO-LOCK:
     DELETE T-StFile.
 END.

/*Treating the st file*/
    LI_Seq = 0.
    DEFINE VARIABLE LC_File_Name AS CHARACTER  NO-UNDO.
    FIND FIRST T-AllParameter WHERE T-AllParameter.T_Name = "DBPath".
    IF AVAILABLE T-AllParameter THEN DO:

        /*Read the DataBase path from the file OfflineBackup-... .INI and search the st file and copy it*/
        IF T-AllParameter.T_Value <> "" THEN DO:

            LC_Path = TRIM(TRIM(T-AllParameter.T_Value,""),"\") + "\".
            INPUT STREAM R-Get_Files FROM OS-DIR (LC_Path)  NO-ATTR-LIST .
            REPEAT:
                ASSIGN LC_File_Name = "".
                IMPORT STREAM R-Get_Files LC_File_Name.

                /*MESSAGE LC_Path LC_File_Name.*/
                IF LC_File_Name = GC_CoDir + ".st" THEN DO:
                    /*MESSAGE "delete: |" + LC_BatPath + "|" + LC_File_Name.*/
                    OS-DELETE VALUE(LC_BatPath + LC_File_Name).
                    IF OS-ERROR <> 0 AND OS-ERROR <> 2 THEN DO:
                        RETURN "ERROR".
                    END.
                    /*MESSAGE "copy from: " LC_Path + LC_File_Name " to: " LC_BatPath.*/
                    OS-COPY VALUE(LC_Path + LC_File_Name) VALUE(LC_BatPath). /*validation for path*/
                    IF OS-ERROR <> 0 THEN DO:
                        RETURN "ERROR".
                    END.
                    LEAVE.
                END.
                ASSIGN LC_File_Name = "".
            END.
            INPUT STREAM R-Get_Files CLOSE.
            /*fill the st file in a temp table*/
            IF LC_File_Name = GC_CoDir + ".st" THEN DO:
                INPUT STREAM R-Parameters FROM VALUE(LC_Path + LC_File_Name).
                REPEAT :
                    LI_Seq = LI_Seq + 1.
                    LC_StLine  = "".
                    IMPORT STREAM R-Parameters DELIMITER "^"  LC_StLine.
                    /*replace*/
                    IF INDEX(LC_StLine,LC_Path) <> 0 THEN
                        LC_StLine = REPLACE(LC_StLine,LC_Path,LC_DBPath).
        
                    CREATE T-StFile.
                    ASSIGN T-StFile.T_Line = LC_StLine
                           T-StFile.T_Seq  = LI_Seq.  
                END.
                INPUT STREAM R-Parameters CLOSE.
                /*edit file*/
                OUTPUT STREAM R-StreamIni TO VALUE(LC_BatPath + LC_File_Name).
                FOR EACH T-StFile BY T_SEQ:
                    PUT STREAM R-streamIni T-StFile.T_Line FORMAT "x(150)" SKIP.
                END.
                OUTPUT STREAM R-StreamIni CLOSE.
            END.
        END.
    END.
    /*End St File*/
    RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win  _DEFAULT-ENABLE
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
  DISPLAY LC_coname LC_DBKPath RADIO-SET-1 F_Param LC_IniPath Rect_Label 
          LC_Error 
      WITH FRAME DEFAULT-FRAME IN WINDOW C-Win.
  ENABLE Btn_close LC_DBKPath Btn_LoadOffline OLI-BRW OffLine-BRW Param-BRW 
         RADIO-SET-1 F_Param OK-Btn Cancel-Btn Brw-Btn LC_IniPath Rect_Label 
         LC_Error RECT-4 RECT-5 RECT-6 RECT-7 RECT-8 RECT-9 
      WITH FRAME DEFAULT-FRAME IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-DEFAULT-FRAME}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Load_AllParameters C-Win 
PROCEDURE Load_AllParameters :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

    FOR EACH T-AllParameter:
        DELETE T-AllParameter.
    END.

    DEFINE VARIABLE LC_Directory AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_AllLine   AS CHARACTER  NO-UNDO.

    LC_Directory = {&PATH_INI} + "OfflineBackup-" + GC_CODIR + ".INI".

    INPUT STREAM R-Parameters FROM VALUE(LC_Directory).
    REPEAT :
        LC_AllLine = "".
        IMPORT STREAM R-Parameters DELIMITER "^"  LC_AllLine .

        IF (SUBSTRING(TRIM(LC_AllLine),1,1) <> ";" AND NUM-ENTRIES(LC_AllLine, "=") = 2 ) THEN DO:
            
            CREATE T-AllParameter.
            ASSIGN T-AllParameter.T_Name   =  TRIM(ENTRY (1,LC_AllLine,"="))
                   T-AllParameter.T_Value  =  TRIM(TRIM(ENTRY (2,LC_AllLine,"=")),CHR(34)).

            IF T-AllParameter.T_Name = "BackupPath" AND LL_FirstLoad = TRUE THEN DO:
                LC_DBK_Path = T-AllParameter.T_Value.
                LL_FirstLoad = FALSE.
            END.
        END.
    END.
    INPUT STREAM R-Parameters CLOSE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Load_DBK C-Win 
PROCEDURE Load_DBK :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    
DO WITH FRAME Default-Frame:

    DEFINE VARIABLE LC_File_Name AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LD_FileSize  AS DECIMAL    NO-UNDO.
    DEFINE VARIABLE LC_Unit  AS CHARACTER    NO-UNDO.
    LC_Unit = "MB".
    LC_DBKPath:SCREEN-VALUE = LC_DBK_Path.
    FOR EACH T-OffLine:
        DELETE T-OffLine.
    END.
    FOR EACH T-AllOLI:
        DELETE T-AllOLI.
    END.
    FOR EACH T-OLI:
        DELETE T-OLI.
    END.

    RUN Valid_Path (INPUT LC_DBK_Path).
    IF RETURN-VALUE <> "" THEN DO:
        MESSAGE LC_DBK_Path SKIP (1) "is an invalid path" VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
        RETURN NO-APPLY.
    END.

    /*MESSAGE LC_DBK_Path.*/
    INPUT STREAM R-Get_Files FROM OS-DIR (LC_DBK_Path)  NO-ATTR-LIST .
    REPEAT:
        LC_File_Name = "".
        IMPORT STREAM R-Get_Files LC_File_Name.

        RUN WinApi\GetFileSize.p(RIGHT-TRIM (LC_DBK_Path, "\") + "\" + LC_File_Name,LC_Unit,OUTPUT LD_FileSize).
    
        IF(NUM-ENTRIES(LC_File_Name,".") >= 2) AND (NUM-ENTRIES(LC_File_Name,"-") >= 3) THEN DO:
            IF (ENTRY(2,LC_File_Name,".") = "DBK") AND (NUM-ENTRIES(LC_File_Name,"-") = 6 OR ENTRY(3,LC_File_Name,"-") = "OLF") THEN DO: /*offline*/
               IF ENTRY(3,LC_File_Name,"-") = "OLF" THEN DO:
                   CREATE T-OffLine.
                   ASSIGN T-OffLine.T_Name = LC_File_Name.
                   ASSIGN T-OffLine.T_Date = DATE(SUBSTRING(ENTRY(4,LC_File_Name,"-"),7,2) + "/" + SUBSTRING(ENTRY(4,LC_File_Name,"-"),5,2) + "/" + SUBSTRING(ENTRY(4,LC_File_Name,"-"),1,4)).
                   ASSIGN T-OffLine.T_cTime = ENTRY(5,ENTRY(1,LC_File_Name,"."),"-")
                          T-OffLine.T_Time  = INT(T-OffLine.T_cTime)
                          T-OffLine.T_cTime = SUBSTR(T-OffLine.T_cTime,1,2) + ":" + SUBSTR(T-OffLine.T_cTime,3,2) + ":" + SUBSTR(T-OffLine.T_cTime,5,2)
                          T-OffLine.T_Day  = ENTRY(WEEKDAY(T-OffLine.T_Date),LC_weekday)
                          T-OffLine.T_FileSize = LD_FileSize.
               END.
               ELSE DO:
                   CREATE T-OffLine.
                   ASSIGN T-OffLine.T_Name = LC_File_Name.
                   ASSIGN T-OffLine.T_Date = DATE (SUBSTRING(ENTRY(3,LC_File_Name,"-"),7,2) + "/" + SUBSTRING(ENTRY(3,LC_File_Name,"-"),5,2) + "/" + SUBSTRING(ENTRY(3,LC_File_Name,"-"),1,4)).
                   ASSIGN T-OffLine.T_cTime = ENTRY(4,LC_File_Name,"-")
                          T-OffLine.T_Time  = INT(T-OffLine.T_cTime)
                          T-OffLine.T_cTime = SUBSTR(T-OffLine.T_cTime,1,2) + ":" + SUBSTR(T-OffLine.T_cTime,3,2) + ":" + SUBSTR(T-OffLine.T_cTime,5,2)
                          T-OffLine.T_Day  = STRING(ENTRY(1,ENTRY(6,LC_File_Name,"-"),"."))
                          T-OffLine.T_FileSize = LD_FileSize.
               END.
            END.
            ELSE IF (ENTRY(2,LC_File_Name,".") = "DBK") AND (ENTRY(3,LC_File_Name,"-") = "OLI") THEN DO:
                CREATE T-AllOLI.
                ASSIGN T-AllOLI.T_Name  = LC_File_Name.
                ASSIGN T-AllOLI.T_Date  = DATE(SUBSTRING(ENTRY(4,LC_File_Name,"-"),7,2) + "/" + SUBSTRING(ENTRY(4,LC_File_Name,"-"),5,2) + "/" + SUBSTRING(ENTRY(4,LC_File_Name,"-"),1,4)).
                ASSIGN T-AllOLI.T_Day  = entry(WEEKDAY(T-AllOLI.T_Date),LC_weekday)
                       T-AllOLI.T_cTime = ENTRY(5,ENTRY(1,LC_File_Name,"."),"-")
                       T-AllOLI.T_Time  = INT(T-AllOLI.T_cTime)
                       T-AllOLI.T_cTime = SUBSTR(T-AllOLI.T_cTime,1,2) + ":" + SUBSTR(T-AllOLI.T_cTime,3,2) + ":" + SUBSTR(T-AllOLI.T_cTime,5,2)
                       T-AllOLI.T_FileSize = LD_FileSize.

            END.
        END.
    END.
    INPUT STREAM R-Get_Files CLOSE.
    
    {&OPEN-QUERY-OffLine-BRW}
    IF AVAILABLE T-OffLine THEN
        APPLY "VALUE-CHANGED" TO OffLine-BRW .

    {&OPEN-QUERY-OLI-BRW}
    OLI-BRW:DESELECT-SELECTED-ROW (1) NO-ERROR.
    
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Load_Default C-Win 
PROCEDURE Load_Default :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Default-frame:

    RUN Load_Default_Ini.
    RUN LOAD_DBK .
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Load_Default_Ini C-Win 
PROCEDURE Load_Default_Ini :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME default-frame:

    DEFINE VARIABLE LC_IniLine   AS CHARACTER  NO-UNDO.
    
    LC_IniFile   = {&PATH_INI} + "Restore-" + GC_CODIR + ".INI".
    LL_Save = FALSE.
    IF SEARCH(LC_IniFile) = ? THEN DO:
        LC_IniFile = {&PATH_INI} + "Restore" + ".INI".
        IF SEARCH(LC_IniFile) = ? THEN DO:
            MESSAGE "The file: " + LC_IniFile + " was not found" SKIP "BIG MISTAKE"
                VIEW-AS ALERT-BOX ERROR TITLE "ERROR".
            RETURN NO-APPLY.
        END.
        RUN Load_INI.
        /*create the file Restore-... .INI*/
        ASSIGN LC_IniFile = {&PATH_INI} + "Restore-" + GC_CODIR + ".INI".
        LC_IniPath:SCREEN-VALUE = LC_IniFile.
        LL_Save  =  TRUE.
      
    END.
    ELSE DO:
        RUN LOAD_INI.
    END.

    RUN Load_ALLParameters.
    RUN overwrite_values.
       
    Btn_Save:SENSITIVE = LL_Save.
    
    {&OPEN-QUERY-Param-BRW}
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Load_INI C-Win 
PROCEDURE Load_INI :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME DEFAULT-FRAME:
    DEF VAR LI_SEQ AS INT NO-UNDO.
    DEFINE VARIABLE LC_Value AS CHARACTER  NO-UNDO.
    DEFINE VARIABLE LC_Param_Val AS CHARACTER  NO-UNDO.
    LC_Error:SCREEN-VALUE = "".

    FOR EACH T-Parameter:
      DELETE T-Parameter.
    END.

    INPUT STREAM R-Parameters FROM VALUE(LC_IniFile).
    REPEAT :
        LC_PARAM_Val  = "".
        IMPORT STREAM R-Parameters DELIMITER "^"  LC_PARAM_Val.
        /*MESSAGE LC_PARAM_Val.*/

        IF (SUBSTRING(TRIM(LC_PARAM_Val),1,1) <> ";") AND NUM-ENTRIES(LC_PARAM_Val,"|") = 6 THEN DO: /*if start with ; it is a comment*/
            LI_SEQ = LI_SEQ + 1.

            /*fill the value*/
            IF TRIM (ENTRY (6,LC_Param_Val ,"|"),"") = "R" AND TRIM (ENTRY (3,LC_Param_Val ,"|"),"") = "" THEN 
            DO: 
                /*MESSAGE "R".*/
                FIND T-AllParameter WHERE T-AllParameter.T_Name = TRIM (ENTRY (1,LC_Param_Val ,"|"),"") NO-ERROR.
                IF AVAILABLE T-AllParameter THEN DO:
                    ASSIGN LC_Value = T-AllParameter.T_Value
                           LL_Save  = TRUE.
                END.
                ELSE
                    ASSIGN LC_Value = "<<" + TRIM (ENTRY (1,LC_Param_Val ,"|"),"") + ">>".
            END.
            ELSE IF TRIM (ENTRY (6,LC_Param_Val ,"|"),"") = "D" AND TRIM (ENTRY (3,LC_Param_Val ,"|"),"") = "" THEN 
            DO: 
                /*MESSAGE "D".*/
                ASSIGN LC_Value = "<<" + TRIM (ENTRY (1,LC_Param_Val ,"|"),"") + ">>".
                       /*LL_Save  = TRUE.*/
            END.
            ELSE
                LC_Value = TRIM (ENTRY (3,LC_Param_Val ,"|"),"").

        /*LC_Value = TRIM (ENTRY (3,LC_Param_Val ,"|"),"").*/
        /*fill the value*/

            CREATE T-Parameter.
            ASSIGN T-Parameter.T_SEQ        = LI_SEQ
                   T-Parameter.T_name       = TRIM (ENTRY (1,LC_Param_Val ,"|"),"")
                   T-Parameter.T_EnableBRW  = TRIM (ENTRY (2,LC_Param_Val ,"|"),"")
                   T-Parameter.T_value      = LC_Value /*TRIM (ENTRY (3,LC_Param_Val ,"|"),"")*/
                   T-Parameter.T_Locked     = FALSE /*LOGICAL(TRIM (ENTRY (4,LC_Param_Val ,"|"),"")).*/
                   T-Parameter.T_Original   = TRIM (ENTRY (4,LC_Param_Val ,"|"),"")
                   T-Parameter.T_Mandatory  = TRIM (ENTRY (5,LC_Param_Val ,"|"),"")
                   T-Parameter.T_HelpValue  = TRIM (ENTRY (6,LC_Param_Val ,"|"),"").
                   
            /*MESSAGE T-Parameter.T_name  T-Parameter.T_value .*/
            IF (T-Parameter.T_value = "" OR SUBSTRING(TRIM(T-Parameter.T_value),1,2) = "<<") AND (T-parameter.T_Mandatory = "mandatory" ) THEN
                LC_Error:SCREEN-VALUE = " ERROR!!! NULL value for mandatory Parameter(s)".
        END.
    END.
    
    INPUT STREAM R-Parameters CLOSE.
    Btn_Save:SENSITIVE = LL_Save.
    LC_IniPath:SCREEN-VALUE = LC_IniFile.
    {&OPEN-QUERY-Param-BRW}
        /*FOR EACH T-Parameter:
            MESSAGE T-Parameter.T_name  T-Parameter.T_value .
        END.*/
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE overwrite_values C-Win 
PROCEDURE overwrite_values :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME DEFAULT-FRAME:


    LC_Error:SCREEN-VALUE = "".
    DEF BUFFER BT-Parameter FOR T-Parameter.

    FOR EACH T-Parameter NO-LOCK:

        FIND T-AllParameter WHERE T-AllParameter.T_Name = T-Parameter.T_Name NO-ERROR.

        IF AVAILABLE T-AllParameter THEN DO:
            /*IF T-AllParameter.T_Value <> "" AND T-AllParameter.T_Value <> T-Parameter.T_Value THEN DO:*/
            IF T-AllParameter.T_Value <> T-Parameter.T_Value AND SUBSTRING(T-Parameter.T_Value,1,2) <> "<<" THEN DO:
                /*MESSAGE T-AllParameter.T_Value  T-Parameter.T_Value.*/
                LL_Save  =  TRUE.
            END.
            FIND BT-Parameter WHERE BT-Parameter.T_Name = T-Parameter.T_Name EXCLUSIVE-LOCK.
            ASSIGN BT-Parameter.T_Value   =  T-AllParameter.T_Value
                   BT-Parameter.T_Locked  =  /*TRUE AND T-AllParameter.T_Value <> "" AND*/ INTEGER(Radio-set-1:SCREEN-VALUE) = 1.
                       /*LL_Save  =  TRUE.*/
            /*END.*/
        END.

        IF (T-Parameter.T_value = "" OR SUBSTRING(TRIM(T-Parameter.T_value),1,2) = "<<") AND (T-parameter.T_Mandatory = "mandatory" ) THEN
            LC_Error:SCREEN-VALUE = " ERROR!!! NULL value for Parameter(s)".
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Valid_Path C-Win 
PROCEDURE Valid_Path :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    DEFINE INPUT PARAMETER LC_CheckPath AS  CHARACTER.
    LC_CheckPath = CHR(34) + LC_CheckPath + CHR(34).
    
    DEF VAR LC_Text AS CHAR NO-UNDO.
    DEF VAR i AS INT NO-UNDO.

    IF LC_CheckPath = "" THEN
        RETURN "".

    OS-COMMAND SILENT DIR VALUE(LC_CheckPath) > c:\ims\toto.txt.
    INPUT FROM c:\ims\toto.txt.
    
    REPEAT:
        IMPORT LC_Text.
        i = i + 1.
        IF i = 9 THEN LEAVE.
    END.
    
    IF i > 5 THEN DO:
        RETURN "".
        /*MESSAGE "Directory Found" VIEW-AS ALERT-BOX.*/
    END.
    ELSE DO:
        RETURN "ERROR".
        /*MESSAGE "Directory Not Found" VIEW-AS ALERT-BOX.*/
    END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION getDateTime C-Win 
FUNCTION getDateTime RETURNS CHARACTER
  ( INPUT pd_date AS DATE, INPUT pi_time AS INT ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  DEF VAR LC_return AS CHAR.
  LC_return = STRING(YEAR(pd_date),"9999") + STRING(MONTH(pd_date),"99") + STRING(DAY(pd_date),"99") + STRING(pi_time,"9999999").
  RETURN LC_return.   /* Function return value. */

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

