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
DEF PARAMETER BUFFER ALPSUBS FOR ALPSUBS.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS ALPSUBS.SerialNo ALPSUBS.Policy_No ~
ALPSUBS.AgencyNo ALPSUBS.Issu_Type ALPSUBS.Pol_SerNo ALPSUBS.Endors_No ~
ALPSUBS.Prem_no ALPSUBS.Cur_Code ALPSUBS.Inception ALPSUBS.Issued ~
ALPSUBS.Cr_acc_done ALPSUBS.Pol_year ALPSUBS.InsAge ALPSUBS.Sub_Status ~
ALPSUBS.Status_date ALPSUBS.Rsk_Prm ALPSUBS.Aloc_amt ALPSUBS.Fees_bank ~
ALPSUBS.Fees_ins ALPSUBS.Acq_Bank ALPSUBS.Acq_Ins ALPSUBS.Fundcode ~
ALPSUBS.POL_ACC_NO ALPSUBS.CPT_REF 
&Scoped-define ENABLED-TABLES ALPSUBS
&Scoped-define FIRST-ENABLED-TABLE ALPSUBS
&Scoped-Define ENABLED-OBJECTS Btn_OK Btn_Cancel IMAGE-1 
&Scoped-Define DISPLAYED-FIELDS ALPSUBS.ReferCode ALPSUBS.SerialNo ~
ALPSUBS.Policy_No ALPSUBS.Product ALPSUBS.AgencyNo ALPSUBS.Issu_Type ~
ALPSUBS.Pol_SerNo ALPSUBS.Endors_No ALPSUBS.Prem_no ALPSUBS.Cur_Code ~
ALPSUBS.Inception ALPSUBS.Issued ALPSUBS.Cr_acc_done ALPSUBS.Pol_year ~
ALPSUBS.InsAge ALPSUBS.Sub_Status ALPSUBS.Status_date ALPSUBS.Rsk_Prm ~
ALPSUBS.Aloc_amt ALPSUBS.Fees_bank ALPSUBS.Fees_ins ALPSUBS.Acq_Bank ~
ALPSUBS.Acq_Ins ALPSUBS.Fundcode ALPSUBS.POL_ACC_NO ALPSUBS.CPT_REF 
&Scoped-define DISPLAYED-TABLES ALPSUBS
&Scoped-define FIRST-DISPLAYED-TABLE ALPSUBS


/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 ALPSUBS.ReferCode ALPSUBS.SerialNo ALPSUBS.Policy_No ~
ALPSUBS.Product ALPSUBS.AgencyNo ALPSUBS.Issu_Type ALPSUBS.Pol_SerNo ~
ALPSUBS.Endors_No ALPSUBS.Prem_no ALPSUBS.Cur_Code ALPSUBS.Inception ~
ALPSUBS.Issued ALPSUBS.Cr_acc_done ALPSUBS.Pol_year ALPSUBS.InsAge ~
ALPSUBS.Sub_Status ALPSUBS.Status_date ALPSUBS.Rsk_Prm ALPSUBS.Aloc_amt ~
ALPSUBS.Fees_bank ALPSUBS.Fees_ins ALPSUBS.Acq_Bank ALPSUBS.Acq_Ins ~
ALPSUBS.Fundcode ALPSUBS.POL_ACC_NO ALPSUBS.CPT_REF 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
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


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     ALPSUBS.ReferCode AT ROW 1.38 COL 13 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 10.2 BY 1
     ALPSUBS.SerialNo AT ROW 1.38 COL 25 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 17.4 BY 1
     ALPSUBS.Policy_No AT ROW 2.62 COL 25 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 13.2 BY 1
     ALPSUBS.Product AT ROW 2.62 COL 13 COLON-ALIGNED
          LABEL "Policy No"
          VIEW-AS FILL-IN 
          SIZE 9.2 BY 1
     ALPSUBS.AgencyNo AT ROW 3.91 COL 13 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6.2 BY 1
     ALPSUBS.Issu_Type AT ROW 3.81 COL 32.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1
     ALPSUBS.Pol_SerNo AT ROW 5.14 COL 13 COLON-ALIGNED
          LABEL "Polserno"
          VIEW-AS FILL-IN 
          SIZE 17.4 BY 1
     ALPSUBS.Endors_No AT ROW 6.38 COL 13 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 13.2 BY 1
     ALPSUBS.Prem_no AT ROW 7.62 COL 13 COLON-ALIGNED
          LABEL "Premium #"
          VIEW-AS FILL-IN 
          SIZE 6.2 BY 1
     ALPSUBS.Cur_Code AT ROW 8.81 COL 13 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6.8 BY 1
     ALPSUBS.Inception AT ROW 1.24 COL 59 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16 BY 1
     ALPSUBS.Issued AT ROW 2.57 COL 59 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16 BY 1
     ALPSUBS.Cr_acc_done AT ROW 3.91 COL 65.8 COLON-ALIGNED
          LABEL "Actg done?"
          VIEW-AS FILL-IN 
          SIZE 9.2 BY 1
     ALPSUBS.Pol_year AT ROW 1.19 COL 82 COLON-ALIGNED
          LABEL "Year"
          VIEW-AS FILL-IN 
          SIZE 7.8 BY 1
     ALPSUBS.InsAge AT ROW 2.57 COL 83.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6.2 BY 1
     ALPSUBS.Sub_Status AT ROW 1.71 COL 96.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Unpaid", "U":U,
