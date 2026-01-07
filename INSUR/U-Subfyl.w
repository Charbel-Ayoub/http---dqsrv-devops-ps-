&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-SUBFYL FOR SUBFYL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: 
  Description: 
------------------------------------------------------------------------*/
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
DEF PARAMETER BUFFER SUBFYL FOR SUBFYL.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS SUBFYL.Policy_No SUBFYL.Inception ~
SUBFYL.Pol_SerNo SUBFYL.Expiry SUBFYL.Issued SUBFYL.FC_Net SUBFYL.LC_Net ~
SUBFYL.PIN SUBFYL.FC_Charges SUBFYL.LC_Charges SUBFYL.Sub_Status ~
SUBFYL.FC_Cost SUBFYL.LC_Cost SUBFYL.Pay_Mode SUBFYL.FC_Fixed ~
SUBFYL.LC_Fixed SUBFYL.FC_Stamps SUBFYL.LC_Stamps SUBFYL.FC_Tax ~
SUBFYL.LC_Tax SUBFYL.FC_Total SUBFYL.LC_Total SUBFYL.FC_StpCost ~
SUBFYL.LC_StpCost SUBFYL.FC_TaxCost SUBFYL.LC_TaxCost SUBFYL.FC_ExtraStamps ~
SUBFYL.LC_ExtraStamps SUBFYL.Is_Issued 
&Scoped-define ENABLED-TABLES SUBFYL
&Scoped-define FIRST-ENABLED-TABLE SUBFYL
&Scoped-Define ENABLED-OBJECTS Bn_FindLast Btn_OK Btn_Cancel IMAGE-1 
&Scoped-Define DISPLAYED-FIELDS SUBFYL.Product SUBFYL.Policy_No ~
SUBFYL.Sub_Type SUBFYL.Endors_No SUBFYL.Sub_SerNo SUBFYL.Inception ~
SUBFYL.Pol_SerNo SUBFYL.Expiry SUBFYL.Issued SUBFYL.FC_Net SUBFYL.LC_Net ~
SUBFYL.PIN SUBFYL.FC_Charges SUBFYL.LC_Charges SUBFYL.Sub_Status ~
SUBFYL.FC_Cost SUBFYL.LC_Cost SUBFYL.Pay_Mode SUBFYL.FC_Fixed ~
SUBFYL.LC_Fixed SUBFYL.FC_Stamps SUBFYL.LC_Stamps SUBFYL.FC_Tax ~
SUBFYL.LC_Tax SUBFYL.FC_Total SUBFYL.LC_Total SUBFYL.FC_StpCost ~
SUBFYL.LC_StpCost SUBFYL.FC_TaxCost SUBFYL.LC_TaxCost SUBFYL.FC_ExtraStamps ~
SUBFYL.LC_ExtraStamps SUBFYL.Is_Issued SUBFYL.Cur_Code 
&Scoped-define DISPLAYED-TABLES SUBFYL
&Scoped-define FIRST-DISPLAYED-TABLE SUBFYL
&Scoped-Define DISPLAYED-OBJECTS iSubSerNo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 SUBFYL.Policy_No SUBFYL.Inception SUBFYL.Pol_SerNo ~
SUBFYL.Expiry SUBFYL.Issued SUBFYL.FC_Net SUBFYL.LC_Net SUBFYL.PIN ~
SUBFYL.FC_Charges SUBFYL.LC_Charges SUBFYL.Sub_Status SUBFYL.FC_Cost ~
SUBFYL.LC_Cost SUBFYL.Pay_Mode SUBFYL.FC_Fixed SUBFYL.LC_Fixed ~
SUBFYL.FC_Stamps SUBFYL.LC_Stamps SUBFYL.FC_Tax SUBFYL.LC_Tax ~
SUBFYL.FC_Total SUBFYL.LC_Total SUBFYL.FC_StpCost SUBFYL.LC_StpCost ~
SUBFYL.FC_TaxCost SUBFYL.LC_TaxCost SUBFYL.FC_ExtraStamps ~
SUBFYL.LC_ExtraStamps SUBFYL.Is_Issued 
&Scoped-define List-6 Bn_FindLast iSubSerNo 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_FindLast 
     LABEL "Set Last" 
     SIZE 18.6 BY 1.14.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "OK" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE iSubSerNo AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Last s/n" 
     VIEW-AS FILL-IN 
     SIZE 18.6 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "gui\advisor":U
     SIZE 31.4 BY 6.91.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     SUBFYL.Product AT ROW 1.33 COL 9.2 COLON-ALIGNED
          LABEL "Policy no"
          VIEW-AS FILL-IN 
          SIZE 10.2 BY 1
     SUBFYL.Policy_No AT ROW 1.33 COL 19.8 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
          FGCOLOR 12 
     SUBFYL.Sub_Type AT ROW 1.33 COL 42.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 5.2 BY 1
     SUBFYL.Endors_No AT ROW 1.33 COL 57.8 COLON-ALIGNED
          LABEL "Endors"
          VIEW-AS FILL-IN 
          SIZE 15 BY 1
     SUBFYL.Sub_SerNo AT ROW 1.33 COL 95 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Sub s/n" FORMAT "->>>,>>>,>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 19.4 BY 1
          BGCOLOR 15 FGCOLOR 0 
     SUBFYL.Inception AT ROW 2.57 COL 19.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     SUBFYL.Pol_SerNo AT ROW 2.57 COL 95 COLON-ALIGNED
          LABEL "Policy s/n"
          VIEW-AS FILL-IN 
          SIZE 19.4 BY 1
          FGCOLOR 12 
     SUBFYL.Expiry AT ROW 3.71 COL 19.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     SUBFYL.Issued AT ROW 4.86 COL 19.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     SUBFYL.FC_Net AT ROW 5.62 COL 64.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.LC_Net AT ROW 5.62 COL 95.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.PIN AT ROW 6 COL 20 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 13.2 BY 1
          FGCOLOR 12 
     SUBFYL.FC_Charges AT ROW 6.62 COL 64.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.LC_Charges AT ROW 6.62 COL 95.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.Sub_Status AT ROW 7.48 COL 23.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Unpaid", "U":U,
