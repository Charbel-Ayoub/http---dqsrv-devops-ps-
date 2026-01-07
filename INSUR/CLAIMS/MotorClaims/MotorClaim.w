&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME Main-Win

/* Temp-Table and Buffer definitions                                    */
DEFINE NEW SHARED TEMP-TABLE T-ClmDetails NO-UNDO LIKE ClmDetails
       FIELD T-Status AS CHAR
       FIELD T-Save   AS LOG
       .
DEFINE NEW SHARED TEMP-TABLE T-QUOTATION NO-UNDO LIKE QUOTATION
       FIELD T-Seq   AS INT
       FIELD T-DESC  AS CHAR
       .


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Win 
/*------------------------------------------------------------------------
 File       : MotorClm.w
 Description:                                                           */

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:   */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAM PC_Action       AS CHAR NO-UNDO. /*Sent from claims-d.w*/
    DEF INPUT PARAM PI_ClmSerNo     AS INT  NO-UNDO.
/*     DEF INPUT PARAM WIN-HANDLE      AS WIDGET-HANDLE NO-UNDO. /*Check if needed to call window*/ */
&ELSE
    DEF VAR PC_Action    AS CHAR NO-UNDO.
    DEF VAR PI_ClmSerNo  AS INT  NO-UNDO.
    ASSIGN PC_Action   = "Edit"
           PI_ClmSerNo = /*274869*/ /*299741*/ /*323844*/ 323858 /* 323861*/ .
&ENDIF

/* VARIABLES DEFINITIONS    */

DEF VAR LC_CoverType    AS CHAR NO-UNDO. /* Smamvi.CoverType*/
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LC_Action       AS CHAR NO-UNDO. /*internally action*/
DEF VAR Li_VehCount     AS INT  NO-UNDO. /*Nbr of vehicles introduced in Vehdetails */
DEF VAR Li_TPCount      AS INT  NO-UNDO. /*Nbr of TP introduced in TPDetails */  
DEF VAR LC_Claimant     AS CHAR NO-UNDO. /*To differenciate between Vehicles or TP */
DEF VAR Li_SmaNo        AS INT  NO-UNDO INIT 1.
DEF VAR LC_Program      AS CHAR NO-UNDO.
DEF VAR Li_Liability    AS INT  NO-UNDO.
DEF VAR LC_Month        AS CHAR NO-UNDO.
DEF VAR LL_CanAdd       AS LOG  NO-UNDO.
DEF VAR LC_ATBI         AS CHAR NO-UNDO.
DEF VAR LC_CMP          AS CHAR NO-UNDO.

   DEF NEW SHARED VAR L_Holder   AS LOG     NO-UNDO.
   DEF NEW SHARED VAR L_Insured  AS LOG     NO-UNDO. 
   DEF NEW SHARED VAR L_Account  AS LOG     NO-UNDO.
   DEF NEW SHARED VAR L_Relation AS LOG     NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Add Li_NbrVeh Li_NbrTP LC_PhotoRef ~
Bn-LoadFile LC_PoliceReport LC_Place LC_Descr LC_Error B_DONE B_Cancel 
&Scoped-Define DISPLAYED-OBJECTS Li_NbrVeh Li_NbrTP LC_PhotoRef ~
LC_PoliceReport LC_Place LC_Descr LC_Error 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 Li_NbrVeh Li_NbrTP LC_PhotoRef LC_PoliceReport ~
LC_Place LC_Descr 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR Main-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn-LoadFile 
     LABEL "..." 
     SIZE 4 BY .71
     FONT 4.

DEFINE BUTTON Bn-ViewImage 
     LABEL "..." 
     SIZE 4 BY .71
     FONT 4.

DEFINE BUTTON Bn_TPDet 
     LABEL "TP Details..." 
     SIZE 22 BY 1.14
     FONT 4.

DEFINE BUTTON Bn_VehDet 
     LABEL "Vehicle Details..." 
     SIZE 22 BY 1.14
     FONT 4.