"Waiting", "W":U,
"Paid", "P":U,
"Cancelled", "C":U,
"Born Dead", "D":U,
"Paid then Cancelled", "Q":U
          SIZE 25.8 BY 4.86
     ALPSUBS.Status_date AT ROW 6.81 COL 99.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 16 BY 1
     ALPSUBS.Rsk_Prm AT ROW 8.71 COL 45.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 25.8 BY 1
     ALPSUBS.Aloc_amt AT ROW 10 COL 45.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 25.8 BY 1
     ALPSUBS.Fees_bank AT ROW 11.33 COL 45.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 25.8 BY 1
     ALPSUBS.Fees_ins AT ROW 12.62 COL 45.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 25.8 BY 1
     ALPSUBS.Acq_Bank AT ROW 8.71 COL 94.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 25.8 BY 1
     ALPSUBS.Acq_Ins AT ROW 10 COL 94.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 25.8 BY 1
     ALPSUBS.Fundcode AT ROW 13.95 COL 45.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 75.4 BY 1
     ALPSUBS.POL_ACC_NO AT ROW 15.14 COL 45.6 COLON-ALIGNED
          LABEL "Policy Acc." FORMAT "X(250)"
          VIEW-AS FILL-IN 
          SIZE 32 BY 1
     ALPSUBS.CPT_REF AT ROW 16.33 COL 45.6 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 32 BY 1
     Btn_OK AT ROW 17.19 COL 89.4
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE .

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     Btn_Cancel AT ROW 17.19 COL 105.2
     IMAGE-1 AT ROW 11.48 COL 1
     SPACE(91.99) SKIP(0.00)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Developer ALPSUBS Edit..."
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
   Custom                                                               */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN ALPSUBS.Acq_Bank IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Acq_Ins IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.AgencyNo IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Aloc_amt IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.CPT_REF IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Cr_acc_done IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ALPSUBS.Cur_Code IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Endors_No IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Fees_bank IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Fees_ins IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Fundcode IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Inception IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.InsAge IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Issued IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Issu_Type IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Policy_No IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.POL_ACC_NO IN FRAME Dialog-Frame
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN ALPSUBS.Pol_SerNo IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ALPSUBS.Pol_year IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ALPSUBS.Prem_no IN FRAME Dialog-Frame
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN ALPSUBS.Product IN FRAME Dialog-Frame
   NO-ENABLE 2 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN ALPSUBS.ReferCode IN FRAME Dialog-Frame
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN ALPSUBS.Rsk_Prm IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.SerialNo IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN ALPSUBS.Status_date IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR RADIO-SET ALPSUBS.Sub_Status IN FRAME Dialog-Frame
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
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Developer ALPSUBS Edit... */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* OK */
DO:
   IF ALPSUBS.ReferCode:SCREEN-VALUE = "" AND ALPSUBS.SerialNo:SCREEN-VALUE = "" THEN DO:
      MESSAGE "Index For Alpsubs Is Empty".
      RETURN NO-APPLY.
   END.
   FIND CURRENT ALPSUBS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE ALPSUBS THEN DO:
      ASSIGN {&LIST-2}.
      FIND CURRENT ALPSUBS NO-LOCK NO-ERROR.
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
  IF AVAILABLE ALPSUBS THEN 
    DISPLAY ALPSUBS.ReferCode ALPSUBS.SerialNo ALPSUBS.Policy_No ALPSUBS.Product 
          ALPSUBS.AgencyNo ALPSUBS.Issu_Type ALPSUBS.Pol_SerNo ALPSUBS.Endors_No 
          ALPSUBS.Prem_no ALPSUBS.Cur_Code ALPSUBS.Inception ALPSUBS.Issued 
          ALPSUBS.Cr_acc_done ALPSUBS.Pol_year ALPSUBS.InsAge ALPSUBS.Sub_Status 
          ALPSUBS.Status_date ALPSUBS.Rsk_Prm ALPSUBS.Aloc_amt ALPSUBS.Fees_bank 
          ALPSUBS.Fees_ins ALPSUBS.Acq_Bank ALPSUBS.Acq_Ins ALPSUBS.Fundcode 
          ALPSUBS.POL_ACC_NO ALPSUBS.CPT_REF 
      WITH FRAME Dialog-Frame.
  ENABLE ALPSUBS.SerialNo ALPSUBS.Policy_No ALPSUBS.AgencyNo ALPSUBS.Issu_Type 
         ALPSUBS.Pol_SerNo ALPSUBS.Endors_No ALPSUBS.Prem_no ALPSUBS.Cur_Code 
         ALPSUBS.Inception ALPSUBS.Issued ALPSUBS.Cr_acc_done ALPSUBS.Pol_year 
         ALPSUBS.InsAge ALPSUBS.Sub_Status ALPSUBS.Status_date ALPSUBS.Rsk_Prm 
         ALPSUBS.Aloc_amt ALPSUBS.Fees_bank ALPSUBS.Fees_ins ALPSUBS.Acq_Bank 
         ALPSUBS.Acq_Ins ALPSUBS.Fundcode ALPSUBS.POL_ACC_NO ALPSUBS.CPT_REF 
         Btn_OK Btn_Cancel IMAGE-1 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

