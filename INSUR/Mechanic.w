&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME Mechanic
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Mechanic 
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

/* CREATE WIDGET-POOL.*/
{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

&SCOPED-DEFINE MENU_RUN     no

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\UIBisRUN.i}
&ELSE
    &IF "{&MENU_RUN}" = "yes" &THEN
        {incl\process.i}
    &ENDIF
&ENDIF

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LH_MainFrame  AS HANDLE NO-UNDO.
DEF VAR LH_AddFrame   AS HANDLE NO-UNDO.
DEF VAR LH_NewFrame   AS HANDLE NO-UNDO.

DEF VAR LC_Action     AS CHAR NO-UNDO.

DEF VAR LL_Work       AS LOG            NO-UNDO.
DEF VAR LL_Submit     AS LOG INIT FALSE NO-UNDO.

DEF VAR LI_SeqNb      AS INT  NO-UNDO.

DEF TEMP-TABLE T-CODES NO-UNDO
    FIELD Tbl_Name     LIKE CODES.Tbl_Name
    FIELD Code         LIKE CODES.CODE
    FIELD Code_Status  LIKE CODES.Code_Status
    FIELD Eng_Full     AS INT FORMAT ">>>>>>>>>>>9"
    FIELD Eng_Short    AS INT FORMAT ">>>>>>>>>>>9"
    FIELD Frn_Full     LIKE CODES.Frn_Full
    FIELD Frn_Short    LIKE CODES.Frn_Short
    INDEX iCodesIndex Tbl_Name Code.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME ADD-FRAME
&Scoped-define BROWSE-NAME MECHANIC-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-CODES

/* Definitions for BROWSE MECHANIC-BRW                                  */
&Scoped-define FIELDS-IN-QUERY-MECHANIC-BRW T-Codes.Eng_Full T-Codes.Eng_Short T-Codes.Frn_Full T-Codes.Frn_Short   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MECHANIC-BRW T-Codes.Eng_Full ~
 T-Codes.Eng_Short ~
 T-Codes.Frn_Full ~
 T-Codes.Frn_Short   
&Scoped-define ENABLED-TABLES-IN-QUERY-MECHANIC-BRW T-Codes
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MECHANIC-BRW T-Codes
&Scoped-define SELF-NAME MECHANIC-BRW
&Scoped-define QUERY-STRING-MECHANIC-BRW FOR EACH T-CODES
&Scoped-define OPEN-QUERY-MECHANIC-BRW OPEN QUERY {&SELF-NAME} FOR EACH T-CODES.
&Scoped-define TABLES-IN-QUERY-MECHANIC-BRW T-CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MECHANIC-BRW T-CODES


/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MECHANIC-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Title LI_Year LI_FromPlate LI_ToPlate ~
LC_PlateExt LC_MechDates Btn_SaveCr Btn_CancelCr Btn_Ok Btn_CancelNew ~
RECT-3 
&Scoped-Define DISPLAYED-OBJECTS LC_Title LI_Year LI_FromPlate LI_ToPlate ~
LC_PlateExt LC_MechDates 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR Mechanic AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_CancelCr 
     LABEL "Cancel" 
     SIZE 15 BY 1.14.

DEFINE BUTTON Btn_CancelNew 
     IMAGE-UP FILE "icons/cancel-u.bmp":U
     IMAGE-DOWN FILE "icons/cancel-d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h.bmp":U
     LABEL "Cancel" 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON Btn_Ok 
     IMAGE-UP FILE "icons/ok-u.bmp":U
     IMAGE-DOWN FILE "icons/ok-d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/ok-h.bmp":U
     LABEL "Ok" 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON Btn_SaveCr 
     LABEL "SAVE" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE LC_MechDates AS CHARACTER FORMAT "X(256)":U 
     LABEL "Mechanic Dates" 
     VIEW-AS FILL-IN 
     SIZE 46.4 BY .95
     FGCOLOR 12  NO-UNDO.

DEFINE VARIABLE LC_PlateExt AS CHARACTER FORMAT "X(256)":U 
     LABEL "Plate Extensions" 
     VIEW-AS FILL-IN 
     SIZE 30.4 BY .95 NO-UNDO.

DEFINE VARIABLE LC_Title AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 46.4 BY 1.1
     FONT 30 NO-UNDO.

DEFINE VARIABLE LI_FromPlate AS INTEGER FORMAT ">>>>>>>>>>>9":U INITIAL 0 
     LABEL "From Plate Number" 
     VIEW-AS FILL-IN 
     SIZE 24.8 BY .95 NO-UNDO.

DEFINE VARIABLE LI_ToPlate AS INTEGER FORMAT ">>>>>>>>>>>9":U INITIAL 0 
     LABEL "To Plate Number" 
     VIEW-AS FILL-IN 
     SIZE 24.8 BY .95 NO-UNDO.

DEFINE VARIABLE LI_Year AS INTEGER FORMAT ">>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 12.6 BY 1.19
     FGCOLOR 12 FONT 47 NO-UNDO.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 110.4 BY 1.95.

DEFINE BUTTON Btn_Add 
     IMAGE-UP FILE "icons/new_u.bmp":U
     IMAGE-DOWN FILE "icons/new_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/new_h.bmp":U
     LABEL "Add" 
     SIZE 5.6 BY 1.24 TOOLTIP "Add".

DEFINE BUTTON Btn_Cancel 
     IMAGE-UP FILE "icons/del-au.bmp":U
     IMAGE-DOWN FILE "icons/del-ad.bmp":U
     IMAGE-INSENSITIVE FILE "icons/del-ai.bmp":U
     LABEL "Cancel" 
     SIZE 5.6 BY 1.24 TOOLTIP "Cancel".

DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons/close_u.bmp":U
     IMAGE-DOWN FILE "icons/close_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/close_h.bmp":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24 TOOLTIP "Close".

DEFINE BUTTON Btn_Delete 
     IMAGE-UP FILE "icons/del_u.bmp":U
     IMAGE-DOWN FILE "icons/del_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/del_h.bmp":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24 TOOLTIP "Delete".