DEFINE BUTTON B_Add 
     IMAGE-UP FILE "icons/new_u":U
     IMAGE-DOWN FILE "icons/new_d":U
     IMAGE-INSENSITIVE FILE "icons/new_h":U
     LABEL "Add":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Add New Person".

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON B_DONE AUTO-END-KEY DEFAULT 
     LABEL "Save":L 
     SIZE 15 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Descr AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 200 SCROLLBAR-VERTICAL
     SIZE 80.6 BY 2.14
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Error AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 200 SCROLLBAR-VERTICAL
     SIZE 64.6 BY 2.62
     BGCOLOR 15 FGCOLOR 12 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Place AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 100 SCROLLBAR-VERTICAL
     SIZE 80.6 BY 2.14 TOOLTIP "Place of Accident"
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PhotoRef AS CHARACTER FORMAT "X(60)":U 
     LABEL "Claim Photo Reference" 
     VIEW-AS FILL-IN 
     SIZE 45.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PoliceReport AS CHARACTER FORMAT "X(256)":U 
     LABEL "Police Report" 
     VIEW-AS FILL-IN 
     SIZE 52 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_NbrTP AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Nbr of TP involved in Accident" 
     VIEW-AS FILL-IN 
     SIZE 6.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Li_NbrVeh AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Nbr of Vehicles involved in Accident" 
     VIEW-AS FILL-IN 
     SIZE 6.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-164
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.6 BY 1.76.

DEFINE RECTANGLE RECT-166
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.6 BY 8.38.

DEFINE RECTANGLE RECT-167
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 82.6 BY 2.71.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-FRAME
     B_Add AT ROW 1.29 COL 5 HELP
          "Add a New Record"
     Bn_VehDet AT ROW 2.95 COL 56.2 NO-TAB-STOP 
     Li_NbrVeh AT ROW 3.05 COL 43 COLON-ALIGNED
     Bn-ViewImage AT ROW 4 COL 79.8
     Bn_TPDet AT ROW 4.14 COL 56.2 NO-TAB-STOP 
     Li_NbrTP AT ROW 4.24 COL 43 COLON-ALIGNED
     LC_PhotoRef AT ROW 5.62 COL 30 COLON-ALIGNED
     Bn-LoadFile AT ROW 5.76 COL 77.6
     LC_PoliceReport AT ROW 6.67 COL 30 COLON-ALIGNED
     LC_Place AT ROW 8.38 COL 3.8 NO-LABEL
     LC_Descr AT ROW 11.38 COL 3.8 NO-LABEL
     LC_Error AT ROW 14.52 COL 3.8 NO-LABEL NO-TAB-STOP 
     B_DONE AT ROW 14.62 COL 69 HELP
          "Save Record & Exit"
     B_Cancel AT ROW 15.91 COL 69 HELP
          "Abort Update & Exit"
     RECT-167 AT ROW 2.76 COL 2.8
     RECT-164 AT ROW 1.1 COL 2.8
     RECT-166 AT ROW 5.38 COL 2.8
     " Errors" VIEW-AS TEXT
          SIZE 7 BY .67 AT ROW 13.86 COL 3.8
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " Details" VIEW-AS TEXT
          SIZE 7.6 BY .67 AT ROW 10.71 COL 3.8
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " Place Occurred" VIEW-AS TEXT
          SIZE 16.4 BY .67 AT ROW 7.71 COL 3.8
          BGCOLOR 0 FGCOLOR 15 FONT 4
     "MOTOR CLAIMS DETAILS" VIEW-AS TEXT
          SIZE 40 BY 1.19 AT ROW 1.33 COL 23.4
          FGCOLOR 1 FONT 23
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 85.6 BY 16.76
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Other Settings: COMPILE
   Temp-Tables and Buffers:
      TABLE: T-ClmDetails T "NEW SHARED" NO-UNDO ims ClmDetails
      ADDITIONAL-FIELDS:
          FIELD T-Status AS CHAR
          FIELD T-Save   AS LOG
          
      END-FIELDS.
      TABLE: T-QUOTATION T "NEW SHARED" NO-UNDO ims QUOTATION
      ADDITIONAL-FIELDS:
          FIELD T-Seq   AS INT
          FIELD T-DESC  AS CHAR
          
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW Main-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Motor Claims"
         HEIGHT             = 16.43
         WIDTH              = 85.6
         MAX-HEIGHT         = 17.05
         MAX-WIDTH          = 91.8
         VIRTUAL-HEIGHT     = 17.05
         VIRTUAL-WIDTH      = 91.8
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
/* SETTINGS FOR WINDOW Main-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME Main-FRAME
                                                                        */
/* SETTINGS FOR BUTTON Bn-ViewImage IN FRAME Main-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Bn-ViewImage:HIDDEN IN FRAME Main-FRAME           = TRUE.

/* SETTINGS FOR BUTTON Bn_TPDet IN FRAME Main-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_VehDet IN FRAME Main-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR EDITOR LC_Descr IN FRAME Main-FRAME
   1                                                                    */
ASSIGN 
       LC_Error:READ-ONLY IN FRAME Main-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_PhotoRef IN FRAME Main-FRAME
   1                                                                    */
/* SETTINGS FOR EDITOR LC_Place IN FRAME Main-FRAME
   1                                                                    */
