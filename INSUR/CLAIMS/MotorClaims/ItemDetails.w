&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE T-CLAIMITEM NO-UNDO LIKE CLAIMITEM
       Field ItemDesc as char
       Field Name     as char
       field Order    as int
       Field Sequence as int
       Field T-Os  as dec
       Field CanDupl as log
       field Deduct  as dec
       Index I-Index ClaimSerno
       CoverClass ClaimantType ClaimantNo
       Index B-Index Claimserno coverclass
       Item ClaimantType ClaimantNo
       index Seq Sequence
       .


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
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
/*          This .W file was created with the Progress AppBuilder.       */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN

DEF INPUT        PARAM PI_Sequence   AS INT  NO-UNDO.
DEF INPUT        PARAM PC_Code       AS CHAR NO-UNDO.
DEF INPUT        PARAM PC_Action     AS CHAR NO-UNDO.
&ELSE
DEF VAR PC_Action       AS CHAR NO-UNDO.
DEF VAR PC_Code         AS CHAR NO-UNDO.
DEF VAR PI_ClaimSerNo   AS INT  NO-UNDO.

FIND CLAIMS WHERE CLAIMS.Sub_Journal = "02"
              AND CLAIMS.ClaimYear = 2002
              AND CLAIMS.ClaimNo = 110080 NO-ERROR.

ASSIGN PC_Action = "Edit"
       PI_ClaimSerNo = CLAIMS.ClaimSerNo.
{incl\UIBisRun.i}
&ENDIF
/* Local Variable Definitions ---                                       */

DEF SHARED TEMP-TABLE T-ItemDesc
    FIELD T-ItmCode  AS CHAR 
    FIELD T-ItmDesc  AS CHAR
    FIELD T-Order    AS INT 
    FIELD T-CanDupl  AS LOG 
    INDEX I-index T-ItmCode.

DEF VAR I            AS INT  NO-UNDO.
DEF VAR LC_ItemCodes AS CHAR NO-UNDO.
DEF VAR LC_Required  AS CHAR EXTENT 20 NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_DONE B_Cancel 
&Scoped-Define DISPLAYED-OBJECTS Date-In Date-Out Li_DrPin LC_Name ~
LC_MedicalAct LC_Details LC_Address 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Cancel DEFAULT 
     IMAGE-UP FILE "icons/close_u.bmp":U
     IMAGE-DOWN FILE "icons/close_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/close_h.bmp":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.38.

DEFINE BUTTON B_DONE DEFAULT 
     IMAGE-UP FILE "icons/save_u.bmp":U
     IMAGE-DOWN FILE "icons/save_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/save_h.bmp":U
     LABEL "OK":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Address AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 200 SCROLLBAR-VERTICAL
     SIZE 78 BY 2.14
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Details AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 200 SCROLLBAR-VERTICAL
     SIZE 78 BY 2.14
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Date-In AS DATE FORMAT "99/99/9999":U 
     LABEL "Date In" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Date-Out AS DATE FORMAT "99/99/9999":U 
     LABEL "Date Out" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_MedicalAct AS CHARACTER FORMAT "X(256)":U 
     LABEL "Med-Act" 
     VIEW-AS FILL-IN 
     SIZE 62.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Name AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 48.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_DrPin AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Physician PIN" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-173
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 1.57.