DEFINE BUTTON Btn_Edit 
     IMAGE-UP FILE "icons/edit_u.bmp":U
     IMAGE-DOWN FILE "icons/edit_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/edit_h.bmp":U
     LABEL "Edit" 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit".

DEFINE BUTTON Btn_Help 
     IMAGE-UP FILE "icons/help_u.bmp":U
     IMAGE-DOWN FILE "icons/help_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/help_h.bmp":U
     LABEL "Help" 
     SIZE 5.6 BY 1.24 TOOLTIP "Help".

DEFINE BUTTON Btn_New 
     LABEL "New Mechanic Form" 
     SIZE 34.6 BY 1.33
     FONT 9.

DEFINE BUTTON Btn_Save 
     IMAGE-UP FILE "icons/save_u.bmp":U
     IMAGE-DOWN FILE "icons/save_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/save_h.bmp":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24 TOOLTIP "Save".

DEFINE BUTTON Btn_View 
     IMAGE-UP FILE "icons/view_u.bmp":U
     IMAGE-DOWN FILE "icons/view_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/view_h.bmp":U
     LABEL "View" 
     SIZE 5.6 BY 1.24 TOOLTIP "View".

DEFINE VARIABLE CB_Years AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 19 BY 1
     FGCOLOR 12 FONT 39 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 111.6 BY 1.91.

DEFINE BUTTON Btn_CancelCopy 
     IMAGE-UP FILE "icons/cancel-u.bmp":U
     IMAGE-DOWN FILE "icons/cancel-d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h.bmp":U
     LABEL "Cancel" 
     SIZE 15.2 BY 1.38.

DEFINE BUTTON BTn_OkCopy 
     IMAGE-UP FILE "icons/ok-u.bmp":U
     IMAGE-DOWN FILE "icons/ok-d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/ok-h.bmp":U
     LABEL "Ok" 
     SIZE 15.2 BY 1.38.

DEFINE VARIABLE CB_CopyYear AS CHARACTER FORMAT "X(256)":U 
     LABEL "Copy From Year" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 24.6 BY 1.1
     FONT 9 NO-UNDO.

DEFINE VARIABLE LI_YearNew AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "New mechanic Year" 
     VIEW-AS FILL-IN 
     SIZE 19.6 BY 1.19
     FGCOLOR 12  NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MECHANIC-BRW FOR 
      T-CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MECHANIC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MECHANIC-BRW Mechanic _FREEFORM
  QUERY MECHANIC-BRW DISPLAY
      T-Codes.Eng_Full  FORMAT ">>>>>>>>>>>9" LABEL "From Plate Number"
 T-Codes.Eng_Short FORMAT ">>>>>>>>>>>9" LABEL "To Plate Number"
 T-Codes.Frn_Full  FORMAT "X(30)" LABEL "Plate Extensions "
 T-Codes.Frn_Short FORMAT "X(30)" LABEL "Mechanic Dates"
 ENABLE T-Codes.Eng_Full 
        T-Codes.Eng_Short
        T-Codes.Frn_Full
        T-Codes.Frn_Short
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 111.8 BY 17.19 ROW-HEIGHT-CHARS .62 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME ADD-FRAME
     LC_Title AT ROW 1.81 COL 3 COLON-ALIGNED NO-LABEL
     LI_Year AT ROW 1.76 COL 50.6 COLON-ALIGNED NO-LABEL
     LI_FromPlate AT ROW 4.71 COL 28.6 COLON-ALIGNED
     LI_ToPlate AT ROW 4.71 COL 80.6 COLON-ALIGNED
     LC_PlateExt AT ROW 7 COL 43.4 COLON-ALIGNED
     LC_MechDates AT ROW 9.48 COL 35.4 COLON-ALIGNED
     Btn_SaveCr AT ROW 1.76 COL 77.6
     Btn_CancelCr AT ROW 1.76 COL 94.8
     Btn_Ok AT ROW 11.05 COL 3.8
     Btn_CancelNew AT ROW 11.05 COL 20.4
     RECT-3 AT ROW 1.33 COL 2.4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 6.14
         SIZE 115.2 BY 11.62
         FONT 8.

DEFINE FRAME NEW-FRAME
     LI_YearNew AT ROW 3.86 COL 31.2 COLON-ALIGNED
     CB_CopyYear AT ROW 10.38 COL 29.6 COLON-ALIGNED
     BTn_OkCopy AT ROW 14.05 COL 3.4
     Btn_CancelCopy AT ROW 14.05 COL 20
     "       Please Choose The Year You want to Load The Data From" VIEW-AS TEXT
          SIZE 73.8 BY 1.67 AT ROW 6.71 COL 2.6
          BGCOLOR 15 FGCOLOR 12 FONT 9
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 19.8 ROW 4.67
         SIZE 77.8 BY 14.91
         FONT 30.

DEFINE FRAME MAIN-FRAME
     Btn_View AT ROW 1.81 COL 4.6
     Btn_Add AT ROW 1.81 COL 10.2
     Btn_Edit AT ROW 1.81 COL 15.8
     Btn_Delete AT ROW 1.81 COL 21.4
     Btn_Save AT ROW 1.81 COL 91
     Btn_Cancel AT ROW 1.81 COL 96.6
     Btn_Help AT ROW 1.81 COL 102.2
     Btn_Close AT ROW 1.81 COL 107.8
     Btn_New AT ROW 3.71 COL 80
     CB_Years AT ROW 3.86 COL 21.8 COLON-ALIGNED NO-LABEL
     MECHANIC-BRW AT ROW 5.38 COL 3
     RECT-2 AT ROW 1.48 COL 3.2
     "           M E C H A N I C    F O R M S" VIEW-AS TEXT
          SIZE 56 BY 1.19 AT ROW 1.91 COL 31
          FONT 30
     "Form For Year:" VIEW-AS TEXT
          SIZE 20 BY 1.29 AT ROW 3.71 COL 3.4
          FONT 9
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 115.6 BY 21.91.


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
  CREATE WINDOW Mechanic ASSIGN
         HIDDEN             = YES
         TITLE              = "M E C H A N I C    F O R M"
         HEIGHT             = 21.76
         WIDTH              = 115.2
         MAX-HEIGHT         = 34.33
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 34.33
         VIRTUAL-WIDTH      = 204.8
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
/* SETTINGS FOR WINDOW Mechanic
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME ADD-FRAME
   Custom                                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* BROWSE-TAB MECHANIC-BRW CB_Years MAIN-FRAME */
