&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-UNPAID FOR UNPAID.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
DEF PARAMETER BUFFER UNPAID FOR UNPAID.

DEF BUFFER ALPSUBS FOR ALPSUBS.
DEF VAR LL_ALPSUBS      AS LOG      NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS UNPAID.SerialNo UNPAID.Prm_Status ~
UNPAID.Policy_No UNPAID.ReferNo UNPAID.PIN UNPAID.PINSeq UNPAID.PaidDate ~
UNPAID.Agt_Code UNPAID.CollectorCode UNPAID.Col_Code UNPAID.TotalFC ~
UNPAID.TotalLC UNPAID.PaidFC UNPAID.PaidLC UNPAID.UnclearedFC ~
UNPAID.UnclearedLC UNPAID.Discount UNPAID.AddDiscountFC ~
UNPAID.AddDiscountLC UNPAID.InterestFC UNPAID.InterestLC ~
UNPAID.LinkReferCode UNPAID.LinkSerialNo 
&Scoped-define ENABLED-TABLES UNPAID
&Scoped-define FIRST-ENABLED-TABLE UNPAID
&Scoped-Define ENABLED-OBJECTS Btn_OK Btn_Cancel IMAGE-1 
&Scoped-Define DISPLAYED-FIELDS UNPAID.ReferCode UNPAID.SerialNo ~
UNPAID.Prm_Status UNPAID.DueDate UNPAID.Product UNPAID.Policy_No ~
UNPAID.ReferNo UNPAID.PIN UNPAID.PINSeq UNPAID.PaidDate UNPAID.Agt_Code ~
UNPAID.CollectorCode UNPAID.Col_Code UNPAID.TotalFC UNPAID.TotalLC ~
UNPAID.PaidFC UNPAID.PaidLC UNPAID.UnclearedFC UNPAID.UnclearedLC ~
UNPAID.Discount UNPAID.AddDiscountFC UNPAID.AddDiscountLC UNPAID.InterestFC ~
UNPAID.InterestLC UNPAID.LinkReferCode UNPAID.LinkSerialNo UNPAID.Cur_Code 
&Scoped-define DISPLAYED-TABLES UNPAID
&Scoped-define FIRST-DISPLAYED-TABLE UNPAID


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 Bn_Changesub 
&Scoped-define List-2 UNPAID.SerialNo UNPAID.Prm_Status UNPAID.Policy_No ~
UNPAID.ReferNo UNPAID.PIN UNPAID.PINSeq UNPAID.PaidDate UNPAID.Agt_Code ~
UNPAID.CollectorCode UNPAID.Col_Code UNPAID.TotalFC UNPAID.TotalLC ~
UNPAID.PaidFC UNPAID.PaidLC UNPAID.UnclearedFC UNPAID.UnclearedLC ~
UNPAID.Discount UNPAID.AddDiscountFC UNPAID.AddDiscountLC UNPAID.InterestFC ~
UNPAID.InterestLC UNPAID.LinkReferCode UNPAID.LinkSerialNo 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Changesub 
     LABEL "Subscription for ALP":L 
     SIZE 23.6 BY 1.14 TOOLTIP "Subscription for ALP"
     FONT 4.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "OK" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE IMAGE IMAGE-1
     FILENAME "gui\advisor":U
     SIZE 31.4 BY 6.91.

DEFINE RECTANGLE RECT-148
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 46.8 BY 1.57.

DEFINE RECTANGLE RECT-149
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 77 BY 7.86.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     UNPAID.ReferCode AT ROW 1.1 COL 11 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
     UNPAID.SerialNo AT ROW 1.1 COL 23.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 19 BY 1
     UNPAID.Prm_Status AT ROW 1.33 COL 83.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Unpaid", "U":U,