"Waiting", "W":U,
"Paid", "P":U,
"Cancelled", "C":U,
"Born Dead", "D":U,
"Paid then Cancelled", "Q":U
          SIZE 24 BY 4.86
     SUBFYL.FC_Cost AT ROW 7.62 COL 64.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 20 BY 1
     SUBFYL.LC_Cost AT ROW 7.62 COL 95.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 20 BY 1
     SUBFYL.Pay_Mode AT ROW 7.76 COL 2.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Cash/Check", "C":U,
"in Account", "A":U,
"Bank Order", "B":U,
"Credit Card", "K":U
          SIZE 17 BY 3.24
     SUBFYL.FC_Fixed AT ROW 8.62 COL 64.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 20 BY 1
     SUBFYL.LC_Fixed AT ROW 8.62 COL 95.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 20 BY 1
     SUBFYL.FC_Stamps AT ROW 9.62 COL 64.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.LC_Stamps AT ROW 9.62 COL 95.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.FC_Tax AT ROW 10.62 COL 64.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.LC_Tax AT ROW 10.62 COL 95.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.FC_Total AT ROW 11.62 COL 64.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     SUBFYL.LC_Total AT ROW 11.62 COL 95.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.FC_StpCost AT ROW 12.62 COL 64.2 COLON-ALIGNED
          LABEL "Stamps/Cost"
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.LC_StpCost AT ROW 12.62 COL 95.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.FC_TaxCost AT ROW 13.62 COL 64.2 COLON-ALIGNED
          LABEL "Tax/Cost"
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.LC_TaxCost AT ROW 13.62 COL 95.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.FC_ExtraStamps AT ROW 14.71 COL 64.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     SUBFYL.LC_ExtraStamps AT ROW 14.71 COL 95.2 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     Bn_FindLast AT ROW 16.43 COL 44.2
     Btn_OK AT ROW 17.33 COL 113.6
     iSubSerNo AT ROW 17.67 COL 42.2 COLON-ALIGNED
     SUBFYL.Is_Issued AT ROW 18 COL 84
          VIEW-AS TOGGLE-BOX
          SIZE 11.2 BY .81
     Btn_Cancel AT ROW 18.57 COL 113.6
     SUBFYL.Cur_Code AT ROW 4.76 COL 79 COLON-ALIGNED
          LABEL "in Original C/Y"
           VIEW-AS TEXT 
          SIZE 6.8 BY .62
     IMAGE-1 AT ROW 12.86 COL 1
     "in Loca C/Y" VIEW-AS TEXT
          SIZE 12.8 BY .62 AT ROW 4.76 COL 97.4
     SPACE(19.19) SKIP(14.61)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Developer Subscription Edit..."
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
   Temp-Tables and Buffers:
      TABLE: B-SUBFYL B "?" ? ims SUBFYL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn_FindLast IN FRAME Dialog-Frame
   6                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.Cur_Code IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.Endors_No IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.Expiry IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Charges IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Cost IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.FC_ExtraStamps IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Fixed IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Net IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Stamps IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.FC_StpCost IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Tax IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.FC_TaxCost IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.FC_Total IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.Inception IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.Issued IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN iSubSerNo IN FRAME Dialog-Frame
   NO-ENABLE 6                                                          */