/* SETTINGS FOR FRAME NEW-FRAME
                                                                        */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(Mechanic)
THEN Mechanic:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MECHANIC-BRW
/* Query rebuild information for BROWSE MECHANIC-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH T-CODES.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE MECHANIC-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Mechanic
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Mechanic Mechanic
ON END-ERROR OF Mechanic /* M E C H A N I C    F O R M */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Mechanic Mechanic
ON WINDOW-CLOSE OF Mechanic /* M E C H A N I C    F O R M */
DO:
  /* This event will close the window and terminate the procedure.  */
  /* APPLY "CLOSE":U TO THIS-PROCEDURE. */
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME Mechanic
ON HELP OF FRAME MAIN-FRAME
DO:
    MESSAGE "No Application HELP is Available !!!" VIEW-AS ALERT-BOX INFO. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Add Mechanic
ON CHOOSE OF Btn_Add IN FRAME MAIN-FRAME /* Add */
DO:
  FOR EACH T-CODES WHERE ENTRY(1,T-CODES.Code,"-") = CB_Years 
      NO-LOCK BREAK BY (INT(ENTRY(2,T-CODES.Code,"-"))):
      IF LAST (INT(ENTRY(2,T-CODES.Code,"-"))) THEN DO:
          ASSIGN LI_Year  = INT((ENTRY(1,T-CODES.Code,"-"))) 
                 LI_SeqNb = (INT(ENTRY(2,T-CODES.Code,"-"))).
      END.
  END.
  ASSIGN LC_Action = "Add".
  RUN Set_Frame.
  DISP LI_Year WITH FRAME ADD-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Mechanic
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
  ASSIGN LC_Action = "Cancel".
  RUN Set_Frame.
  RUN Compute.
  RUN Set_Years.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME NEW-FRAME
&Scoped-define SELF-NAME Btn_CancelCopy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_CancelCopy Mechanic
ON CHOOSE OF Btn_CancelCopy IN FRAME NEW-FRAME /* Cancel */
DO:
  ASSIGN LC_Action = "Main".
  RUN Set_Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ADD-FRAME
&Scoped-define SELF-NAME Btn_CancelCr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_CancelCr Mechanic
ON CHOOSE OF Btn_CancelCr IN FRAME ADD-FRAME /* Cancel */
DO:
    ASSIGN LI_FromPlate = 0
           LI_ToPlate   = 0
           LC_PlateExt  = ""
           LC_MechDates = ""
           LC_Action = "Main".
    DISP LI_FromPlate
         LI_ToPlate  
         LC_PlateExt 
         LC_MechDates WITH FRAME ADD-FRAME.
    RUN Set_Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_CancelNew
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_CancelNew Mechanic
ON CHOOSE OF Btn_CancelNew IN FRAME ADD-FRAME /* Cancel */
DO:  
    IF LL_Submit THEN DO:
        FIND FIRST T-CODES WHERE T-CODES.Tbl_Name = "MECHANIC"
                            AND  ENTRY(1,T-CODES.Code,"-") = STRING(LI_Year) NO-LOCK NO-ERROR. 
        /* If there are Values Entered in the Defined Year */
        IF AVAIL T-CODES THEN DO:
            
            MESSAGE "     Do you want to Save the Records Entered ???" SKIP(2)  
                    "Yes = 'Save & Exit'   OR   No = 'Exit Without Saving' " SKIP(2)
                    VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO                       
                    TITLE "Please Confirm Action ..."                               
                    UPDATE LL_Work.                                                 
            IF LL_Work THEN DO:                                                 
                FOR EACH T-CODES WHERE T-CODES.Tbl_Name = "MECHANIC" 
                                  AND  ENTRY(1,T-CODES.Code,"-") = STRING(LI_Year) NO-LOCK:
                    FIND CODES WHERE CODES.Tbl_Name = "MECHANIC" 
                                AND  CODES.CODE     = T-CODES.CODE NO-LOCK NO-ERROR.
                    IF AVAIL CODES THEN NEXT.
                    CREATE CODES.       
                    ASSIGN CODES.Tbl_Name      = T-CODES.Tbl_Name
                           CODES.Code          = T-CODES.Code
                           CODES.Code_Status   = T-CODES.Code_Status
                           CODES.Eng_Full      = TRIM(STRING(T-CODES.Eng_Full, ">>>>>>>>>>>9"))
                           CODES.Eng_Short     = TRIM(STRING(T-CODES.Eng_Short, ">>>>>>>>>>>9"))
                           CODES.Frn_Full      = CAPS(T-CODES.Frn_Full)
                           CODES.Frn_Short     = T-CODES.Frn_Short.
                END.
                IF LI_Year <> 0 THEN DO:
                    CB_Years:ADD-LAST (STRING(LI_Year)) IN FRAME MAIN-FRAME. /* Add the Year at the End */
                    ASSIGN CB_Years:SCREEN-VALUE = STRING(LI_Year).
                    APPLY "VALUE-CHANGED" TO CB_Years IN FRAME MAIN-FRAME.
                END.
            END.
            ELSE DO:
                FOR EACH T-CODES WHERE T-CODES.Tbl_Name = "MECHANIC" 
                                  AND  ENTRY(1,T-CODES.Code,"-") = STRING(LI_Year) NO-LOCK:
                    DELETE T-CODES.
                END.
                FOR EACH CODES WHERE CODES.Tbl_Name = "MECHANIC" 
                                AND  ENTRY(1,CODES.Code,"-") = STRING(LI_Year) NO-LOCK:
                    CREATE T-CODES.                                      
                    ASSIGN T-CODES.Tbl_Name      = CODES.Tbl_Name
                           T-CODES.Code          = CODES.Code
                           T-CODES.Code_Status   = CODES.Code_Status
                           T-CODES.Eng_Full      = INT(CODES.Eng_Full)
                           T-CODES.Eng_Short     = INT(CODES.Eng_Short)
                           T-CODES.Frn_Full      = CAPS(CODES.Frn_Full)
                           T-CODES.Frn_Short     = CODES.Frn_Short.
                END.
                APPLY "VALUE-CHANGED" TO CB_Years IN FRAME MAIN-FRAME.
            END.
        END.
    END.
    ASSIGN LI_FromPlate = 0               
           LI_ToPlate   = 0               
           LC_PlateExt  = ""              
           LC_MechDates = ""
           LL_Submit = NO
           LC_Action = "Main".            
    DISP LI_FromPlate                     
         LI_ToPlate                       
         LC_PlateExt                      
         LC_MechDates WITH FRAME ADD-FRAME.
    RUN Set_Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Close Mechanic