DEFINE RECTANGLE RECT-174
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 9.71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     B_DONE AT ROW 1.19 COL 69.8 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 1.19 COL 75.8 HELP
          "Abort Update & Exit"
     Date-In AT ROW 2.76 COL 16.6 COLON-ALIGNED
     Date-Out AT ROW 2.76 COL 49 COLON-ALIGNED
     Li_DrPin AT ROW 3.86 COL 16.6 COLON-ALIGNED
     LC_Name AT ROW 3.86 COL 30.8 COLON-ALIGNED NO-LABEL
     LC_MedicalAct AT ROW 4.95 COL 16.6 COLON-ALIGNED
     LC_Details AT ROW 6.86 COL 3.2 NO-LABEL
     LC_Address AT ROW 9.91 COL 3.2 NO-LABEL
     RECT-173 AT ROW 1.1 COL 1.8
     RECT-174 AT ROW 2.57 COL 1.8
     "ITEM DETAILS" VIEW-AS TEXT
          SIZE 23.4 BY 1.1 AT ROW 1.33 COL 31.6
          FGCOLOR 1 FONT 23
     " Details" VIEW-AS TEXT
          SIZE 8.2 BY .67 AT ROW 6.24 COL 3.2
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " Address" VIEW-AS TEXT
          SIZE 9.4 BY .67 AT ROW 9.29 COL 3.2
          BGCOLOR 0 FGCOLOR 15 FONT 4
     SPACE(71.19) SKIP(2.60)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Item Details".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-CLAIMITEM T "SHARED" NO-UNDO ims CLAIMITEM
      ADDITIONAL-FIELDS:
          Field ItemDesc as char
          Field Name     as char
          field Order    as int
          Field Sequence as int
          Field T-Os  as dec
          Field CanDupl as log
          field Deduct  as dec
          Index I-Index ClaimSerno
          CoverClass ClaimantType ClaimantNo
          Index B-Index Claimserno coverclass
          Item ClaimantType ClaimantNo
          index Seq Sequence
          
      END-FIELDS.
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

/* SETTINGS FOR FILL-IN Date-In IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Date-Out IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR LC_Address IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       LC_Address:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

/* SETTINGS FOR EDITOR LC_Details IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       LC_Details:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

/* SETTINGS FOR FILL-IN LC_MedicalAct IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Name IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Li_DrPin IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-173 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-174 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON END-ERROR OF FRAME Dialog-Frame /* Item Details */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON GO OF FRAME Dialog-Frame /* Item Details */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Item Details */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel Dialog-Frame
ON CHOOSE OF B_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DONE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DONE Dialog-Frame
ON CHOOSE OF B_DONE IN FRAME Dialog-Frame /* OK */
DO:
  IF PC_Action = "View" THEN RETURN "".
  RUN SaveRecord.
  IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "An Error occured while processing! " SKIP(1)
              "Record was not saved !" 
          VIEW-AS ALERT-BOX ERROR.
      RETURN "".
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Date-In
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Date-In Dialog-Frame
ON LEAVE OF Date-In IN FRAME Dialog-Frame /* Date In */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Date-Out
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Date-Out Dialog-Frame
ON LEAVE OF Date-Out IN FRAME Dialog-Frame /* Date Out */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Address
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Address Dialog-Frame
ON LEAVE OF LC_Address IN FRAME Dialog-Frame
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Details
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Details Dialog-Frame
ON LEAVE OF LC_Details IN FRAME Dialog-Frame
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_MedicalAct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_MedicalAct Dialog-Frame
ON LEAVE OF LC_MedicalAct IN FRAME Dialog-Frame /* Med-Act */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_DrPin
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_DrPin Dialog-Frame
ON HELP OF Li_DrPin IN FRAME Dialog-Frame /* Physician PIN */
DO:
  DEF VAR LC_RETURN AS CHAR NO-UNDO.
  RUN help\Persons.w(TRUE, "", INPUT-OUTPUT LC_RETURN).

  IF LC_RETURN <> "" THEN DO:
     IF NUM-ENTRIES(LC_RETURN) > 1 THEN
         ASSIGN SELF:SCREEN-VALUE = ENTRY(1,LC_RETURN)
                LC_Name:SCREEN-VALUE = ENTRY(2,LC_RETURN).
     ELSE
        ASSIGN SELF:SCREEN-VALUE = LC_RETURN.    
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_DrPin Dialog-Frame
ON LEAVE OF Li_DrPin IN FRAME Dialog-Frame /* Physician PIN */
DO:
  ASSIGN {&Self-Name}.
 
  FIND Persons WHERE Persons.Pin = Li_DrPin NO-LOCK NO-ERROR.
  IF AVAIL Persons THEN DO:
      ASSIGN LC_Name:SCREEN-VALUE = Persons.FirstName + " " + Persons.Father + " " + Persons.Family.
  END.
  ELSE DO:
     APPLY "HELP" TO SELF.
     RETURN NO-APPLY.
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
  RUN SetFrame.
  WAIT-FOR CHOOSE OF b_done OR CHOOSE OF B_Cancel.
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
  DISPLAY Date-In Date-Out Li_DrPin LC_Name LC_MedicalAct LC_Details LC_Address 
      WITH FRAME Dialog-Frame.
  ENABLE B_DONE B_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord Dialog-Frame 