ASSIGN 
       LC_Place:AUTO-INDENT IN FRAME Main-FRAME      = TRUE.

/* SETTINGS FOR FILL-IN LC_PoliceReport IN FRAME Main-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN Li_NbrTP IN FRAME Main-FRAME
   1                                                                    */
/* SETTINGS FOR FILL-IN Li_NbrVeh IN FRAME Main-FRAME
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-164 IN FRAME Main-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-166 IN FRAME Main-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-167 IN FRAME Main-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(Main-Win)
THEN Main-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Win Main-Win
ON END-ERROR OF Main-Win /* Motor Claims */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE DO:
  /* This case occurs when the user presses the "Esc" key.
     In a persistently run window, just ignore this.  If we did not, the
     application would exit. */
  IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Win Main-Win
ON WINDOW-CLOSE OF Main-Win /* Motor Claims */
DO:
  /* This event will close the window and terminate the procedure.  */
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-LoadFile
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-LoadFile Main-Win
ON CHOOSE OF Bn-LoadFile IN FRAME Main-FRAME /* ... */
DO:
    DEF VAR SourceFileName AS CHAR            NO-UNDO. 
    DEF VAR LI_I           AS INT  INIT 1     NO-UNDO.
    DEF VAR OkPressed      AS LOG INIT TRUE   NO-UNDO. 

    SYSTEM-DIALOG GET-FILE SourceFileName 
        TITLE  "Choose a Document to get Claim Photo Reference" 
        FILTERS "Text Files"  "*.txt" , "All Files (*.*)" "*.*"
        INITIAL-FILTER LI_I
        USE-FILENAME 
        UPDATE OkPressed. 

    IF OkPressed = FALSE THEN   .
    ELSE DO :
        ASSIGN LC_PhotoRef              = SourceFileName 
               LC_PhotoRef:SCREEN-VALUE = SourceFileName .
           
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-ViewImage
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-ViewImage Main-Win
ON CHOOSE OF Bn-ViewImage IN FRAME Main-FRAME /* ... */
DO:
    IF LC_PhotoRef <> "" THEN DO :
        RUN Insur\Claims\MotorClaims\Test-Picture.w(LC_PhotoRef).
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_TPDet
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_TPDet Main-Win
ON CHOOSE OF Bn_TPDet IN FRAME Main-FRAME /* TP Details... */
DO:
    ASSIGN FRAME Main-Frame:HIDDEN = TRUE.
    ASSIGN LC_Program  = GetProgram("Insur\claims\MotorClaims\TPdetails.w", GL_Develop).
    RUN VALUE (LC_Program)(Li_NbrTP, PC_Action, PI_ClmSerNo).
    ASSIGN FRAME Main-Frame:HIDDEN = FALSE.

    APPLY "ENTRY" TO LC_PhotoRef.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_VehDet
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_VehDet Main-Win
ON CHOOSE OF Bn_VehDet IN FRAME Main-FRAME /* Vehicle Details... */
DO:
    DEF VAR PC_Error AS CHAR NO-UNDO.

    ASSIGN FRAME Main-Frame:HIDDEN = TRUE.
    ASSIGN LC_Program  = GetProgram("Insur\claims\MotorClaims\VehDetails.w", GL_Develop).
    RUN VALUE (LC_Program)(Li_NbrVeh, PC_Action, PI_ClmSerNo,Lc_CoverType,OUTPUT PC_Error).
    
    IF PC_Error <> "" THEN
        ASSIGN LC_Error:SCREEN-VALUE = REPLACE(LC_Error,"Error : No Cost filled!","")
               LC_Error:SCREEN-VALUE = LC_Error:SCREEN-VALUE +  PC_Error
               LC_Error .
    ELSE
        ASSIGN LC_Error:SCREEN-VALUE = REPLACE(LC_Error,"Error : No Cost filled!","")
               LC_Error.
    
    ASSIGN FRAME MAIN-frame:HIDDEN = FALSE.

        
    APPLY "ENTRY" TO LC_PhotoRef.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Add Main-Win