ON CHOOSE OF Btn_Close IN FRAME MAIN-FRAME /* Close */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Delete Mechanic
ON CHOOSE OF Btn_Delete IN FRAME MAIN-FRAME /* Delete */
DO:
  MESSAGE "Sure you want to Delete this Record ?" SKIP
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
      TITLE "Please Confirm Action ..."
      UPDATE LL_Work.
  IF NOT LL_Work THEN DO:
    RETURN NO-APPLY.
  END.
  FIND CODES WHERE CODES.Tbl_Name = T-CODES.Tbl_Name 
              AND  CODES.CODE = T-CODES.Code EXCLUSIVE-LOCK NO-ERROR.
  IF AVAIL CODES THEN DO:
      DELETE CODES.
      DELETE T-CODES.
      RUN Open_Query.
  END.
  IF NOT CAN-FIND (FIRST T-CODES WHERE ENTRY(1,T-CODES.Code,"-") = CB_Years) THEN RUN Set_Years.

  /*FIND FIRST T-CODES WHERE ENTRY(1,T-CODES.TCode,"-") = CB_Years NO-LOCK NO-ERROR.
  IF NOT AVAIL T-CODES THEN DO:
      RUN Set_Years.
  END.*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Edit Mechanic
ON CHOOSE OF Btn_Edit IN FRAME MAIN-FRAME /* Edit */
DO:
  ASSIGN LC_Action = "Edit".
  RUN Set_Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Help Mechanic
ON CHOOSE OF Btn_Help IN FRAME MAIN-FRAME /* Help */
DO:
    APPLY "HELP" TO FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_New
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_New Mechanic
ON CHOOSE OF Btn_New IN FRAME MAIN-FRAME /* New Mechanic Form */
DO:
  MESSAGE "Do You Want To Load The Data From Another Year ?" SKIP
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO       
      TITLE "Please Confirm Action ..."               
      UPDATE LL_Work.                                 
  IF NOT LL_Work THEN DO:                             
    ASSIGN LI_Year = 0
           LI_SeqNb = 1
           LC_Action = "NewManual".
    RUN Set_Frame.
    DISP LI_Year WITH FRAME ADD-FRAME.                                 
  END.                                                
  ELSE DO:
      DO WITH FRAME NEW-FRAME:
          ASSIGN CB_CopyYear:LIST-ITEMS = CB_Years:LIST-ITEMS
                 CB_CopyYear:SCREEN-VALUE = CB_Years:SCREEN-VALUE
                 LI_YearNew = 0
                 LC_Action = "NewDone".
          DISP LI_YearNew.
          APPLY "VALUE-CHANGED" TO CB_CopyYear.
          RUN Set_Frame.
      END.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ADD-FRAME
&Scoped-define SELF-NAME Btn_Ok
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Ok Mechanic
ON CHOOSE OF Btn_Ok IN FRAME ADD-FRAME /* Ok */
DO:
    IF NOT LL_Submit THEN DO:
        FIND FIRST T-CODES WHERE ENTRY(1,T-CODES.Code,"-") = STRING(LI_Year) NO-LOCK NO-ERROR.
        IF AVAIL T-CODES THEN DO:                                                              
            MESSAGE "Sorry Year already exists!" VIEW-AS ALERT-BOX ERROR.   
            RETURN NO-APPLY.
        END.
        IF LI_Year < YEAR(TODAY) OR LI_Year > 2099 THEN DO:                                           
            MESSAGE "                   Year is mandatory!!!" SKIP(2)                         
                  "Please Enter A Valid Year Between  " + STRING(YEAR(TODAY)) + " &  2099" SKIP(2)                 
               VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
        END.                                                                                   
    END.
    IF LI_FromPlate <> 0 AND LI_ToPlate <> 0 AND LC_MechDates <> "" THEN DO:
        IF LI_ToPlate < LI_FromPlate THEN DO:
            MESSAGE " -> To Plate Number <-  Should be GREATER Than  -> From Plate Number <- " SKIP VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
        END.
        ELSE DO:
            /*IF CAN-FIND (FIRST CODES WHERE T-CODES.Tbl_Name = "MECHANIC" 
                                      AND  ENTRY(1,CODES.Code,"-") = STRING(LI_Year, "9999")) THEN DO:
                MESSAGE "  Year already exists in Mechanic table" SKIP
                      "No records could be added from this screen!" VIEW-AS ALERT-BOX ERROR.
                RETURN NO-APPLY.
            END.*/
    
            IF CAN-FIND (FIRST T-CODES WHERE T-CODES.Tbl_Name = "MECHANIC" 
                                        AND  ENTRY(1,T-CODES.Code,"-") = STRING(LI_Year) 
                                        AND  T-CODES.Eng_Full  = LI_FromPlate
                                        AND  T-CODES.Eng_Short = LI_ToPlate
                                        AND  T-CODES.Frn_Full   = LC_PlateExt) THEN DO:
                MESSAGE "    Record Already Exists !!!    " VIEW-AS ALERT-BOX ERROR.
                RETURN NO-APPLY.
            END.
        END.
    END.
    ELSE DO:
        MESSAGE "Values Can't Be NULL !" SKIP VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.

    RUN Ok_Pressed.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME NEW-FRAME