PROCEDURE SaveRecord :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
    FIND T-ClaimItem WHERE T-ClaimItem.Sequence = PI_Sequence NO-ERROR.
    IF NOT AVAIL T-ClaimItem THEN RETURN "Error".
    ASSIGN T-ClaimItem.Date-In      = DATE-IN
           T-ClaimItem.Date-Out     = DATE-OUT
           T-ClaimItem.Details      = LC_Details
           T-ClaimItem.Address      = LC_Address
           T-ClaimItem.Medical_Act  = LC_MedicalAct
           T-ClaimItem.PhysicianPin = Li_DrPin.

END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Dialog-Frame 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:

    FIND T-ClaimItem WHERE T-ClaimItem.Sequence = PI_Sequence NO-LOCK NO-ERROR.
    IF NOT AVAIL T-ClaimItem THEN RETURN "Error".
    ASSIGN DATE-IN        =    T-ClaimItem.Date-In     
           DATE-OUT       =    T-ClaimItem.Date-Out    
           LC_Details     =    T-ClaimItem.Details     
           LC_Address     =    T-ClaimItem.Address     
           LC_MedicalAct  =    T-ClaimItem.Medical_Act 
           Li_DrPin       =    T-ClaimItem.PhysicianPin.
    DISP DATE-IN       DATE-OUT     LC_Details   LC_Address   LC_MedicalAct Li_DrPin     .

    IF PC_Action = "View" THEN RETURN "".

    FOR EACH T-ItemDesc NO-LOCK:
        ASSIGN LC_ItemCodes = LC_ItemCodes + "," + T-ItemDesc.T-ItmCode.
    END.
    ASSIGN LC_ItemCodes = SUBSTR(LC_ItemCodes,2).

    DO I = 1 TO NUM-ENTRIES(LC_ItemCodes):
        FIND Codes WHERE Codes.Tbl_Name = "_MotorClaimsReq" 
                     AND Codes.CODE     = ENTRY(I,LC_ItemCodes) NO-LOCK NO-ERROR.
        IF AVAIL Codes  THEN DO :
            ASSIGN LC_Required[i] = LC_Required[i] + "," +  Codes.Eng_Full.
        END.
    END.

    DO i = 1 TO NUM-ENTRIES(LC_ItemCodes):
        IF LC_Required[i] <> "" THEN ASSIGN LC_Required[i] = SUBSTR(LC_Required[i],2).
    END.
   
    ASSIGN I = LOOKUP(PC_Code,LC_ItemCodes)
           LC_Details:SENSITIVE      = (PC_Action = "Add" AND LOOKUP("Details",LC_Required[I])     > 0 ) 
           LC_Details:READ-ONLY      = NOT(PC_Action = "Add" AND LOOKUP("Details",LC_Required[I])     > 0 )  
           Date-In:SENSITIVE         = (PC_Action = "Add" AND LOOKUP("Date-In",LC_Required[I])     > 0 ) 
           Date-Out:SENSITIVE        = (PC_Action = "Add" AND LOOKUP("Date-Out",LC_Required[I])    > 0 ) 
           Li_DrPin:SENSITIVE        = (PC_Action = "Add" AND LOOKUP("Physician",LC_Required[I])   > 0 ) 
           Lc_MedicalAct:SENSITIVE   = (PC_Action = "Add" AND LOOKUP("Medical Act",LC_Required[I]) > 0 ) 
           LC_Address:SENSITIVE      = (PC_Action = "Add" AND LOOKUP("Address",LC_Required[I])     > 0 ) 
           LC_Address:READ-ONLY      = NOT(PC_Action = "Add" AND LOOKUP("Address",LC_Required[I])     > 0 )  .
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

