&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
/*------------------------------------------------------------------------
       File: insur\group\GetSubst.w
Description: Get Substandard data
     Author: Nabil J. Salloum
*/
/****************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF INPUT        PARAMETER PC_Benefit AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Cur     AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_Assist  AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_Type    AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PD_Value   AS DEC  NO-UNDO.
&ELSE
DEF VAR PC_Benefit AS CHAR NO-UNDO.
DEF VAR PC_Cur     AS CHAR NO-UNDO.
DEF VAR PC_Assist  AS CHAR NO-UNDO.
DEF VAR PC_Type    AS CHAR NO-UNDO.
DEF VAR PD_Value   AS DEC  NO-UNDO.
ASSIGN PC_Benefit = "2"
       PC_Cur     = "USD"
       PC_Assist  = "Enter Substandard"
       PC_Type    = "L"
       PD_Value   = 100.
&ENDIF

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GRPMBSI

/* Definitions for DIALOG-BOX Main-Dlg                                  */
&Scoped-define OPEN-QUERY-Main-Dlg OPEN QUERY Main-Dlg FOR EACH GRPMBSI SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-Main-Dlg GRPMBSI
&Scoped-define FIRST-TABLE-IN-QUERY-Main-Dlg GRPMBSI


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS LC_Type cNotes LD_Value LC_Assist Btn_OK ~
Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS LC_Type LD_Value LC_Assist 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LD_Value 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE cNotes AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 65.8 BY 1.71 TOOLTIP "Substandard Formula as selected" NO-BOX 
     FGCOLOR 0 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Assist AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 76.8 BY 4.1
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LD_Value AS DECIMAL FORMAT ">,>>>,>>9.99" INITIAL 0 
     LABEL "Substandard" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 17.8 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Type AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "n/a", "",
"Loading", "L":U,
"Add Rate", "A":U,
"Add Premium", "P":U
     SIZE 17.4 BY 3.29 TOOLTIP "Type of Substandard"
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 91.8 BY 3.91.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Main-Dlg FOR 
      GRPMBSI SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     LC_Type AT ROW 1.81 COL 4.2 HELP
          "Substandard type" NO-LABEL
     cNotes AT ROW 2 COL 27.2 NO-LABEL
     LD_Value AT ROW 4.05 COL 73.4 COLON-ALIGNED HELP
          "Substandard" DEBLANK  AUTO-RETURN 
     LC_Assist AT ROW 5.38 COL 2.6 NO-LABEL
     Btn_OK AT ROW 7.1 COL 80.4
     Btn_Cancel AT ROW 8.33 COL 80.4
     " Substandard" VIEW-AS TEXT
          SIZE 14 BY .67 AT ROW 1.05 COL 4.2
          FONT 4
     RECT-1 AT ROW 1.38 COL 2.6
     SPACE(0.59) SKIP(4.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Defining Substandard...":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE.

/* SETTINGS FOR EDITOR cNotes IN FRAME Main-Dlg
   NO-DISPLAY                                                           */
ASSIGN 
       cNotes:READ-ONLY IN FRAME Main-Dlg        = TRUE.

ASSIGN 
       LC_Assist:AUTO-INDENT IN FRAME Main-Dlg      = TRUE
       LC_Assist:READ-ONLY IN FRAME Main-Dlg        = TRUE.

/* SETTINGS FOR FILL-IN LD_Value IN FRAME Main-Dlg
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME Main-Dlg
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Main-Dlg
/* Query rebuild information for DIALOG-BOX Main-Dlg
     _TblList          = "ims.GRPMBSI"
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Main-Dlg */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON GO OF FRAME Main-Dlg /* Defining Substandard... */
DO:
   ASSIGN LC_Type
          LD_Value
          PC_Type  = (IF LD_Value > 0 THEN LC_Type ELSE "")
          PD_Value = LD_Value.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Assist
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Assist Main-Dlg
ON RETURN OF LC_Assist IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type Main-Dlg
ON RETURN OF LC_Type IN FRAME Main-Dlg
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Type Main-Dlg
ON VALUE-CHANGED OF LC_Type IN FRAME Main-Dlg
DO:
   ASSIGN LC_Type.
   RUN SetFrame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LD_Value
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LD_Value Main-Dlg
ON LEAVE OF LD_Value IN FRAME Main-Dlg /* Substandard */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = 0 THEN DO:
      ASSIGN LC_Type  = ""
             LD_Value:LABEL     = "No Substandard"
             LD_Value:SENSITIVE = no.
      DISPLAY LC_Type
         WITH FRAME Main-Dlg.
   END.
   APPLY "ENTRY" TO Btn_OK.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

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
   ASSIGN LC_Assist = PC_Assist
          LC_Type   = PC_Type 
          LD_Value  = PD_Value.
   RUN enable_UI.
   RUN SetFrame.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.
&IF DEFINED(UIB_is_Running) NE 0 &THEN
    MESSAGE PC_Type SKIP
            PD_Value.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg _DEFAULT-ENABLE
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
  DISPLAY LC_Type LD_Value LC_Assist 
      WITH FRAME Main-Dlg.
  ENABLE LC_Type cNotes LD_Value LC_Assist Btn_OK Btn_Cancel 
      WITH FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Dlg 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Dlg:
   IF PC_Benefit = "6" THEN DO:
      LC_Type:DISABLE("Loading").
      LC_Type:DISABLE("Add Rate").
   END.

   CASE LC_Type:
        WHEN "" THEN DO:
             ASSIGN LD_Value = 0
                    LD_Value:LABEL  = "No Substandard"
                    LD_Value:FORMAT = ">,>>>,>>9.99"
                    LD_Value:SENSITIVE = no
                    cNotes:SCREEN-VALUE = "NO SUBSTANDARD IS APPLIED.".
         END.
        WHEN "L" THEN DO:
             ASSIGN LD_Value:LABEL  = "Load Rate by"
                    LD_Value:FORMAT = ">,>>9 %"
                    cNotes:SCREEN-VALUE = "= Sum Insured  x  (Benefit Rate  x  LOADING) / 1000".
         END.
        WHEN "A" THEN DO:
             ASSIGN LD_Value:LABEL  = "Add Rate/mil"
                    LD_Value:FORMAT = ">>9.999 /mil"
                    cNotes:SCREEN-VALUE = "= Sum Insured  x  (Benefit Rate + ADDITIONAL RATE) / 1000".
         END.   
        WHEN "P" THEN DO:
             ASSIGN LD_Value:LABEL  = "Add Loaded Premium /" + PC_Cur
                    LD_Value:FORMAT = ">,>>>,>>9.99"
                    cNotes:SCREEN-VALUE = "= (Sum Insured  x  Benefit Rate / 1000)  +  LOADED PREMIUM".
         END.
   END.

   IF LC_Type<> "" THEN DO:
      ASSIGN LD_Value           = LD_Value
             LD_Value:SENSITIVE = yes.
   END.
   DISPLAY LD_Value.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