/* SETTINGS FOR TOGGLE-BOX SUBFYL.Is_Issued IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Charges IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Cost IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.LC_ExtraStamps IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Fixed IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Net IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Stamps IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.LC_StpCost IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Tax IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.LC_TaxCost IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.LC_Total IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET SUBFYL.Pay_Mode IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.PIN IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.Policy_No IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.Pol_SerNo IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SUBFYL.Product IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN SUBFYL.Sub_SerNo IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR RADIO-SET SUBFYL.Sub_Status IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN SUBFYL.Sub_Type IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Developer Subscription Edit... */
DO:
   APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_FindLast
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_FindLast Dialog-Frame
ON CHOOSE OF Bn_FindLast IN FRAME Dialog-Frame /* Set Last */
DO:
   FIND LAST B-SUBFYL USE-INDEX SUBSER EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE B-SUBFYL THEN DO:
      ASSIGN iSubSerno = B-SUBFYL.Sub_SerNo + 1.
      FIND CURRENT SUBFYL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE SUBFYL THEN DO:
         ASSIGN SUBFYL.Sub_SerNo = iSubSerNo.
         FIND CURRENT SUBFYL NO-LOCK NO-ERROR.
      END.
      DISPLAY SUBFYL.Sub_SerNo iSubSerno WITH FRAME Dialog-Frame.
      MESSAGE "Done!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   ELSE DO:
      MESSAGE "SUBFYL is Locked!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* OK */
DO:
   FIND CURRENT SUBFYL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE SUBFYL THEN DO:
      ASSIGN {&LIST-2}.
      FIND CURRENT SUBFYL NO-LOCK NO-ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
IF NOT GL_Develop THEN RETURN "".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN enable_UI.
   IF GC_UserID <> "NABIL" THEN DO:
      HIDE {&LIST-6} IN FRAME Dialog-Frame.
   END.
   ASSIGN IMAGE-1:TOOLTIP = "Watch it " + GC_UserID + "! What you're doing is Extremely DANGEREOUS...".
   WAIT-FOR CHOOSE OF Btn_Cancel 
         OR CHOOSE OF Btn_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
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
  DISPLAY iSubSerNo 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE SUBFYL THEN 
    DISPLAY SUBFYL.Product SUBFYL.Policy_No SUBFYL.Sub_Type SUBFYL.Endors_No 
          SUBFYL.Sub_SerNo SUBFYL.Inception SUBFYL.Pol_SerNo SUBFYL.Expiry 
          SUBFYL.Issued SUBFYL.FC_Net SUBFYL.LC_Net SUBFYL.PIN SUBFYL.FC_Charges 
          SUBFYL.LC_Charges SUBFYL.Sub_Status SUBFYL.FC_Cost SUBFYL.LC_Cost 
          SUBFYL.Pay_Mode SUBFYL.FC_Fixed SUBFYL.LC_Fixed SUBFYL.FC_Stamps 
          SUBFYL.LC_Stamps SUBFYL.FC_Tax SUBFYL.LC_Tax SUBFYL.FC_Total 
          SUBFYL.LC_Total SUBFYL.FC_StpCost SUBFYL.LC_StpCost SUBFYL.FC_TaxCost 
          SUBFYL.LC_TaxCost SUBFYL.FC_ExtraStamps SUBFYL.LC_ExtraStamps 
          SUBFYL.Is_Issued SUBFYL.Cur_Code 
      WITH FRAME Dialog-Frame.
  ENABLE SUBFYL.Policy_No SUBFYL.Inception SUBFYL.Pol_SerNo SUBFYL.Expiry 
         SUBFYL.Issued SUBFYL.FC_Net SUBFYL.LC_Net SUBFYL.PIN SUBFYL.FC_Charges 
         SUBFYL.LC_Charges SUBFYL.Sub_Status SUBFYL.FC_Cost SUBFYL.LC_Cost 
         SUBFYL.Pay_Mode SUBFYL.FC_Fixed SUBFYL.LC_Fixed SUBFYL.FC_Stamps 
         SUBFYL.LC_Stamps SUBFYL.FC_Tax SUBFYL.LC_Tax SUBFYL.FC_Total 
         SUBFYL.LC_Total SUBFYL.FC_StpCost SUBFYL.LC_StpCost SUBFYL.FC_TaxCost 
         SUBFYL.LC_TaxCost SUBFYL.FC_ExtraStamps SUBFYL.LC_ExtraStamps 
         Bn_FindLast Btn_OK SUBFYL.Is_Issued Btn_Cancel IMAGE-1 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

