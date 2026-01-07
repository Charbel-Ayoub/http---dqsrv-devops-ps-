&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-SMAMVI FOR SMAMVI.
DEFINE TEMP-TABLE T-SMAMVI LIKE SMAMVI.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*   File: insur\prod\AMIUpdate.w
  Purpose: Update SMA Record
*/
&SCOPED-DEFINE MAIN-TABLE       SMAMVI
&SCOPED-DEFINE MAIN-BUFFER      T-SMAMVI
&SCOPED-DEFINE SAVE-BUFFER      B-SMAMVI

{incl\sysvar.i}

/* Parameters Definitions ---                                           */
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
DEF PARAMETER BUFFER {&MAIN-TABLE} FOR {&MAIN-TABLE}.
&ELSE
FIND LAST {&MAIN-TABLE} NO-LOCK NO-ERROR.
{incl\UIBisRUN.i}
&ENDIF

DEF VAR LL_EditIssued AS LOG  NO-UNDO.
DEF VAR LL_3UWMember  AS LOG  NO-UNDO.
DEF VAR LC_LogMsg     AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS T-SMAMVI.DriverName T-SMAMVI.LicenseNo ~
T-SMAMVI.BrandName T-SMAMVI.BodyType T-SMAMVI.ChassisNo T-SMAMVI.MotorNo ~
T-SMAMVI.HorsePower 
&Scoped-define ENABLED-TABLES T-SMAMVI
&Scoped-define FIRST-ENABLED-TABLE T-SMAMVI
&Scoped-Define ENABLED-OBJECTS Cb_Plate F_Plate Btn_OK Btn_Cancel cWarning ~
IMAGE-1 
&Scoped-Define DISPLAYED-FIELDS T-SMAMVI.DriverName T-SMAMVI.LicenseNo ~
T-SMAMVI.BrandName T-SMAMVI.BodyType T-SMAMVI.ChassisNo T-SMAMVI.MotorNo ~
T-SMAMVI.HorsePower POLCOM.Policy_No POLCOM.PolicyName POLCOM.Product 
&Scoped-define DISPLAYED-TABLES T-SMAMVI POLCOM
&Scoped-define FIRST-DISPLAYED-TABLE T-SMAMVI
&Scoped-define SECOND-DISPLAYED-TABLE POLCOM
&Scoped-Define DISPLAYED-OBJECTS Cb_Plate F_Plate cWarning 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 T-SMAMVI.DriverName T-SMAMVI.LicenseNo ~
T-SMAMVI.BrandName T-SMAMVI.BodyType T-SMAMVI.ChassisNo T-SMAMVI.MotorNo ~
Cb_Plate F_Plate T-SMAMVI.HorsePower 
&Scoped-define List-3 T-SMAMVI.DriverName 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 11 BY 1
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE Cb_Plate AS CHARACTER FORMAT "X(256)":U 
     LABEL "Plate No" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 7.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cWarning AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 94.6 BY 4.57
     BGCOLOR 12 FGCOLOR 15 FONT 4 NO-UNDO.