&Scoped-define SELF-NAME BTn_OkCopy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BTn_OkCopy Mechanic
ON CHOOSE OF BTn_OkCopy IN FRAME NEW-FRAME /* Ok */
DO:
  FIND FIRST T-CODES WHERE ENTRY(1,T-CODES.Code,"-") = STRING(LI_YearNew) NO-LOCK NO-ERROR.
  IF AVAIL T-CODES THEN DO:                                                                 
      MESSAGE "Sorry Year already exists!" VIEW-AS ALERT-BOX ERROR.                         
      APPLY "ENTRY" TO LI_YearNew.
      RETURN NO-APPLY.                                                                      
  END. 
  IF LI_YearNew < YEAR(TODAY) OR LI_YearNew > 2099 THEN DO:                                        
      MESSAGE "                   Year Is Mandatory!!!" SKIP(2)                            
              "Please Enter A Valid Year Between  " + STRING(YEAR(TODAY)) + "  &  2099" SKIP(2)                    
           VIEW-AS ALERT-BOX ERROR.                                                         
      APPLY "ENTRY" TO LI_YearNew.
      RETURN NO-APPLY.                                                                      
  END. 

  FOR EACH CODES WHERE CODES.Tbl_Name = "MECHANIC"
                  AND  ENTRY(1,CODES.CODE,"-") = CB_CopyYear NO-LOCK:
      CREATE T-CODES.
      ASSIGN T-CODES.Tbl_Name      = CODES.Tbl_Name
             T-CODES.Code          = STRING(LI_YearNew) + "-" + ENTRY(2,CODES.CODE,"-")
             T-CODES.Code_Status   = CODES.Code_Status
             T-CODES.Eng_Full      = INT(CODES.Eng_Full)
             T-CODES.Eng_Short     = INT(CODES.Eng_Short)
             T-CODES.Frn_Full      = CAPS(CODES.Frn_Full)
             T-CODES.Frn_Short     = CODES.Frn_Short.
  END.
  RUN Set_Years.
  ASSIGN LC_Action = "OkCopy".
  RUN Set_Frame.
  MESSAGE "       You are now requested to update " SKIP 
          "the records copied and then to save the changes!" VIEW-AS ALERT-BOX INFORMATION.                         
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save Mechanic
ON CHOOSE OF Btn_Save IN FRAME MAIN-FRAME /* Save */
DO:
  /* Search if There is an empty Record */
  /* FIND FIRST T-CODES WHERE T-CODES.TEng_Full  = "" OR  
                           T-CODES.TEng_Short = "" OR
                           T-CODES.TFrn_Short = "" NO-LOCK NO-ERROR.
  IF AVAIL T-CODES THEN DO:
      MESSAGE "Some Records Are Still Empty !!!" SKIP
          "      Would You Like To Continue ???" SKIP
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO       
          TITLE "Please Confirm Action ..."               
          UPDATE LL_Work.                                 
      IF NOT LL_Work THEN DO:                             
        RETURN NO-APPLY.                                  
      END.                                                
  END. */
  IF LC_Action = "Edit" THEN DO:  /* Edit */
      FOR EACH T-CODES NO-LOCK:
          FIND CODES WHERE CODES.Tbl_Name = T-CODES.Tbl_Name 
                      AND  CODES.CODE     = T-CODES.Code EXCLUSIVE-LOCK NO-ERROR.
          IF AVAIL CODES THEN DO:
              ASSIGN CODES.Code_Status   = T-CODES.Code_Status
                     CODES.Eng_Full      = TRIM(STRING(T-CODES.Eng_Full, ">>>>>>>>>>>9"))
                     CODES.Eng_Short     = TRIM(STRING(T-CODES.Eng_Short, ">>>>>>>>>>>9"))
                     CODES.Frn_Full      = CAPS(T-CODES.Frn_Full)
                     CODES.Frn_Short     = T-CODES.Frn_Short.
          END.
      END.
  END.
  ELSE IF LC_Action = "OkCopy" THEN DO:  /* Add */
    FOR EACH T-CODES WHERE T-CODES.Tbl_Name = "MECHANIC"
                      AND  ENTRY(1,T-CODES.Code,"-") = STRING(LI_YearNew) NO-LOCK:
        CREATE CODES.
        ASSIGN CODES.Tbl_Name      = T-CODES.Tbl_Name
               CODES.Code          = T-CODES.Code
               CODES.Code_Status   = T-CODES.Code_Status
               CODES.Eng_Full      = TRIM(STRING(T-CODES.Eng_Full, ">>>>>>>>>>>9"))
               CODES.Eng_Short     = TRIM(STRING(T-CODES.Eng_Short, ">>>>>>>>>>>9"))
               CODES.Frn_Full      = CAPS(T-CODES.Frn_Full)
               CODES.Frn_Short     = T-CODES.Frn_Short.
    END.
  END.
  ASSIGN LC_Action = "Main".
  RUN Set_Frame.
  MESSAGE "Record(s) Updated Successfully" VIEW-AS ALERT-BOX INFO
         TITLE "Record(s) Updated Successfully ...".
  APPLY "VALUE-CHANGED" TO CB_Years.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ADD-FRAME