ON CHOOSE OF B_Add IN FRAME Main-FRAME /* Add */
DO:
   DEF VAR LI_NewPIN  AS INT     NO-UNDO.
   DEF VAR LR_RECID   AS RECID   NO-UNDO.
   DEF VAR LC_Action  AS CHAR    NO-UNDO.
   DEF VAR LL_Cancel  AS LOG     NO-UNDO.

   ASSIGN LC_Action  = "Add"
          LL_Cancel  = no
          L_Holder   = no
          L_Insured  = no
          L_Account  = no
          L_Relation = no. 

   ASSIGN FRAME Main-Frame:HIDDEN = TRUE.
   DO TRANSACTION
      ON ERROR UNDO, LEAVE
      ON QUIT  UNDO, LEAVE
      ON STOP  UNDO, LEAVE:
      RUN Root\AddPers.p (Main-Win, OUTPUT LI_NewPIN).
      IF RETURN-VALUE = "ERROR" THEN DO:
         ASSIGN LI_NewPIN = 0.
         UNDO, LEAVE.
      END.
      FIND PERSONS WHERE PERSONS.PIN = LI_NewPIN NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PERSONS THEN DO:
         MESSAGE "New Entity's Record (PIN: " + Trim(String(LI_NewPIN, "->>>>>>>9")) + 
                      " could not be Found!" SKIP
                 "Please, Inform System Administrator."
            VIEW-AS ALERT-BOX ERROR.
         ASSIGN LI_NewPIN = 0.
         UNDO, LEAVE.  
      END.
      MESSAGE Persons.firstName + " " + Persons.Father + " " + Persons.family + " ( " + STRING(PErsons.Pin) + " )"  SKIP(1)
              "Was created!"
          VIEW-AS ALERT-BOX INFORMATION.

   END.
   
   ASSIGN FRAME Main-Frame:HIDDEN = FALSE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel Main-Win
ON CHOOSE OF B_Cancel IN FRAME Main-FRAME /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_DONE
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_DONE Main-Win
ON CHOOSE OF B_DONE IN FRAME Main-FRAME /* Save */
DO:
    IF PC_Action = "View" THEN RETURN "".

    RUN ValidateData.
    IF RETURN-VALUE <> "" THEN RETURN "Error".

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


&Scoped-define SELF-NAME LC_Descr
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Descr Main-Win
ON LEAVE OF LC_Descr IN FRAME Main-FRAME
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PhotoRef
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PhotoRef Main-Win
ON LEAVE OF LC_PhotoRef IN FRAME Main-FRAME /* Claim Photo Reference */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Place
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Place Main-Win
ON LEAVE OF LC_Place IN FRAME Main-FRAME
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_PoliceReport
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_PoliceReport Main-Win
ON LEAVE OF LC_PoliceReport IN FRAME Main-FRAME /* Police Report */
DO:
  ASSIGN {&Self-Name}.
  RUN FindPoliceReport.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_NbrTP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_NbrTP Main-Win
ON LEAVE OF Li_NbrTP IN FRAME Main-FRAME /* Nbr of TP involved in Accident */
DO:
  ASSIGN {&Self-Name}.

  IF /*LC_Action = "Add" AND*/ Li_NbrTP <> 0 THEN
      ASSIGN  Bn_TPDet:SENSITIVE = TRUE.
  ELSE ASSIGN Bn_TPDet:SENSITIVE = FALSE.
  /*IF LC_Action = "Edit" THEN DO:
      ASSIGN LC_Claimant = "T".
      RUN CheckEval.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  END. */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Li_NbrVeh
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Li_NbrVeh Main-Win
ON LEAVE OF Li_NbrVeh IN FRAME Main-FRAME /* Nbr of Vehicles involved in Accident */
DO:
  ASSIGN {&Self-Name}.
  IF /*LC_Action = "Add" AND*/ Li_NbrVeh <> 0 THEN
      ASSIGN  Bn_VehDet:SENSITIVE = TRUE.
  ELSE ASSIGN Bn_VehDet:SENSITIVE = FALSE.
  /* not needed anymore 
  IF LC_Action = "Edit" THEN DO:
      ASSIGN LC_Claimant = "V".
      RUN CheckEval.
      IF RETURN-VALUE <> "" THEN RETURN NO-APPLY. 
  END.                  */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Win 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN BeforeEnable.
  IF RETURN-VALUE <> "" THEN RETURN "Error".
  RUN enable_UI.
  RUN SetFrame.
  IF RETURN-VALUE <> "" THEN RETURN "Error".
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE BeforeEnable Main-Win 
PROCEDURE BeforeEnable :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR li_TPL     AS INT  NO-UNDO.
DEF VAR li_BI      AS INT  NO-UNDO.
DEF VAR li_CMP     AS INT  NO-UNDO.
DEF VAR li_Lookup  AS INT  NO-UNDO.

RUN lib\CheckTrn.p.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".
    
FIND Claims WHERE Claims.ClaimSerNo = PI_ClmSerNo NO-LOCK NO-ERROR. 
IF NOT AVAIL Claims THEN RETURN "Error".
FIND PRODUCT WHERE PRODUCT.PRODUCT  = Claims.PRODUCT
               NO-LOCK NO-ERROR. 