"Waiting", "W":U,
"Paid", "P":U,
"Cancelled", "C":U
          SIZE 14.4 BY 3.19
     UNPAID.DueDate AT ROW 1.57 COL 55.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     UNPAID.Product AT ROW 2.24 COL 11 COLON-ALIGNED
          LABEL "Policy no"
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
          FGCOLOR 0 
     UNPAID.Policy_No AT ROW 2.24 COL 23.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 19 BY 1
          FGCOLOR 12 
     UNPAID.ReferNo AT ROW 3.38 COL 11 COLON-ALIGNED FORMAT ">>>,>>>,>>9"
          VIEW-AS FILL-IN 
          SIZE 19.2 BY 1
          FGCOLOR 12 
     UNPAID.PIN AT ROW 4.48 COL 11 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 19.4 BY 1
          BGCOLOR 15 FGCOLOR 12 
     UNPAID.PINSeq AT ROW 4.52 COL 42 COLON-ALIGNED
          LABEL "A/c Seq" FORMAT "999"
          VIEW-AS FILL-IN 
          SIZE 6.6 BY 1
     UNPAID.PaidDate AT ROW 4.76 COL 81.8 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 17 BY 1
     UNPAID.Agt_Code AT ROW 5.57 COL 11 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
     UNPAID.CollectorCode AT ROW 6.67 COL 11 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
     UNPAID.Col_Code AT ROW 7.86 COL 11 COLON-ALIGNED
          LABEL "Col"
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
     UNPAID.TotalFC AT ROW 8 COL 47.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Total Due"
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     UNPAID.TotalLC AT ROW 8 COL 78.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     UNPAID.PaidFC AT ROW 9.14 COL 47.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Paid Amount"
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     UNPAID.PaidLC AT ROW 9.14 COL 78.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     UNPAID.UnclearedFC AT ROW 10.29 COL 47.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Uncleared"
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     UNPAID.UnclearedLC AT ROW 10.29 COL 78.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     UNPAID.Discount AT ROW 11.43 COL 47.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     UNPAID.AddDiscountFC AT ROW 12.52 COL 47.8 COLON-ALIGNED
          LABEL "Stl. Discount"
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     UNPAID.AddDiscountLC AT ROW 12.52 COL 78.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     UNPAID.InterestFC AT ROW 13.86 COL 47.8 COLON-ALIGNED
          LABEL "Interest"
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
     UNPAID.InterestLC AT ROW 13.86 COL 78.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     UNPAID.LinkReferCode AT ROW 15.67 COL 61.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Reference"
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
     UNPAID.LinkSerialNo AT ROW 15.67 COL 74.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 19 BY 1
     Bn_Changesub AT ROW 17.14 COL 38.2 HELP
          "Change Subscription for ALP"
     Btn_OK AT ROW 17.19 COL 80.8
     Btn_Cancel AT ROW 17.19 COL 96.6
     UNPAID.Cur_Code AT ROW 7.29 COL 63.2 COLON-ALIGNED
          LABEL "in Original C/Y"
           VIEW-AS TEXT 
          SIZE 8.8 BY .62
     RECT-148 AT ROW 15.38 COL 49.6
     RECT-149 AT ROW 7.62 COL 34.4
     IMAGE-1 AT ROW 11.48 COL 1
     " Link" VIEW-AS TEXT
          SIZE 5.6 BY .62 AT ROW 15.05 COL 50.6
     "in Local C/Y" VIEW-AS TEXT
          SIZE 13.6 BY .62 AT ROW 7.29 COL 80.6
     SPACE(17.59) SKIP(10.48)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Developer Unpaid Edit..."
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
   Temp-Tables and Buffers:
      TABLE: B-UNPAID B "?" ? ims UNPAID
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