&Scoped-define SELF-NAME Btn_SaveCr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_SaveCr Mechanic
ON CHOOSE OF Btn_SaveCr IN FRAME ADD-FRAME /* SAVE */
DO:
    DEF VAR T-CodeID AS ROWID NO-UNDO.

    IF LI_FromPlate <> 0 AND LI_ToPlate <> 0 AND LC_MechDates <> "" THEN DO:
        IF LI_ToPlate < LI_FromPlate THEN DO:
            MESSAGE " -> To Plate Number <-  Should be GREATER Than  -> From Plate Number <- " SKIP VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
        END.
        ELSE DO:
            IF CAN-FIND (FIRST T-CODES WHERE T-CODES.Tbl_Name = "MECHANIC" 
                                        AND  ENTRY(1,T-CODES.Code,"-") = STRING(LI_Year) 
                                        AND  T-CODES.Eng_Full  = LI_FromPlate
                                        AND  T-CODES.Eng_Short = LI_ToPlate
                                        AND  T-CODES.Frn_Full   = LC_PlateExt)
            THEN DO:
                MESSAGE "    Record Already Exists !!!    " VIEW-AS ALERT-BOX ERROR.
                RETURN NO-APPLY.
            END.
            ELSE DO:
                MESSAGE "Sure you want to Save your Changes ?" SKIP
                    VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO      
                    TITLE "Please Confirm Action ..."              
                    UPDATE LL_Work.                                
                IF NOT LL_Work THEN DO:                            
                  RETURN NO-APPLY.                                 
                END.                                               
                CREATE T-CODES.
                ASSIGN T-CODES.Tbl_Name    = "MECHANIC"
                       T-CODES.CODE        = STRING(LI_Year) + "-" + STRING(LI_SeqNb + 1)
                       T-CODES.CODE_Status = YES
                       T-CODES.Eng_Full    = LI_FromPlate
                       T-CODES.Eng_Short   = LI_ToPlate
                       T-CODES.Frn_Full    = CAPS(LC_PlateExt)
                       T-CODES.Frn_Short   = LC_MechDates
                       T-CodeID             = ROWID(T-Codes).
                FIND FIRST CODES WHERE CODES.Tbl_Name = T-CODES.Tbl_Name
                                  AND  ENTRY(1,CODES.Code,"-") = STRING(LI_Year) EXCLUSIVE-LOCK NO-ERROR.
                IF AVAIL CODES THEN DO:
                    CREATE CODES.
                    ASSIGN CODES.Tbl_Name      = T-CODES.Tbl_Name
                           CODES.Code          = T-CODES.Code
                           CODES.Code_Status   = T-CODES.Code_Status
                           CODES.Eng_Full      = TRIM(STRING(T-CODES.Eng_Full, ">>>>>>>>>>>9"))
                           CODES.Eng_Short     = TRIM(STRING(T-CODES.Eng_Short, ">>>>>>>>>>>9"))
                           CODES.Frn_Full      = CAPS(T-CODES.Frn_Full)
                           CODES.Frn_Short     = T-CODES.Frn_Short.

                    RUN Open_Query.
                END.
                /* MESSAGE "All Records Have been Updated Successfully" VIEW-AS ALERT-BOX INFO
                     TITLE "Record(s) Updated Successfully ...". */
                ASSIGN LI_FromPlate = 0
                       LI_ToPlate   = 0
                       LC_PlateExt  = ""
                       LC_MechDates = ""
                       LC_Action = "Main".
                DISP LI_FromPlate
                     LI_ToPlate  
                     LC_PlateExt 
                     LC_MechDates WITH FRAME ADD-FRAME.
                REPOSITION MECHANIC-BRW TO ROWID T-CodeID.
                RUN Set_Frame.
            END.
        END.
    END.
    ELSE DO:
        MESSAGE "Values Can't Be NULL !" SKIP VIEW-AS ALERT-BOX ERROR.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME Btn_View
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_View Mechanic
ON CHOOSE OF Btn_View IN FRAME MAIN-FRAME /* View */
DO:
  /*  ASSIGN LC_Action = "View".
    RUN Set_Frame. */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME NEW-FRAME
&Scoped-define SELF-NAME CB_CopyYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_CopyYear Mechanic
ON VALUE-CHANGED OF CB_CopyYear IN FRAME NEW-FRAME /* Copy From Year */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CB_Years
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Years Mechanic
ON VALUE-CHANGED OF CB_Years IN FRAME MAIN-FRAME
DO:
  ASSIGN {&SELF-NAME}.
  IF INT({&SELF-NAME}) < YEAR(TODAY) THEN DO:
      ASSIGN Btn_Add:SENSITIVE = NO
             Btn_Edit:SENSITIVE = NO
             Btn_Delete:SENSITIVE = NO.
  END.
  ELSE DO:
      ASSIGN Btn_Add:SENSITIVE = YES
             Btn_Edit:SENSITIVE   = YES
             Btn_Delete:SENSITIVE = YES.
  END.
  RUN Open_Query.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ADD-FRAME
&Scoped-define SELF-NAME LC_MechDates
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_MechDates Mechanic
ON LEAVE OF LC_MechDates IN FRAME ADD-FRAME /* Mechanic Dates */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PlateExt
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PlateExt Mechanic
ON LEAVE OF LC_PlateExt IN FRAME ADD-FRAME /* Plate Extensions */
DO:
  ASSIGN  {&SELF-NAME} = CAPS(SELF:SCREEN-VALUE).
  DISPLAY {&SELF-NAME} WITH FRAME ADD-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_FromPlate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_FromPlate Mechanic
ON LEAVE OF LI_FromPlate IN FRAME ADD-FRAME /* From Plate Number */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_ToPlate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_ToPlate Mechanic
ON LEAVE OF LI_ToPlate IN FRAME ADD-FRAME /* To Plate Number */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LI_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_Year Mechanic
ON LEAVE OF LI_Year IN FRAME ADD-FRAME
DO:
  ASSIGN {&SELF-NAME}.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME NEW-FRAME
&Scoped-define SELF-NAME LI_YearNew
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LI_YearNew Mechanic
ON LEAVE OF LI_YearNew IN FRAME NEW-FRAME /* New mechanic Year */
DO:
    ASSIGN {&SELF-NAME}.                                                                        
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MECHANIC-BRW
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME MECHANIC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MECHANIC-BRW Mechanic
ON LEFT-MOUSE-DBLCLICK OF MECHANIC-BRW IN FRAME MAIN-FRAME
DO:
  IF Btn_Edit:SENSITIVE = NO THEN DO:
      RETURN NO-APPLY.
  END.
  ELSE DO:
      APPLY "CHOOSE" TO Btn_Edit.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME ADD-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Mechanic 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
/* ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}. */

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
/* ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.*/

/* Best default for GUI applications is...                              */
/* PAUSE 0 BEFORE-HIDE. */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  ASSIGN LC_Action = "Main".
  RUN enable_UI.
  RUN Set_Frame.
  RUN Compute.
  RUN Set_Years.
  Btn_View:LOAD-MOUSE-POINTER("GLOVE").         
  Btn_Add:LOAD-MOUSE-POINTER("GLOVE").          
  Btn_Edit:LOAD-MOUSE-POINTER("GLOVE").         
  Btn_Delete:LOAD-MOUSE-POINTER("GLOVE").       
  Btn_Save:LOAD-MOUSE-POINTER("GLOVE").         
  Btn_Cancel:LOAD-MOUSE-POINTER("GLOVE").       
  Btn_Help:LOAD-MOUSE-POINTER("GLOVE").         
  Btn_Close:LOAD-MOUSE-POINTER("GLOVE").        
  Btn_New:LOAD-MOUSE-POINTER("GLOVE").
  SESSION:DATA-ENTRY-RETURN = True.    /* For The Enter key Press */
  WAIT-FOR CLOSE OF THIS-PROCEDURE.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Compute Mechanic 
