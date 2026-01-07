&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: util\CYTable.w
  Description: Maintain/Show a Currenty Table
------------------------------------------------------------------------*/

/* Parameters Definitions ---                                           */
DEF PARAMETER BUFFER CODES FOR CODES.
DEF INPUT PARAMETER PC_Action AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_ParamDesc2 AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_Format AS CHAR NO-UNDO.

/* Local Variable Definitions ---                                       */
DEF VAR LC_Work AS CHAR NO-UNDO.
DEF VAR LC_Value AS CHAR NO-UNDO.
DEF VAR cCodes AS CHAR NO-UNDO.
DEF VAR cValues AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.

DEF TEMP-TABLE T-CY NO-UNDO
    FIELD Cur_Code LIKE CURRENCY.Cur_Code
    FIELD CurValue AS DEC LABEL "Value" FORMAT ">>>,>>9.99<"
    INDEX T-CY IS PRIMARY Cur_Code.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES T-CY CURRENCY

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW T-CY.Cur_Code CURRENCY.Cur_Desc + " (" + CURRENCY.Cur_Short + ")" T-CY.CurValue   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW T-CY.CurValue   
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-BRW~
 ~{&FP1}CurValue ~{&FP2}CurValue ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW T-CY
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW T-CY
&Scoped-define SELF-NAME MAIN-BRW
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH T-CY WHERE T-CY.CurValue <> 0, ~
                               EACH CURRENCY OF T-CY NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW T-CY CURRENCY
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW T-CY


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cHeader Bn_Save Bn_Close LL_ViewAll MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS cHeader LL_ViewAll 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "OK" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Bn_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE cHeader AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 82.6 BY 4.67
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-76
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13.2 BY 1.62.

DEFINE VARIABLE LL_ViewAll AS LOGICAL INITIAL no 
     LABEL "View All" 
     VIEW-AS TOGGLE-BOX
     SIZE 11.6 BY .62
     FGCOLOR 1 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      T-CY, 
      CURRENCY SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _FREEFORM
  QUERY MAIN-BRW DISPLAY
      T-CY.Cur_Code COLUMN-LABEL "Code" FORMAT " 99"
      CURRENCY.Cur_Desc + " (" + CURRENCY.Cur_Short + ")" COLUMN-LABEL "  Currency Description" FORMAT "X(67)"
      T-CY.CurValue COLUMN-LABEL " V a l u e" FORMAT ">>>,>>>,>>>,>>9.99<" COLUMN-FONT 8 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15 LABEL-FONT 8
ENABLE
      T-CY.CurValue
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 96.6 BY 10.67
         BGCOLOR 15 FGCOLOR 1 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cHeader AT ROW 1.24 COL 2 NO-LABEL
     Bn_Save AT ROW 1.43 COL 86
     Bn_Close AT ROW 1.43 COL 92.2
     LL_ViewAll AT ROW 5.29 COL 85.4
     MAIN-BRW AT ROW 6.14 COL 2
     RECT-76 AT ROW 1.24 COL 85.4
     SPACE(0.79) SKIP(14.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Currency Table For...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW LL_ViewAll MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       cHeader:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-76 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _START_FREEFORM
OPEN QUERY MAIN-BRW FOR EACH T-CY WHERE T-CY.CurValue <> 0,
                        EACH CURRENCY OF T-CY NO-LOCK.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Currency Table For... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save MAIN-FRAME
ON CHOOSE OF Bn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveData.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ViewAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ViewAll MAIN-FRAME
ON VALUE-CHANGED OF LL_ViewAll IN FRAME MAIN-FRAME /* View All */
DO:
   ASSIGN LL_ViewAll.
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-CY THEN DO:

   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
   RUN enable_UI.
   IF PC_Action = "View" THEN DO:
      ASSIGN Bn_Save:SENSITIVE = no
             T-CY.CurValue:READ-ONLY IN BROWSE MAIN-BRW = yes.
   END.
   WAIT-FOR CHOOSE OF Bn_Close
         OR CHOOSE OF Bn_Save.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  DISPLAY cHeader LL_ViewAll 
      WITH FRAME MAIN-FRAME.
  ENABLE cHeader Bn_Save Bn_Close LL_ViewAll MAIN-BRW 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF LL_ViewAll THEN DO:
      OPEN QUERY MAIN-BRW 
             FOR EACH T-CY,
                 EACH CURRENCY OF T-CY NO-LOCK.
   END.
   ELSE DO:
      OPEN QUERY MAIN-BRW 
             FOR EACH T-CY WHERE T-CY.CurValue <> 0,
                 EACH CURRENCY OF T-CY NO-LOCK.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveData MAIN-FRAME 
PROCEDURE SaveData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN cCodes = ""
          cValues = "".
   FOR EACH T-CY WHERE T-CY.CurValue <> 0 NO-LOCK:
       ASSIGN cCodes  = cCodes  + "," + T-CY.Cur_Code.
       IF PC_Format <> "" THEN DO:
          LC_Value = TRIM(STRING(T-CY.CurValue,PC_Format)) NO-ERROR.
          IF ERROR-STATUS:ERROR OR
             INDEX(LC_Value,"?") > 0 THEN DO:
             MESSAGE "Invalid Value:" T-CY.CurValue "for C/Y:" T-CY.Cur_Code SKIP(1)
                     "It must have the Format:" PC_Format SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             RETURN "ERROR".
          END.
       END.
       ELSE DO:
          LC_Value = TRIM(STRING(T-CY.CurValue)).
       END.
       cValues = cValues + "," + LC_Value.
   END.
   IF cCodes <> "" THEN DO:
      ASSIGN cCodes  = SUBSTR(cCodes,2)
             cValues = SUBSTR(cValues,2)
             CODES.Eng_Full = PC_ParamDesc2 + "=" + cCodes + "|" + cValues.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN cHeader = (IF CODES.Arb_Full = ""
                        THEN ("Enter Currency Values for: " + PC_ParamDesc2)
                        ELSE CODES.Arb_Full).
   
   IF CODES.Eng_Full = "" THEN DO:
      ASSIGN cCodes = ""
             cValues = "".
   END.
   ELSE DO:
      ASSIGN LC_Work = ENTRY(2,CODES.Eng_Full,"=")
             cCodes  = ENTRY(1,LC_Work,"|")
             cValues = ENTRY(2,LC_Work,"|").
   END.
          
   FOR EACH CURRENCY NO-LOCK:
       CREATE T-CY.
       ASSIGN T-CY.Cur_Code = CURRENCY.Cur_Code
              T-CY.CurValue = 0.
       i = LOOKUP(CURRENCY.Cur_Code, cCodes).
       IF i > 0 THEN
          T-CY.CurValue = DECIMAL(ENTRY(i, cValues)) NO-ERROR.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