IF NOT AVAIL PRODUCT THEN DO:
    RETURN "NO-PRODUCT".
END.
    
FIND FIRST Smamvi WHERE Smamvi.Pol_SerNo  = Claims.Pol_SerNo
                    AND Smamvi.Sma_No = Claims.Sma_No NO-LOCK NO-ERROR. /*To check for group unique index*/

CASE Product.TemplateCode :
    WHEN "MFP" THEN DO:
        RUN TemplateValue (Product.Product, "A01", "AD1" ,Product.TemplateCode,OUTPUT LC_CoverType).
    END.
    WHEN "" THEN DO:
        FIND Codes WHERE Codes.Tbl_Name = "_MotorCvrType"
                     AND Codes.CODE     = Product.Product NO-LOCK NO-ERROR.
        IF NOT AVAIL Codes THEN DO :
            MESSAGE "Motor Cover Type table not available!"
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
        ASSIGN LC_Covertype = Codes.Eng_Full.
    END.
    WHEN "Ami" THEN DO:
        IF AVAIL Smamvi THEN DO:
            ASSIGN LC_CoverType = Smamvi.CoverType .
        END.
        ELSE DO:
            RUN TemplateValue(Product.Product, "A01", "ATBI", Product.TemplateCode,OUTPUT LC_ATBI) .
            RUN TemplateValue(Product.Product, "A01", "CMP" , Product.TemplateCode, OUTPUT LC_CMP).
            IF LC_CMP   = "Y"   THEN ASSIGN LC_CoverType = "C".
            IF LC_ATBI  = "Y"   THEN ASSIGN LC_CoverType = "B".
            IF LC_CMP = "N" AND LC_ATBI = "N" THEN ASSIGN LC_CoverType = "T".
        END.
    END.
END CASE.

FIND MotorClaim WHERE MotorClaim.ClaimSerNo = PI_ClmSerNo NO-LOCK NO-ERROR.
IF AVAIL MotorClaim THEN DO:
    FIND MotorClaim WHERE MotorClaim.ClaimSerNo = PI_ClmSerNo SHARE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAIL MotorClaim THEN DO:
        MESSAGE "Motor Claim Record is locked by another user!" SKIP 
                "Please try later!"
            VIEW-AS ALERT-BOX ERROR.
        FIND MotorClaim WHERE MotorClaim.ClaimSerNo = PI_ClmSerNo NO-LOCK  NO-ERROR.
        RETURN "Error".
    END.
    ASSIGN Li_NbrVeh       = MotorClaim.Nbr_Vehicle
           LC_Descr        = MOTORCLAIM.Description
           Li_NbrTP        = MOTORCLAIM.Nbr_TP  
           LC_PhotoRef     = MOTORCLAIM.PhotoReference
           LC_Place        = MOTORCLAIM.Place_Occured
           LC_PoliceReport = MOTORCLAIM.PoliceReport
           LC_Error        = MotorClaim.MotorErrors .
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckEval Main-Win 
PROCEDURE CheckEval :
/*------------------------------------------------------------------------------
  Purpose:           no needed 
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
/*DO WITH FRAME Main-Win:
    DEF VAR Li_Diff  AS INT  NO-UNDO. /* Difference between the value entered on the screen and the one already stored in MotorClaim*/
    DEF VAR LC_Desc  AS CHAR NO-UNDO. /* Description to be used in error message*/
    DEF VAR Li_Count AS INT  NO-UNDO. /* Difference between the number of records already entered in Details and the value on the screen*/

    ASSIGN LC_Desc  = (IF LC_Claimant = "V"  THEN "Vehicules " ELSE "Third Parties")
           Li_Diff  = (IF LC_Claimant = "V"  THEN (Li_NbrVeh /*on the screen*/ - MOTORCLAIM.Nbr_Veh) ELSE (Li_NbrTP /*on the screen*/ - MOTORCLAIM.Nbr_TP))
           Li_Count = (IF LC_Claimant = "V"  THEN (Li_VehCount /*Nbr of records in VehDetails*/ - Li_NbrVeh) ELSE (Li_TPCount - Li_NbrTp) ) .

    IF Li_Count = 0  THEN RETURN "". /*If same number no need to check because no decrese or increase*/
    FIND FIRST ClaimDet WHERE ClaimDet.ClaimSerNo = PI_ClmSerNo 
                          AND ClaimDet.RecType    = "1" NO-LOCK NO-ERROR. /*Evaluation*/
    IF AVAIL ClaimDet THEN DO:  /*Evaluation exists on the claim*/
        IF Li_Diff < 0 THEN DO: /* Decrease of the Nbr of Vehicles or TP*/
            MESSAGE "You can't decrease the number of " + LC_Desc SKIP
                    "An evaluation exists on the claim"
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
    END.