PROCEDURE Compute :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    FOR EACH T-CODES:
        DELETE T-CODES.
    END.
    FOR EACH CODES WHERE CODES.Tbl_Name = "MECHANIC" NO-LOCK:
        CREATE T-CODES.
        ASSIGN T-CODES.Tbl_Name      = CODES.Tbl_Name
               T-CODES.Code          = CODES.Code
               T-CODES.Code_Status   = CODES.Code_Status
               T-CODES.Eng_Full      = INT(CODES.Eng_Full)
               T-CODES.Eng_Short     = INT(CODES.Eng_Short)
               T-CODES.Frn_Full      = CAPS(CODES.Frn_Full)
               T-CODES.Frn_Short     = CODES.Frn_Short.
    END.
    APPLY "VALUE-CHANGED" TO CB_Years.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Mechanic  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(Mechanic)
  THEN DELETE WIDGET Mechanic.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Mechanic  _DEFAULT-ENABLE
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
  DISPLAY CB_Years 
      WITH FRAME MAIN-FRAME IN WINDOW Mechanic.
  ENABLE Btn_View Btn_Add Btn_Edit Btn_Delete Btn_Save Btn_Cancel Btn_Help 
         Btn_Close Btn_New CB_Years MECHANIC-BRW RECT-2 
      WITH FRAME MAIN-FRAME IN WINDOW Mechanic.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  DISPLAY LI_YearNew CB_CopyYear 
      WITH FRAME NEW-FRAME IN WINDOW Mechanic.
  ENABLE LI_YearNew CB_CopyYear BTn_OkCopy Btn_CancelCopy 
      WITH FRAME NEW-FRAME IN WINDOW Mechanic.
  {&OPEN-BROWSERS-IN-QUERY-NEW-FRAME}
  DISPLAY LC_Title LI_Year LI_FromPlate LI_ToPlate LC_PlateExt LC_MechDates 
      WITH FRAME ADD-FRAME IN WINDOW Mechanic.
  ENABLE LC_Title LI_Year LI_FromPlate LI_ToPlate LC_PlateExt LC_MechDates 
         Btn_SaveCr Btn_CancelCr Btn_Ok Btn_CancelNew RECT-3 
      WITH FRAME ADD-FRAME IN WINDOW Mechanic.
  {&OPEN-BROWSERS-IN-QUERY-ADD-FRAME}
  VIEW Mechanic.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Ok_Pressed Mechanic 