DEFINE VARIABLE F_Plate AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 20.6 BY .91
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE IMAGE IMAGE-1
     FILENAME "gui\advisor":U
     SIZE 31.4 BY 6.91.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 127 BY 9.81.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     T-SMAMVI.DriverName AT ROW 8.71 COL 21.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 45 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     T-SMAMVI.LicenseNo AT ROW 9.81 COL 21.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 35 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAMVI.BrandName AT ROW 10.95 COL 21.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Vehicle Brand Name" FORMAT "X(30)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 45 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     T-SMAMVI.BodyType AT ROW 12.05 COL 21.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(10)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 35 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAMVI.ChassisNo AT ROW 13.19 COL 21.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(25)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 35 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     T-SMAMVI.MotorNo AT ROW 14.29 COL 21.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(25)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 35 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     Cb_Plate AT ROW 15.48 COL 21.2 COLON-ALIGNED
     F_Plate AT ROW 15.52 COL 29.2 COLON-ALIGNED NO-LABEL
     T-SMAMVI.HorsePower AT ROW 16.67 COL 21.2 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 6.2 BY 1
     Btn_OK AT ROW 6.81 COL 26
     Btn_Cancel AT ROW 5.91 COL 117.4
     POLCOM.Policy_No AT ROW 6 COL 50.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 13 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     POLCOM.PolicyName AT ROW 7.05 COL 42 COLON-ALIGNED
          LABEL "P/Holder"
          VIEW-AS FILL-IN 
          SIZE 84.4 BY 1 TOOLTIP "Policy Holder"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     cWarning AT ROW 1.14 COL 33.8 NO-LABEL
     POLCOM.Product AT ROW 6 COL 42 COLON-ALIGNED
          LABEL "Policy No"
          VIEW-AS FILL-IN 
          SIZE 8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 8
     RECT-70 AT ROW 8 COL 1.2
     IMAGE-1 AT ROW 1.14 COL 1.4
     SPACE(96.39) SKIP(10.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Motor Vehicle Subject Assured Update...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-SMAMVI B "?" ? ims SMAMVI
      TABLE: T-SMAMVI T "?" ? ims SMAMVI
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
   Custom                                                               */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN T-SMAMVI.BodyType IN FRAME MAIN-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN T-SMAMVI.BrandName IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR COMBO-BOX Cb_Plate IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN T-SMAMVI.ChassisNo IN FRAME MAIN-FRAME
   2 EXP-FORMAT                                                         */
ASSIGN 
       cWarning:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN T-SMAMVI.DriverName IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR FILL-IN F_Plate IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN T-SMAMVI.HorsePower IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN T-SMAMVI.LicenseNo IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN T-SMAMVI.MotorNo IN FRAME MAIN-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RECTANGLE RECT-70 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Motor Vehicle Subject Assured Update... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Motor Vehicle Subject Assured Update... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveRecord.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Cb_Plate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Cb_Plate MAIN-FRAME
ON VALUE-CHANGED OF Cb_Plate IN FRAME MAIN-FRAME /* Plate No */
DO:
  ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME F_Plate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL F_Plate MAIN-FRAME
ON LEAVE OF F_Plate IN FRAME MAIN-FRAME
DO:
  ASSIGN Cb_Plate.
  ASSIGN {&SELF-NAME}.
  RUN AdjPlate.
  IF RETURN-VALUE <> "" THEN DO:
      MESSAGE "Remove the character from the plate no" VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
  END.
  RUN FindDuplicate.
  /*celine*/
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
   IF RETURN-VALUE <> "" THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   RUN enable_UI.
   RUN SetWidgets.
   RUN SetPlate.
   WAIT-FOR CHOOSE OF Btn_Cancel 
         OR CHOOSE OF Btn_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjPlate MAIN-FRAME 
PROCEDURE AdjPlate :
DEF VAR Number AS DEC NO-UNDO. 
  IF Cb_Plate <> "X" THEN DO:
      ASSIGN Number = DEC(F_Plate) NO-ERROR.
      IF ERROR-STATUS:ERROR THEN 
          RETURN "Error".
  END.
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
  DISPLAY Cb_Plate F_Plate cWarning 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Policy_No POLCOM.PolicyName POLCOM.Product 
      WITH FRAME MAIN-FRAME.
  IF AVAILABLE T-SMAMVI THEN 
    DISPLAY T-SMAMVI.DriverName T-SMAMVI.LicenseNo T-SMAMVI.BrandName 
          T-SMAMVI.BodyType T-SMAMVI.ChassisNo T-SMAMVI.MotorNo 
          T-SMAMVI.HorsePower 
      WITH FRAME MAIN-FRAME.
  ENABLE T-SMAMVI.DriverName T-SMAMVI.LicenseNo T-SMAMVI.BrandName 
         T-SMAMVI.BodyType T-SMAMVI.ChassisNo T-SMAMVI.MotorNo Cb_Plate F_Plate 
         T-SMAMVI.HorsePower Btn_OK Btn_Cancel cWarning IMAGE-1 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindDuplicate MAIN-FRAME 
PROCEDURE FindDuplicate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cIndex    AS CHAR NO-UNDO.
DEF VAR iNbr      AS INT  NO-UNDO.
DEF VAR LC_Plate  AS CHAR NO-UNDO.

DEF BUFFER BSmamvi FOR Smamvi.
DEF BUFFER B-Polcom FOR Polcom.

DO WITH FRAME MAIN-FRAME:
   
   ASSIGN F_Plate
          CB_Plate
          LC_Plate = F_Plate + "-" + CB_Plate                 
          cIndex   = "$AMI" + " %P" + REPLACE(TRIM(LC_Plate), " ", "") 
          iNbr = 0.
  
   FOR EACH POLSMA WHERE POLSMA.WordIndex CONTAINS cIndex NO-LOCK,
       EACH B-POLCOM WHERE B-POLCOM.Pol_SerNo = POLSMA.Pol_SerNo NO-LOCK:
       
       IF (POLCOM.Product <> B-POLCOM.Product OR POLCOM.Policy_No <>  B-POLCOM.Policy_No)
           AND INDEX("IAS", B-POLCOM.Status_Code) > 0 THEN DO:
           FIND BSmamvi WHERE BSmamvi.Pol_Serno = B-Polcom.Pol_Serno
                           AND BSmamvi.Sma_No    = 1 NO-LOCK NO-ERROR.
           IF NOT AVAIL BSmamvi THEN NEXT .  
           IF BSmamvi.CoverType  = "B" AND (Smamvi.CoverType  = "T" OR Smamvi.CoverType  = "C") THEN NEXT.
           IF Smamvi.CoverType   = "B" AND (BSmamvi.CoverType = "T" OR BSmamvi.CoverType = "C") THEN NEXT.
           IF LC_Plate <> "" THEN iNbr = iNbr + 1.
       END.
   END.
   
   IF iNbr > 0 THEN DO:
      MESSAGE "Attention!" SKIP(1)
              "More than 1 Policy was Found with" SKIP
              "SAME PLATE NO !" SKIP(1)
              "You might want to Investigate this." SKIP(1)
         VIEW-AS ALERT-BOX WARNING
        TITLE "Possible Duplicates...".
   END.
END.

RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord MAIN-FRAME 
PROCEDURE SaveRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN {&LIST-2}.
   IF T-SMAMVI.BodyType = SMAMVI.BodyType AND
      T-SMAMVI.BrandName = SMAMVI.BrandName AND
      T-SMAMVI.ChassisNo = SMAMVI.ChassisNo AND
      T-SMAMVI.DriverName = SMAMVI.DriverName AND
      T-SMAMVI.LicenseNo = SMAMVI.LicenseNo AND
      T-SMAMVI.LicenseYear = SMAMVI.LicenseYear AND
      T-SMAMVI.MotorNo = SMAMVI.MotorNo AND
      /*T-SMAMVI.PlateNo = SMAMVI.PlateNo  */
      F_Plate + "-" + Cb_Plate = Smamvi.PlateNo  AND
      T-Smamvi.HorsePower = Smamvi.HorsePower THEN DO:
      MESSAGE "Nothing was Changed!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "".
   END.

   /* Save Record and Log Event */
   FIND {&SAVE-BUFFER} WHERE RECID({&MAIN-TABLE}) = RECID({&SAVE-BUFFER})
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE {&SAVE-BUFFER} THEN DO:
      MESSAGE "Subject Assured of Policy:" POLCOM.Product "/" TRIM(STRING(POLCOM.Policy_No)) SKIP
              "is Currently Locked by Another user." SKIP(1)
              "Please try sometimes later." SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   ASSIGN SMAMVI.BodyType = T-SMAMVI.BodyType
          SMAMVI.BrandName = T-SMAMVI.BrandName
          SMAMVI.ChassisNo = T-SMAMVI.ChassisNo
          SMAMVI.DriverName = T-SMAMVI.DriverName
          SMAMVI.LicenseNo = T-SMAMVI.LicenseNo
          SMAMVI.LicenseYear = T-SMAMVI.LicenseYear
          SMAMVI.MotorNo = T-SMAMVI.MotorNo
          /*SMAMVI.PlateNo = T-SMAMVI.PlateNo    */
          Smamvi.PlateNo  = F_Plate + "-" + Cb_Plate
          Smamvi.HorsePower = T-Smamvi.HorsePower.
   FIND {&SAVE-BUFFER} WHERE RECID({&MAIN-TABLE}) = RECID({&SAVE-BUFFER})
                       NO-LOCK NO-ERROR.
   RUN UpdateMotorData.
   RUN DBSysLog IN DQ-LIB1 ("SMA", "ChangedAfterIssued", 90, LC_LogMsg).
   RETURN "".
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
   FIND POLCOM WHERE POLCOM.Pol_SerNo = {&MAIN-TABLE}.Pol_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLCOM THEN RETURN "ERROR".
   RUN lib\CanDoIt.p ("POLCOM", "EditIssued", OUTPUT LL_EditIssued).
   RUN lib\CanDoIt.p ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).
   IF GL_Develop THEN LL_3UWMember = yes.
   IF NOT LL_EditIssued OR
      NOT LL_3UWMember THEN DO:
      MESSAGE "Sorry, but you're Not Allowed to Run this Process!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      RETURN "ERROR".
   END.
   CREATE {&MAIN-BUFFER}.
   BUFFER-COPY {&MAIN-TABLE}
            TO {&MAIN-BUFFER}.
   LC_LogMsg = "SMA of Policy: " + TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)) + 
               " (s/n: " + TRIM(STRING(POLCOM.Pol_SerNo)) + "), was Edited after being Issued.".
   cWarning = "ATTENTION!  Policy has BEEN ISSUED, and Usually you are NOT Supposed to Change anything in the Subject Matter Assured Description. " + chr(10) +
              "But, you have been given the Authority to do so, IF AND ONLY IF:" + chr(10) + chr(10) +
              "   1. Changes DO NOT AFFECT the Risk Evaluation (Sum Insureds,Premiums etc...), and" + chr(10) +
              "   2. The Policy is still in your Possession.".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPlate MAIN-FRAME 