/* SETTINGS FOR FILL-IN UNPAID.AddDiscountFC IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN UNPAID.AddDiscountLC IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN UNPAID.Agt_Code IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR BUTTON Bn_Changesub IN FRAME Dialog-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN UNPAID.CollectorCode IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN UNPAID.Col_Code IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN UNPAID.Cur_Code IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN UNPAID.Discount IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN UNPAID.DueDate IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN UNPAID.InterestFC IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN UNPAID.InterestLC IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN UNPAID.LinkReferCode IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN UNPAID.LinkSerialNo IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN UNPAID.PaidDate IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN UNPAID.PaidFC IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN UNPAID.PaidLC IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN UNPAID.PIN IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN UNPAID.PINSeq IN FRAME Dialog-Frame
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN UNPAID.Policy_No IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET UNPAID.Prm_Status IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN UNPAID.Product IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RECTANGLE RECT-148 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-149 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN UNPAID.ReferCode IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN UNPAID.ReferNo IN FRAME Dialog-Frame
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN UNPAID.SerialNo IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN UNPAID.TotalFC IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN UNPAID.TotalLC IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN UNPAID.UnclearedFC IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN UNPAID.UnclearedLC IN FRAME Dialog-Frame
   2                                                                    */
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
ON ENTRY OF FRAME Dialog-Frame /* Developer Unpaid Edit... */
DO:
  FIND ALPSUBS WHERE ALPSUBS.ReferCode  = UNPAID.ReferCode 
                 AND ALPSUBS.SerialNo   = UNPAID.SerialNo  
               NO-LOCK NO-ERROR.
  ASSIGN LL_ALPSUBS = (AVAILABLE ALPSUBS).
         Bn_Changesub:SENSITIVE = (LL_ALPSUBS AND GL_DEVELOP).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Developer Unpaid Edit... */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Changesub
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Changesub Dialog-Frame
ON CHOOSE OF Bn_Changesub IN FRAME Dialog-Frame /* Subscription for ALP */
DO:
    IF GL_Develop AND LL_ALPSUBS THEN DO:
      RUN insur\U-ALPSUBS.w (BUFFER ALPSUBS).
    END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* OK */
DO:
   IF UNPAID.LinkReferCode:SCREEN-VALUE <> "" THEN DO:
      FIND B-UNPAID WHERE B-UNPAID.ReferCode = UNPAID.LinkReferCode:SCREEN-VALUE
                      AND B-UNPAID.SerialNo  = INTEGER(UNPAID.LinkSerialNo:SCREEN-VALUE) NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-UNPAID THEN DO:
         MESSAGE "Could Not Find Link Record!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
   END.
   FIND CURRENT UNPAID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE UNPAID THEN DO:
      ASSIGN {&LIST-2}.
      FIND CURRENT UNPAID NO-LOCK NO-ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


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
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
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
  IF AVAILABLE UNPAID THEN 
    DISPLAY UNPAID.ReferCode UNPAID.SerialNo UNPAID.Prm_Status UNPAID.DueDate 
          UNPAID.Product UNPAID.Policy_No UNPAID.ReferNo UNPAID.PIN 
          UNPAID.PINSeq UNPAID.PaidDate UNPAID.Agt_Code UNPAID.CollectorCode 
          UNPAID.Col_Code UNPAID.TotalFC UNPAID.TotalLC UNPAID.PaidFC 
          UNPAID.PaidLC UNPAID.UnclearedFC UNPAID.UnclearedLC UNPAID.Discount 
          UNPAID.AddDiscountFC UNPAID.AddDiscountLC UNPAID.InterestFC 
          UNPAID.InterestLC UNPAID.LinkReferCode UNPAID.LinkSerialNo 
          UNPAID.Cur_Code 
      WITH FRAME Dialog-Frame.
  ENABLE UNPAID.SerialNo UNPAID.Prm_Status UNPAID.Policy_No UNPAID.ReferNo 
         UNPAID.PIN UNPAID.PINSeq UNPAID.PaidDate UNPAID.Agt_Code 
         UNPAID.CollectorCode UNPAID.Col_Code UNPAID.TotalFC UNPAID.TotalLC 
         UNPAID.PaidFC UNPAID.PaidLC UNPAID.UnclearedFC UNPAID.UnclearedLC 
         UNPAID.Discount UNPAID.AddDiscountFC UNPAID.AddDiscountLC 
         UNPAID.InterestFC UNPAID.InterestLC UNPAID.LinkReferCode 
         UNPAID.LinkSerialNo Btn_OK Btn_Cancel IMAGE-1 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