END. */
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Win  _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(Main-Win)
  THEN DELETE WIDGET Main-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Win  _DEFAULT-ENABLE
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
  DISPLAY Li_NbrVeh Li_NbrTP LC_PhotoRef LC_PoliceReport LC_Place LC_Descr 
          LC_Error 
      WITH FRAME Main-FRAME IN WINDOW Main-Win.
  ENABLE B_Add Li_NbrVeh Li_NbrTP LC_PhotoRef Bn-LoadFile LC_PoliceReport 
         LC_Place LC_Descr LC_Error B_DONE B_Cancel 
      WITH FRAME Main-FRAME IN WINDOW Main-Win.
  {&OPEN-BROWSERS-IN-QUERY-Main-FRAME}
  VIEW Main-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindPoliceReport Main-Win 
PROCEDURE FindPoliceReport :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF BUFFER BClaims     FOR Claims.
DEF BUFFER BClmDetails FOR ClmDetails .

DEF VAR LC_Index   AS CHAR NO-UNDO.
DEF VAR LC_Report  AS CHAR NO-UNDO.

DO WITH FRAME Main-Win:
    ASSIGN LC_Report = TRIM(LC_PoliceReport)
           LC_Index  = " REP#" + LC_Report.

    FOR EACH BClmDetails WHERE BClmDetails.WordIdx CONTAINS LC_Index NO-LOCK:
        FIND BClaims WHERE BClaims.ClaimSerNo = BClmDetails.ClaimSerNo NO-LOCK NO-ERROR .
        IF NOT AVAIL BClaims THEN RETURN "Error".
        MESSAGE "Attention! Claim No# " STRING(BClaims.Sub_Journal) + "/" + STRING(BClaims.ClaimYear,"9999") + "/" + STRING(BClaims.ClaimNo)
                "was found with same police Report!" 
            VIEW-AS ALERT-BOX INFORMATION.
        LEAVE.
    END.
    /*
    FOR EACH BClaims WHERE BClaims.MedIndex CONTAINS LC_Index NO-LOCK:
        MESSAGE "Attention! Claim No# " STRING(BClaims.Sub_Journal) + "/" + STRING(BClaims.ClaimYear,"9999") + "/" + STRING(BClaims.ClaimNo)
                "was found with same police Report!" 
            VIEW-AS ALERT-BOX INFORMATION.
        LEAVE.
    END.  */
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveRecord Main-Win 
PROCEDURE SaveRecord :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR i               AS INT  NO-UNDO.
DEF VAR Li_RecCount     AS INT  NO-UNDO. 
DEF VAR Li_Number       AS INT  NO-UNDO. 
DEF VAR LC_Description  AS CHAR NO-UNDO.
DEF VAR LC_ExistRec     AS CHAR NO-UNDO.
DEF VAR Li_Pos          AS INT  NO-UNDO.
DEF VAR LC_Delimiter    AS CHAR NO-UNDO INIT "|".
DEF VAR cWordIndex      AS CHAR NO-UNDO.   /*cel*/
DEF VAR LC_Temp         AS CHAR NO-UNDO.

DEF BUFFER BClmDetails FOR ClmDetails .

ASSIGN Li_Liability = 0.