PROCEDURE SetPlate :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Plate AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO. 
DO WITH FRAME Main-Frame:
    
    ASSIGN Cb_Plate:LIST-ITEMS = " ,B,G,J,M,N,O,R,S,T,Z,X" .
    IF Smamvi.PlateNo <> "" THEN  DO:
        DO i = 1 TO NUM-ENTRIES(Smamvi.PlateNo,"-") - 1:
            ASSIGN  LC_Plate = LC_Plate + "-" + ENTRY(i,Smamvi.Plate,"-").
        END.
        ASSIGN F_Plate:SCREEN-VALUE  = SUBSTRING(LC_Plate,2)
               Cb_Plate:SCREEN-VALUE = ENTRY(NUM-ENTRIES(Smamvi.PlateNo,"-"),Smamvi.PlateNo,"-").
    END.
    ELSE
        ASSIGN Cb_Plate:SCREEN-VALUE = "" .
           
    ENABLE Cb_Plate F_Plate.
    ASSIGN  Cb_Plate F_Plate.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetWidgets MAIN-FRAME 
PROCEDURE SetWidgets :
/*------------------------------------------------------------------------------
  Purpose: Based on Product's SMA     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT T-SMAMVI.SingleDriver THEN DO:
      DISABLE {&LIST-3} WITH FRAME MAIN-FRAME.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateMotorData MAIN-FRAME 
PROCEDURE UpdateMotorData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FIND POLCOM WHERE POLCOM.Pol_SerNo = SMAMVI.Pol_SerNo NO-LOCK NO-ERROR.
   IF AVAILABLE POLCOM AND
      POLCOM.Rec_Type = "1" THEN DO:
      FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
      IF AVAILABLE PRODUCT THEN
         RUN insur\prod\UPolSMA.p (BUFFER POLCOM, BUFFER PRODUCT).
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