PROCEDURE Ok_Pressed :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME ADD-FRAME:
    /*IF LI_FromPlate <> 0 AND LI_ToPlate <> 0 AND LC_MechDates <> "" THEN DO:
    IF LI_ToPlate < LI_FromPlate THEN DO:
        MESSAGE " -> To Plate Number <-  Should be GREATER Than  -> From Plate Number <- " SKIP VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
    ELSE DO:
        IF CAN-FIND (FIRST CODES WHERE T-CODES.Tbl_Name = "MECHANIC" 
                          AND  ENTRY(1,CODES.Code,"-") = STRING(LI_Year, "9999")) THEN DO:
            MESSAGE "  Year already exists in Mechanic table" SKIP
                    "No records could be added from this screen!" VIEW-AS ALERT-BOX ERROR.
                RETURN NO-APPLY.
        END.

        IF CAN-FIND (FIRST T-CODES WHERE T-CODES.Tbl_Name = "MECHANIC" 
                                    AND  ENTRY(1,T-CODES.Code,"-") = STRING(LI_Year) 
                                    AND  T-CODES.Eng_Full  = LI_FromPlate
                                    AND  T-CODES.Eng_Short = LI_ToPlate
                                    AND  T-CODES.Frn_Full   = LC_PlateExt)
        THEN DO:
            MESSAGE "    Record Already Exists !!!    " VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
        END.
        ELSE DO:*/
    CREATE T-CODES.
    ASSIGN T-CODES.Tbl_Name    = "MECHANIC"
           T-CODES.CODE        = STRING(LI_Year) + "-" + STRING(LI_SeqNb)
           T-CODES.CODE_Status = YES
           T-CODES.Eng_Full    = LI_FromPlate
           T-CODES.Eng_Short   = LI_ToPlate
           T-CODES.Frn_Full    = LC_PlateExt
           T-CODES.Frn_Short   = LC_MechDates.
    
    ASSIGN LI_SeqNb = LI_SeqNb + 1
           LI_FromPlate = 0                
           LI_ToPlate   = 0                
           LC_PlateExt  = ""               
           LC_MechDates = ""
           LI_Year:SENSITIVE = NO
           LL_Submit = YES.

    DISP LI_FromPlate                      
         LI_ToPlate                        
         LC_PlateExt                       
         LC_MechDates WITH FRAME ADD-FRAME.
    
            /*END.
        END.
    END.
    ELSE DO:
        MESSAGE "Values Can't Be NULL !" SKIP VIEW-AS ALERT-BOX ERROR.
    END.      */
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Open_Query Mechanic 
PROCEDURE Open_Query :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    OPEN QUERY MECHANIC-BRW 
        FOR EACH T-CODES WHERE ENTRY(1,T-CODES.Code,"-") = CB_Years NO-LOCK BY INT(T-CODES.Eng_Full).
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_Frame Mechanic 
PROCEDURE Set_Frame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    CASE LC_Action.
        WHEN "Main" THEN DO:
            ASSIGN LH_MainFrame = FRAME MAIN-FRAME:HANDLE 
                   LH_AddFrame  = FRAME ADD-FRAME:HANDLE  
                   LH_NewFrame  = FRAME NEW-FRAME:HANDLE 
                   LH_MainFrame:HIDDEN    = NO 
                   LH_MainFrame:SENSITIVE = YES
                   LH_AddFrame:HIDDEN     = YES 
                   LH_AddFrame:SENSITIVE  = NO
                   LH_NewFrame:HIDDEN     = YES                   
                   LH_NewFrame:SENSITIVE  = NO                    
                   MECHANIC-BRW:READ-ONLY = YES
                   Btn_Save:SENSITIVE     = NO
                   Btn_Cancel:SENSITIVE   = NO
                   Btn_View:SENSITIVE     = NO
                   Btn_Help:SENSITIVE   = YES
                   Btn_Close:SENSITIVE   = YES
                   Btn_New:SENSITIVE = YES.
        END.
        WHEN "Edit" THEN DO:
            ASSIGN MECHANIC-BRW:READ-ONLY = NO
                   Btn_Save:SENSITIVE     = YES
                   Btn_Cancel:SENSITIVE   = YES
                   /* Btn_View:SENSITIVE     = NO */
                   Btn_Add:SENSITIVE      = NO 
                   Btn_Edit:SENSITIVE     = NO 
                   Btn_Delete:SENSITIVE   = NO
                   Btn_Help:SENSITIVE   = NO
                   Btn_Close:SENSITIVE   = NO
                   Btn_New:SENSITIVE = NO.
        END.
        WHEN "OkCopy" THEN DO:
            ASSIGN LH_MainFrame:HIDDEN    = NO 
                   LH_MainFrame:SENSITIVE = YES
                   LH_AddFrame:HIDDEN     = YES
                   MECHANIC-BRW:READ-ONLY = NO 
                   Btn_Save:SENSITIVE     = YES
                   Btn_Cancel:SENSITIVE   = YES
                   /* Btn_View:SENSITIVE     = NO  */
                   Btn_Add:SENSITIVE      = NO 
                   Btn_Edit:SENSITIVE     = NO 
                   Btn_Delete:SENSITIVE   = NO 
                   Btn_Help:SENSITIVE   = NO   
                   Btn_Close:SENSITIVE   = NO  
                   Btn_New:SENSITIVE = NO.     
        END.
        WHEN "Add" THEN DO:
            ASSIGN LH_MainFrame:HIDDEN    = YES 
                   LH_MainFrame:SENSITIVE = NO
                   LH_NewFrame:HIDDEN    = YES
                   LH_NewFrame:SENSITIVE = NO 
                   LH_AddFrame:HIDDEN     = NO
                   LH_AddFrame:SENSITIVE  = YES
                   LC_Title:SCREEN-VALUE = "Adding A New Criteria For The Year:"
                   LI_Year:SENSITIVE = NO
                   Btn_SaveCr:SENSITIVE = YES
                   Btn_SaveCr:HIDDEN = NO
                   Btn_CancelCr:SENSITIVE = YES
                   Btn_CancelCr:HIDDEN = NO
                   Btn_Ok:SENSITIVE = NO
                   Btn_Ok:HIDDEN = YES
                   Btn_CancelNew:SENSITIVE = NO
                   Btn_CancelNew:HIDDEN = YES.
        END.
        WHEN "NewManual" THEN DO:
            ASSIGN LH_MainFrame:HIDDEN    = YES
                   LH_MainFrame:SENSITIVE = NO
                   LH_NewFrame:HIDDEN     = YES 
                   LH_NewFrame:SENSITIVE  = NO
                   LH_AddFrame:HIDDEN     = NO 
                   LH_AddFrame:SENSITIVE  = YES
                   LC_Title:SCREEN-VALUE = "New Mechanic Form For The Year:"
                   LI_Year:SENSITIVE = YES      
                   Btn_SaveCr:SENSITIVE = NO
                   Btn_SaveCr:HIDDEN = YES
                   Btn_CancelCr:SENSITIVE = NO
                   Btn_CancelCr:HIDDEN = YES
                   Btn_Ok:SENSITIVE = YES       
                   Btn_Ok:HIDDEN = NO         
                   Btn_CancelNew:SENSITIVE = YES
                   Btn_CancelNew:HIDDEN = NO. 
        END.
        WHEN "NewDone" THEN DO:
            ASSIGN LH_MainFrame:HIDDEN    = YES
                   LH_MainFrame:SENSITIVE = NO
                   LH_AddFrame:HIDDEN     = YES 
                   LH_AddFrame:SENSITIVE  = NO
                   LH_NewFrame:HIDDEN     = NO 
                   LH_NewFrame:SENSITIVE  = YES.
        END.
        WHEN "Cancel" THEN DO:
            ASSIGN MECHANIC-BRW:READ-ONLY = YES
                   Btn_Save:SENSITIVE     = NO
                   Btn_Cancel:SENSITIVE   = NO
                   /* Btn_View:SENSITIVE     = YES */
                   Btn_Add:SENSITIVE      = YES
                   Btn_Edit:SENSITIVE     = YES
                   Btn_Delete:SENSITIVE   = YES
                   Btn_Help:SENSITIVE     = YES 
                   Btn_Close:SENSITIVE    = YES
                   Btn_New:SENSITIVE      = YES.
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_Years Mechanic 
PROCEDURE Set_Years :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_YearCode   AS CHAR NO-UNDO.  
DEF VAR LC_Work       AS CHAR NO-UNDO.
DEF VAR LI_Entries    AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME:
    FOR EACH T-CODES NO-LOCK BREAK BY T-CODES.Code:                  
      IF FIRST (T-CODES.Code) THEN DO:                                  
        ASSIGN LC_YearCode = ENTRY(1,T-CODES.Code,"-")                  
               LC_Work     = LC_YearCode.                                
        NEXT.                                                            
      END.                                                               
      IF ENTRY(1,T-CODES.Code,"-") > LC_YearCode THEN DO:              
          ASSIGN LC_Work     = LC_Work + "," + ENTRY(1,T-CODES.Code,"-")
                 LC_YearCode = ENTRY(1,T-CODES.Code,"-").               
      END.                                                               
    END.                                                                 
    ASSIGN LI_Entries            = NUM-ENTRIES(LC_Work,",")              
           CB_Years:LIST-ITEMS   = LC_Work                               
           CB_Years:SCREEN-VALUE = ENTRY(LI_Entries,LC_Work,",").        
    APPLY "VALUE-CHANGED" TO CB_Years.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