Save-Trans:
DO TRANSACTION
   ON ERROR  UNDO Save-Trans, RETURN "ERROR"
   ON ENDKEY UNDO Save-Trans, RETURN "ERROR"
   ON QUIT   UNDO Save-Trans, RETURN "ERROR"
   ON STOP   UNDO Save-Trans, RETURN "ERROR" 
   WITH FRAME Main-Frame :
    
    ASSIGN {&List-1}
           Li_VehCount = 0  /*not screen fields */
           Li_TPCount  = 0.
    
    FIND MotorClaim WHERE MotorClaim.ClaimSerNo = PI_ClmSerNo EXCLUSIVE-LOCK NO-ERROR.
    IF NOT AVAIL MotorClaim THEN DO:
        IF LOCKED MotorClaim THEN  DO:
            MESSAGE " Motor Claim Record is locked by another user !" SKIP(1)
                    "Please try sometime later ."
                VIEW-AS ALERT-BOX ERROR.
            UNDO Save-Trans, RETURN "Error".
        END.
        CREATE MotorClaim.
        ASSIGN MotorClaim.ClaimSerNo = PI_ClmSerNo.
    END.
    ASSIGN  MotorClaim.Place_Occured  = LC_Place
            MotorClaim.Nbr_Vehicle    = Li_NbrVeh
            MotorClaim.Nbr_TP         = Li_NbrTP
            MotorClaim.DESCRIPTION    = LC_Descr
            MotorClaim.PhotoReference = LC_PhotoRef
            MotorClaim.PoliceReport   = LC_PoliceReport 
            MotorClaim.MotorErrors    = "". 

    FIND Claims WHERE Claims.ClaimSerNo = PI_ClmSerNo EXCLUSIVE-LOCK NO-ERROR. /*cel*/
    IF NOT AVAIL Claims THEN DO:
        MESSAGE " Claims Record is locked by another user !" SKIP(1)
                "Please try sometime later ."
            VIEW-AS ALERT-BOX ERROR.
        UNDO Save-Trans, RETURN "Error".
    END. 
    
    FIND Polcom WHERE Polcom.Pol_SerNo = Claims.Pol_Serno NO-LOCK NO-ERROR.
    IF NOT AVAIL Polcom THEN RETURN "Error".    /*cel*/

    FOR EACH ClmDetails WHERE ClmDetails.ClaimSerNo = PI_ClmSerNo NO-LOCK: 
        ASSIGN Li_Liability = Li_Liability + ClmDetails.Liability.
        IF ClmDetails.ClaimantType = "V" THEN DO: 
            ASSIGN Li_VehCount = Li_VehCount + 1
                   cWordIndex  = ""
                   LC_Program  = GetProgram("Insur\Claims\MotorClaims\UpdateMotorIndex.p", GL_Develop).  /*cel*/
            RUN VALUE (LC_Program)(BUFFER ClmDetails, BUFFER Claims, BUFFER Polcom, INPUT-OUTPUT cWordIndex).
            FIND BClmDetails WHERE BClmDetails.ClaimSerNo   = ClmDetails.ClaimSerNo
                               AND BClmDetails.ClaimantType = ClmDetails.ClaimantType
                               AND BClmDetails.ClaimantNo   = ClmDetails.ClaimantNo EXCLUSIVE-LOCK NO-ERROR.
            IF NOT AVAIL BClmDetails THEN DO:
                MESSAGE "Claim Details Record is locked by another user !" SKIP(1)
                        "Please try sometime later ."
                    VIEW-AS ALERT-BOX ERROR.
                UNDO Save-Trans, RETURN "Error".
            END.
            /*under test */
            IF INDEX(BClmDetails.WordIdx,"TL#") > 0 THEN DO:
                ASSIGN LC_Temp = " " + SUBSTR(BClmDetails.WordIdx,INDEX(BClmDetails.WordIdx,"TL#"),4).
            END.
            ELSE ASSIGN LC_Temp = "".
            /**/
            ASSIGN BClmDetails.WordIdx = cWordIndex + LC_Temp.
            
            FIND BClmDetails WHERE BClmDetails.ClaimSerNo   = ClmDetails.ClaimSerNo
                               AND BClmDetails.ClaimantType = ClmDetails.ClaimantType
                               AND BClmDetails.ClaimantNo   = ClmDetails.ClaimantNo NO-LOCK NO-ERROR.
        END.
        ELSE 
            ASSIGN Li_TPCount  = Li_TPCount  + 1.
    END.
  /*  ASSIGN Claims.MedIndex = cWordIndex. /*cel*/*/
    FIND Claims WHERE Claims.ClaimSerNo = PI_ClmSerNo NO-LOCK NO-ERROR. /*cel*/

    IF Li_Liability <> 100 AND Li_Liability <> 0 THEN
        ASSIGN MotorClaim.MotorErrors = MotorClaim.MotorErrors + " Error : Sum of Liability <> 100 ".

    DO I = 1 TO 2 :
        IF I = 1 THEN   /* test if all vehicles are introduced*/
            ASSIGN Li_RecCount    = Li_VehCount   /*Number of vehicles already introduced in the table*/
                   Li_Number      = Li_NbrVeh     /* Screen variable */
                   LC_Description = "Vehicle".    
        ELSE    /*test if all TP are introduced*/
            ASSIGN Li_RecCount    = Li_TPCount    /*Number of TP already introduced in the table*/
                   Li_Number      = Li_NbrTP      /* Screen variable*/
                   LC_Description = "TP" .

       IF Li_RecCount <> Li_Number THEN
           ASSIGN MotorClaim.MotorErrors = MotorClaim.MotorErrors + " Error: No of " + LC_Description .
/*       ELSE
           IF Li_RecCount > Li_Number THEN
               ASSIGN MotorClaim.MotorErrors = MotorClaim.MotorErrors + " Some " + LC_Description + " must be deleted!". */
    END.
END. /*end transaction */

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Win 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
    ASSIGN LC_Month = "JAN,FEB,MAR,APR,MAY,JUN,JUL,AUG,SEP,OCT,NOV,DEC".

    RUN lib\CanDoIt.p ("Persons", "ADD", OUTPUT LL_CanADD).
    IF LL_CanAdd OR GL_Develop THEN
        ASSIGN B_Add:SENSITIVE = TRUE.
    ELSE
        ASSIGN B_Add:SENSITIVE = FALSE .

    IF AVAIL MotorClaim THEN 
        DISP {&List-1} LC_Error. /*Display the values if they exist*/

    FOR EACH ClmDetails WHERE ClmDetails.ClaimSerNo = PI_ClmSerNo NO-LOCK:
        CREATE T-ClmDetails.
        BUFFER-COPY ClmDetails TO T-ClmDetails
            ASSIGN T-ClmDetails.T-Status = "I". /* not deleted */
        IF ClmDetails.ClaimantType = "T" THEN
            ASSIGN Li_TpCount = Li_TPCount + 1 .
        ELSE
            ASSIGN Li_VehCount = Li_VehCount + 1.
    END.

    CASE PC_Action:
        WHEN "View" THEN DO:
            DISABLE {&List-1}. 
            ASSIGN Bn_VehDet:SENSITIVE = TRUE
                   Bn_TPDet:SENSITIVE  = TRUE. 

        END.
        WHEN "Edit" THEN DO:
            ENABLE {&List-1}.
            IF Li_NbrVeh <> 0 THEN
                ASSIGN Bn_VehDet:SENSITIVE = TRUE.
            IF Li_NbrTP <> 0 THEN
                ASSIGN Bn_TPDet:SENSITIVE  = TRUE.
            ASSIGN LC_Action = (IF AVAIL MotorClaim THEN "Edit" ELSE "Add").
           /* IF LC_CoverType = "B" THEN
                ASSIGN Li_NbrVeh:SENSITIVE = FALSE.*/
            
        END.
    END CASE.  
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE TemplateValue Main-Win 
PROCEDURE TemplateValue :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT  PARAM PC_Prod     AS CHAR NO-UNDO.
DEF INPUT  PARAM PC_Sec      AS CHAR NO-UNDO.
DEF INPUT  PARAM PC_Val      AS CHAR NO-UNDO.
DEF INPUT  PARAM Pc_Template AS CHAR NO-UNDO.
DEF OUTPUT PARAM PC_Param    AS CHAR NO-UNDO.

DEF VAR Li_Count          AS INT  NO-UNDO.
DEF VAR LC_ProdKey        AS CHAR NO-UNDO.
DEF VAR LC_ProdStr        AS CHAR NO-UNDO.
DEF VAR LC_Key            AS CHAR NO-UNDO.
DEF VAR LC_Work           AS CHAR NO-UNDO.
DEF BUFFER B-Codes FOR Codes .

ASSIGN LC_ProdKey = "_$" + Product.TemplateCode .
IF Pc_Template = "MFP" THEN
    ASSIGN LC_ProdStr = "_(" + LC_ProdKey + ")" + PRODUCT.PRODUCT + "-" + STRING(Claims.Pol_SerNo)
                      + "-" + STRING(PRODUCT.Prod_Str,"9999")  .
ELSE /*ami*/
    ASSIGN LC_ProdStr = "_(" + LC_ProdKey + ")" + Product.Product + "-" + STRING(Product.Prod_Str,"9999").
    
IF PC_SEC = "" OR PC_SEC = ? THEN ASSIGN PC_SEC = "A01".               
FIND B-Codes WHERE B-Codes.Tbl_Name = LC_ProdStr
               AND B-Codes.CODE     = PC_Sec
               AND B-Codes.CODE_Status NO-LOCK NO-ERROR.
IF NOT AVAIL B-Codes THEN RETURN "CODES-ERROR".
    
ASSIGN LC_Key   = "\" + PC_Val
       Li_Count = LOOKUP(LC_Key,B-Codes.Eng_Full)
       PC_Param = (IF Li_Count  = 0 THEN "" ELSE ENTRY(Li_Count  + 1,B-Codes.Eng_Full)).

RETURN PC_PARAM.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Main-Win 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Win:
    IF LC_CoverType = "B" AND Li_NbrTP = 0 THEN DO:
        MESSAGE "At Least one  Third Party should be added for Bodily Injury Products! "
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    IF LC_CoverType <> "B" AND Li_NbrVeh = 0 THEN DO:
        MESSAGE "At least one Vehicle should be added ! "
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

