&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-ClaimantDetails NO-UNDO LIKE ClmDetails.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*----------------------------------------------------------------------------
         File:  help\Motor.w
  Description:  Help on Motor Vehicle (Single Selection)
       Author:  Nabil J. Salloum
------------------------------------------------------------------------------*/
CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/*** DQ-CHANGE:  Define MAIN-TABLE and 
                        CALLED-MODULE & BUTTON For Called Module              */

&SCOPED-DEFINE CALLED-MODULE    Claims
&SCOPED-DEFINE CALLED-BUTTON    ADD
&SCOPED-DEFINE CALL-SEQUENCE    lib\NotYet.p
&SCOPED-DEFINE MAIN-TABLE       Claims
&SCOPED-DEFINE MAIN-KEY         TRIM(STRING(Claims.ClaimSerNo,">>>>>>>>9"))
&SCOPED-DEFINE MAIN-DESC        (POLCOM.Product + "/" + TRIM(STRING(POLCOM.Policy_No)))
&SCOPED-DEFINE NO-FIND-KEY      no
&SCOPED-DEFINE WHERE-CLAUSE     WHERE Claims.MedIndex CONTAINS cIndex NO-LOCK, ~
EACH ClmDetails WHERE ClmDetails.ClaimSerNo   = Claims.Claim_SerNo ~
                  AND ClmDetails.ClaimantType = "V" NO-LOCK, ~
EACH MotorClaim OF Claims NO-LOCK , ~
EACH POLCOM OF Claims
&SCOPED-DEFINE SELECTION        SINGLE
&SCOPED-DEFINE CHILD-REC        True
&SCOPED-DEFINE path_name "Insur\Claims\MotorClaims\"

/* PARAMETERS DEFINITIONS:
       *** Do Not Change This Line ***             <---------- DNC */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.                         /* DNC */
    DEF VAR P_NEW    AS LOG  INIT False NO-UNDO.            /* DNC */
    DEF VAR P_RETURN AS INT   NO-UNDO.            /* DNC */
&ELSE
    {incl\sysvar.i}                                         /* DNC */
    DEF INPUT  PARAMETER P_NEW    AS LOG.                   /* DNC */
    DEF INPUT-OUTPUT PARAMETER P_RETURN AS RECID.            /* DNC */
&ENDIF

/* TEMPLATE VARIABLES:                                             */

{help\FH-Vars.i}                                            /* DNC */

/* APPLICATION LOCAL VARIABLES:                                    */

DEF VAR cIndex       AS CHAR NO-UNDO INIT "" .
DEF VAR LC_Month     AS CHAR NO-UNDO INIT "JAN,FEB,MAR,APR,MAY,JUN,JUL,AUG,SEP,OCT,NOV,DEC".
DEF VAR LC_Search    AS CHAR NO-UNDO.
DEF VAR LC_Delimiter AS CHAR NO-UNDO INIT "|".

DEF STREAM DataStream.

{incl\ExcelDef.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME Help-Brw

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ClmDetails CLAIMS MOTORCLAIM POLCOM

/* Definitions for BROWSE Help-Brw                                      */
&Scoped-define FIELDS-IN-QUERY-Help-Brw ~
TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No )) ~
TRIM(CLAIMS.Sub_Journal) + "/" + STRING(CLAIMS.ClaimYear, "9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo)) ~
CLAIMS.DateOccured MOTORCLAIM.PoliceReport ClmDetails.PlateNo ~
ClmDetails.DriverName 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Help-Brw 
&Scoped-define QUERY-STRING-Help-Brw FOR EACH ClmDetails ~
      WHERE ClmDetails.WordIdx contains cIndex NO-LOCK, ~
      EACH CLAIMS OF ClmDetails ~
      WHERE CLAIMS.ClaimSerNo = ClmDetails.ClaimSerNo NO-LOCK, ~
      EACH MOTORCLAIM OF ClmDetails NO-LOCK, ~
      EACH POLCOM OF CLAIMS NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-Help-Brw OPEN QUERY Help-Brw FOR EACH ClmDetails ~
      WHERE ClmDetails.WordIdx contains cIndex NO-LOCK, ~
      EACH CLAIMS OF ClmDetails ~
      WHERE CLAIMS.ClaimSerNo = ClmDetails.ClaimSerNo NO-LOCK, ~
      EACH MOTORCLAIM OF ClmDetails NO-LOCK, ~
      EACH POLCOM OF CLAIMS NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-Help-Brw ClmDetails CLAIMS MOTORCLAIM POLCOM
&Scoped-define FIRST-TABLE-IN-QUERY-Help-Brw ClmDetails
&Scoped-define SECOND-TABLE-IN-QUERY-Help-Brw CLAIMS
&Scoped-define THIRD-TABLE-IN-QUERY-Help-Brw MOTORCLAIM
&Scoped-define FOURTH-TABLE-IN-QUERY-Help-Brw POLCOM


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-Help-Brw}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_OK B_Cancel LL_TotalLoss RB_WHo LC_Report ~
iDay iMonth iYear cChassis cBrand LC_Plate cDriver cEngine Bn-Find cPHolder ~
Help-Brw 
&Scoped-Define DISPLAYED-OBJECTS LL_TotalLoss cLocation RB_WHo cStatus ~
LC_Report iDay iMonth iYear cChassis cBrand LC_Plate cDriver cEngine ~
cPHolder 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Report iDay iMonth iYear cPHolder 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn-Excel 
     LABEL "Print" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON Bn-Find 
     LABEL "Find Claims" 
     SIZE 15 BY 1.14
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancl1_u":U
     IMAGE-DOWN FILE "icons/cancl1_d":U
     IMAGE-INSENSITIVE FILE "icons/cancl1_h":U
     LABEL "Cancel":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_OK AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/ok1_u":U
     IMAGE-DOWN FILE "icons/ok1_d":U
     IMAGE-INSENSITIVE FILE "icons/ok1_h":U
     LABEL "Select":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Return Selected Profession"
     BGCOLOR 8 .

DEFINE VARIABLE cBrand AS CHARACTER FORMAT "X(256)":U 
     LABEL "Brand" 
     VIEW-AS FILL-IN 
     SIZE 29.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cChassis AS CHARACTER FORMAT "X(256)":U 
     LABEL "Chassis No" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cDriver AS CHARACTER FORMAT "X(256)":U 
     LABEL "Driver" 
     VIEW-AS FILL-IN 
     SIZE 56.8 BY 1 TOOLTIP "Driver Name"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cEngine AS CHARACTER FORMAT "X(256)":U 
     LABEL "Engine No" 
     VIEW-AS FILL-IN 
     SIZE 17.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cLocation AS CHARACTER FORMAT "X(256)":U 
     LABEL "Location" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE cPHolder AS CHARACTER FORMAT "X(256)":U 
     LABEL "P/Holder" 
     VIEW-AS FILL-IN 
     SIZE 51.6 BY 1 TOOLTIP "Policyholder Name"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cStatus AS CHARACTER FORMAT "X(256)":U 
     LABEL "Status Code" 
     VIEW-AS FILL-IN 
     SIZE 5.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE iDay AS INTEGER FORMAT "99":U INITIAL 0 
     LABEL "Date of Loss" 
     VIEW-AS FILL-IN 
     SIZE 4.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iMonth AS INTEGER FORMAT "99":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 4.6 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE iYear AS INTEGER FORMAT "9999":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 6.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Plate AS CHARACTER FORMAT "X(25)":U 
     LABEL "Plate No" 
     VIEW-AS FILL-IN 
     SIZE 17.4 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Report AS CHARACTER FORMAT "X(256)":U 
     LABEL "Police Report" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE RB_WHo AS CHARACTER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Both", "B",
"O/Insured", "N",
"Third-Party", "Y"
     SIZE 15.6 BY 2.1 TOOLTIP "Select Option"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-177
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 123.4 BY 6.86.

DEFINE VARIABLE LL_TotalLoss AS LOGICAL INITIAL no 
     LABEL "Total Loss" 
     VIEW-AS TOGGLE-BOX
     SIZE 16.2 BY .81
     FONT 8 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Help-Brw FOR 
      ClmDetails, 
      CLAIMS, 
      MOTORCLAIM, 
      POLCOM SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Help-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Help-Brw Dialog-Frame _STRUCTURED
  QUERY Help-Brw NO-LOCK DISPLAY
      TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No )) COLUMN-LABEL "Policy#" FORMAT "X(15)":U
      TRIM(CLAIMS.Sub_Journal) + "/" + STRING(CLAIMS.ClaimYear, "9999") + "/" + TRIM(STRING(CLAIMS.ClaimNo)) COLUMN-LABEL "Claim  Official#" FORMAT "X(16)":U
      CLAIMS.DateOccured COLUMN-LABEL "Date of Loss" FORMAT "99/99/9999":U
            WIDTH 13.2
      MOTORCLAIM.PoliceReport COLUMN-LABEL "Police Report" FORMAT "X(20)":U
            WIDTH 14.4
      ClmDetails.PlateNo COLUMN-LABEL "Plate No" FORMAT "X(15)":U
            WIDTH 16.2
      ClmDetails.DriverName FORMAT "X(40)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 123.2 BY 10.67
         FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     B_OK AT ROW 1.19 COL 3.6 HELP
          "Return Selected Item(s)" NO-TAB-STOP 
     B_Cancel AT ROW 1.19 COL 9.4 NO-TAB-STOP 
     LL_TotalLoss AT ROW 1.43 COL 16.6
     cLocation AT ROW 2.19 COL 62 COLON-ALIGNED
     RB_WHo AT ROW 2.19 COL 91 NO-LABEL
     cStatus AT ROW 2.33 COL 26.8 COLON-ALIGNED
     LC_Report AT ROW 3.29 COL 62 COLON-ALIGNED
     iDay AT ROW 3.43 COL 26.8 COLON-ALIGNED
     iMonth AT ROW 3.43 COL 32.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     iYear AT ROW 3.43 COL 37.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     cChassis AT ROW 4.38 COL 62 COLON-ALIGNED
     cBrand AT ROW 4.38 COL 89.4 COLON-ALIGNED
     LC_Plate AT ROW 4.52 COL 26.8 COLON-ALIGNED
     cDriver AT ROW 5.48 COL 62 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     cEngine AT ROW 5.62 COL 26.8 COLON-ALIGNED
     Bn-Find AT ROW 6.57 COL 88.8
     Bn-Excel AT ROW 6.57 COL 106
     cPHolder AT ROW 6.67 COL 26.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     Help-Brw AT ROW 8.19 COL 1.8
     RECT-177 AT ROW 1.14 COL 1.8
     SPACE(0.59) SKIP(10.99)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Advanced Motor Claim Search".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: T-ClaimantDetails T "?" NO-UNDO ims ClmDetails
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB Help-Brw cPHolder Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Bn-Excel IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cLocation IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN cPHolder IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR FILL-IN cStatus IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iDay IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR FILL-IN iMonth IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR FILL-IN iYear IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR FILL-IN LC_Report IN FRAME Dialog-Frame
   1                                                                    */
/* SETTINGS FOR RECTANGLE RECT-177 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Help-Brw
/* Query rebuild information for BROWSE Help-Brw
     _TblList          = "ims.ClmDetails,ims.CLAIMS OF ims.ClmDetails,ims.MOTORCLAIM OF ims.ClmDetails,ims.POLCOM OF ims.CLAIMS"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "ims.ClmDetails.WordIdx contains cIndex"
     _Where[2]         = "ims.CLAIMS.ClaimSerNo = ClmDetails.ClaimSerNo"
     _FldNameList[1]   > "_<CALC>"
"TRIM(POLCOM.Product) + ""/"" + TRIM(STRING(POLCOM.Policy_No ))" "Policy#" "X(15)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > "_<CALC>"
"TRIM(CLAIMS.Sub_Journal) + ""/"" + STRING(CLAIMS.ClaimYear, ""9999"") + ""/"" + TRIM(STRING(CLAIMS.ClaimNo))" "Claim  Official#" "X(16)" ? ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.CLAIMS.DateOccured
"CLAIMS.DateOccured" "Date of Loss" ? "date" ? ? ? ? ? ? no ? no no "13.2" yes no no "U" "" ""
     _FldNameList[4]   > ims.MOTORCLAIM.PoliceReport
"MOTORCLAIM.PoliceReport" "Police Report" ? "character" ? ? ? ? ? ? no ? no no "14.4" yes no no "U" "" ""
     _FldNameList[5]   > ims.ClmDetails.PlateNo
"ClmDetails.PlateNo" "Plate No" ? "character" ? ? ? ? ? ? no ? no no "16.2" yes no no "U" "" ""
     _FldNameList[6]   = ims.ClmDetails.DriverName
     _Query            is OPENED
*/  /* BROWSE Help-Brw */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Advanced Motor Claim Search */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-Excel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Excel Dialog-Frame
ON CHOOSE OF Bn-Excel IN FRAME Dialog-Frame /* Print */
DO:
  FIND FIRST T-ClaimantDetails NO-LOCK NO-ERROR.
  IF NOT AVAIL T-ClaimantDetails THEN DO:
      MESSAGE "There's nothing to Print!"
          VIEW-AS ALERT-BOX INFORMATION.
      RETURN NO-APPLY.
  END.
  RUN ExportToExcel.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn-Find
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn-Find Dialog-Frame
ON CHOOSE OF Bn-Find IN FRAME Dialog-Frame /* Find Claims */
DO:
  RUN ValidateData.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  RUN FindMotorClaims.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  RUN OpenQuery.
  APPLY "ENTRY" TO HELP-BRW. 
  ASSIGN Bn-Excel:SENSITIVE = TRUE. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel Dialog-Frame
ON CHOOSE OF B_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
  /*{help\FH-Cancl.i}*/
    APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK Dialog-Frame
ON CHOOSE OF B_OK IN FRAME Dialog-Frame /* Select */
DO:
  /*APPLY "DEFAULT-ACTION" TO HELP-BRW IN FRAME HELP-FRAME.*/
    ASSIGN P_Return = Claims.ClaimSerno.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cBrand
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cBrand Dialog-Frame
ON LEAVE OF cBrand IN FRAME Dialog-Frame /* Brand */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cChassis
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cChassis Dialog-Frame
ON LEAVE OF cChassis IN FRAME Dialog-Frame /* Chassis No */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cDriver
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cDriver Dialog-Frame
ON LEAVE OF cDriver IN FRAME Dialog-Frame /* Driver */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cEngine
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cEngine Dialog-Frame
ON LEAVE OF cEngine IN FRAME Dialog-Frame /* Engine No */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cLocation
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cLocation Dialog-Frame
ON HELP OF cLocation IN FRAME Dialog-Frame /* Location */
DO:
  DEF VAR LC_Program AS CHAR NO-UNDO.

  ASSIGN LC_Work = ""
         LC_Program = "Help\Help-MotorClm.w".
  RUN VALUE (LC_Program)("TLLocation",YES,INPUT-OUTPUT LC_Work).

  IF LC_work <> ""AND  NUM-ENTRIES(LC_work,"!") <> 2 /* multiple selection */ THEN DO :
      MESSAGE "Please select one Location!" 
          VIEW-AS ALERT-BOX ERROR.
      APPLY "Help" TO SELF.
  END.
  IF LC_work <> "" THEN DO:
      FIND Codes WHERE Codes.Tbl_Name = "TLLocation" 
                   AND Codes.CODE      = SUBSTR(ENTRY(1,LC_Work),2) NO-LOCK NO-ERROR.
      ASSIGN cLocation     = Codes.CODE
             cLocation:SCREEN-VALUE = cLocation .
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cLocation Dialog-Frame
ON LEAVE OF cLocation IN FRAME Dialog-Frame /* Location */
DO:
  ASSIGN {&Self-Name}.
  IF cLocation = "" THEN RETURN "".
  FIND Codes WHERE Codes.Tbl_Name = "TLLocation"
               AND Codes.CODE     = cLocation NO-LOCK NO-ERROR.
  IF NOT AVAIL Codes THEN DO:
      APPLY "Help" TO SELF.
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cPHolder
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cPHolder Dialog-Frame
ON LEAVE OF cPHolder IN FRAME Dialog-Frame /* P/Holder */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cStatus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cStatus Dialog-Frame
ON HELP OF cStatus IN FRAME Dialog-Frame /* Status Code */
DO:
  DEF VAR LC_Program AS CHAR NO-UNDO.

  ASSIGN LC_Work = ""
         LC_Program  = "Help\Help-MotorClm.w".
  RUN VALUE (LC_Program)("TLStatus",YES,INPUT-OUTPUT LC_Work).

  IF LC_work <> "" AND  NUM-ENTRIES(LC_work,"!") <> 2 /* multiple selection */ THEN DO :
      MESSAGE "Please select one Status!" 
          VIEW-AS ALERT-BOX ERROR.
      APPLY "Help" TO SELF.
  END.
  IF LC_work <> "" THEN DO:
      FIND Codes WHERE Codes.Tbl_Name = "TLStatus" 
                   AND Codes.CODE      = SUBSTR(ENTRY(1,LC_Work),2) NO-LOCK NO-ERROR.
      ASSIGN cStatus     = Codes.CODE
             cStatus:SCREEN-VALUE = cStatus.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cStatus Dialog-Frame
ON LEAVE OF cStatus IN FRAME Dialog-Frame /* Status Code */
DO:
  ASSIGN {&Self-Name}.
  IF cStatus = "" THEN RETURN "".
  FIND Codes WHERE Codes.Tbl_Name = "TLStatus"
               AND Codes.CODE     = cStatus NO-LOCK NO-ERROR.
  IF NOT AVAIL Codes THEN DO:
      APPLY "Help" TO SELF.
      RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Help-Brw
&Scoped-define SELF-NAME Help-Brw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Help-Brw Dialog-Frame
ON DEFAULT-ACTION OF Help-Brw IN FRAME Dialog-Frame
/*OR ENTER OF HELP-BRW IN FRAME HELP-FRAME*/
DO:
  /*{help\FH-Deflt.i}*/
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Help-Brw Dialog-Frame
ON ENTRY OF Help-Brw IN FRAME Dialog-Frame
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Help-Brw Dialog-Frame
ON MOUSE-SELECT-DBLCLICK OF Help-Brw IN FRAME Dialog-Frame
DO:
  IF AVAIL Claims THEN ASSIGN P_Return = Claims.ClaimSerno.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Help-Brw Dialog-Frame
ON VALUE-CHANGED OF Help-Brw IN FRAME Dialog-Frame
DO:
  IF AVAIL Claims THEN ASSIGN P_Return = Claims.ClaimSerno. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iDay
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iDay Dialog-Frame
ON LEAVE OF iDay IN FRAME Dialog-Frame /* Date of Loss */
DO:
    ASSIGN {&Self-Name}.
    IF iDay > 31 THEN DO:
        MESSAGE "The Day of a date is wrong!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iMonth
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iMonth Dialog-Frame
ON LEAVE OF iMonth IN FRAME Dialog-Frame
DO:
  ASSIGN {&Self-Name}.
  IF iMonth > 12 THEN DO:
        MESSAGE "The Month of a date is wrong!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iYear
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iYear Dialog-Frame
ON LEAVE OF iYear IN FRAME Dialog-Frame
DO:
  ASSIGN {&Self-Name}.
  IF iYear <> 0 AND iYear < (YEAR(TODAY) - 100) OR iYear > YEAR(TODAY) THEN DO:
        MESSAGE "The Year of a date is wrong!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Plate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Plate Dialog-Frame
ON LEAVE OF LC_Plate IN FRAME Dialog-Frame /* Plate No */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Report
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Report Dialog-Frame
ON LEAVE OF LC_Report IN FRAME Dialog-Frame /* Police Report */
DO:
  ASSIGN {&Self-Name}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_TotalLoss
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_TotalLoss Dialog-Frame
ON VALUE-CHANGED OF LL_TotalLoss IN FRAME Dialog-Frame /* Total Loss */
DO:
  ASSIGN {&Self-Name}.
  IF LL_TotalLoss THEN DO:
      ASSIGN cStatus:SENSITIVE   = TRUE
             cLocation:SENSITIVE = TRUE. 
  END.
  ELSE DO:
      ASSIGN cStatus:SENSITIVE   = FALSE
             cLocation:SENSITIVE = FALSE .
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME RB_WHo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL RB_WHo Dialog-Frame
ON VALUE-CHANGED OF RB_WHo IN FRAME Dialog-Frame
DO:
    ASSIGN {&Self-Name}.
/*     DO WITH FRAME Dialog-Frame :                   */
/*         IF RB_Who = "Y" THEN                       */
/*             DISABLE {&List-1}.                     */
/*         ELSE DO:                                   */
/*             IF RB_Who =  "B" THEN DO:              */
/*                 ENABLE {&List-1}.                  */
/*                 ASSIGN cPHolder:SENSITIVE = FALSE. */
/*             END.                                   */
/*             ELSE DO:                               */
/*                 ENABLE {&List-1}.                  */
/*             END.                                   */
/*         END.                                       */
/*     END.                                           */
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
  {incl\ExclProc.i}.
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
  DISPLAY LL_TotalLoss cLocation RB_WHo cStatus LC_Report iDay iMonth iYear 
          cChassis cBrand LC_Plate cDriver cEngine cPHolder 
      WITH FRAME Dialog-Frame.
  ENABLE B_OK B_Cancel LL_TotalLoss RB_WHo LC_Report iDay iMonth iYear cChassis 
         cBrand LC_Plate cDriver cEngine Bn-Find cPHolder Help-Brw 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ExportToExcel Dialog-Frame 
PROCEDURE ExportToExcel :
DEF VAR LI_NBR          AS INT  NO-UNDO.
DEF VAR LC_FileName     AS CHAR NO-UNDO.

/* HEADER */
ASSIGN LC_FileName = SESSION:TEMP-DIRECTORY + "MotorClmHdr.txt " .
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       "D" + STRING(TODAY,"99/99/9999")
       "T" + STRING(Time, "HH:MM").

ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = "N" 
       cXLSNRec      = "1".

OUTPUT STREAM DataStream CLOSE.

/* RECORDS */
ASSIGN LC_FileName   = SESSION:TEMP-DIRECTORY + "MotorClmRec.txt " 
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",N".             
OUTPUT STREAM DataStream TO VALUE(LC_FileName).

/* MAIN LOOP */                       
FOR EACH T-ClaimantDetails NO-LOCK,
    EACH Claims     WHERE Claims.ClaimSerNo     = T-ClaimantDetails.ClaimSerNo NO-LOCK,
    EACH MotorClaim WHERE MotorClaim.ClaimSerNo = Claims.ClaimSerNo NO-LOCK,
    EACH Polcom     WHERE Polcom.Pol_SerNo      = Claims.Pol_SerNo NO-LOCK:
    FIND Persons WHERE Persons.Pin = T-ClaimantDetails.WHEREInsured NO-LOCK NO-ERROR.
        EXPORT STREAM DataStream DELIMITER ","
            Claims.Product + "/" + STRING(Claims.Policy_No)
            Claims.Sub_Journal + "/" + STRING(Claims.ClaimYear,"9999") + "/" + STRING(Claims.ClaimNo)
            STRING(Claims.DateOccured,"99/99/9999")
            MotorClaim.PoliceReport
            T-ClaimantDetails.PlateNo
            T-ClaimantDetails.DriverName 
            Polcom.PolicyName
            T-ClaimantDetails.ChassisNo
            T-ClaimantDetails.EngineNo
            (IF T-ClaimantDetails.ClaimantNo = 1 THEN "OD" ELSE "TP")
            (IF AVAIL Persons THEN {Incl\FullName.i} + "(" + STRING(T-ClaimantDetails.WhereInsured) + ")" ELSE "")
            T-ClaimantDetails.FPolicyNo. 
            ASSIGN Li_Nbr = Li_Nbr + 1 .
END. /*for each */                  

OUTPUT STREAM DataStream CLOSE.

ASSIGN LI_NBR          = (IF LI_NBR = 0 THEN 1 ELSE LI_NBR)
       cXLSNRec        = cXLSNRec + "," + TRIM(STRING(LI_NBR,">>>>>>>>9"))
       cORgXLS         = {&path_name} + "MotorClm.xls" 
       cXLSFile        = SESSION:TEMP-DIRECTORY + "MotorClm.xls" 
       cXLSCaption     = "Report for Motor Claims"
       iXLSSetupSheet  = 3
       iHideSheetsFrom = 2
       lXLSDelFiles    = NO
       hXLSParentHndl  = FRAME Dialog-Frame:HANDLE .
RUN CreateExcel.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FindMotorClaims Dialog-Frame 
PROCEDURE FindMotorClaims :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i         AS INT  NO-UNDO.
DEF VAR j         AS INT  NO-UNDO.
DEF VAR LC_Entry  AS CHAR NO-UNDO.
DEF VAR LC_Driver AS CHAR NO-UNDO.
DEF VAR LC_Holder AS CHAR NO-UNDO.
DEF VAR LC_Brand  AS CHAR NO-UNDO.
DEF VAR LC_Result AS CHAR NO-UNDO.

ASSIGN LC_Search = "" 
       cIndex    = "".

FOR EACH T-ClaimantDetails:
    DELETE T-ClaimantDetails.
END.

DO WITH FRAME Dialog-FRAME:
    
    IF Rb_Who = "Y" OR Rb_Who = "N" THEN
        ASSIGN cIndex = cIndex + " TP#" + Rb_Who. 
    ELSE
        ASSIGN cIndex = cIndex + " TP#*".

    IF LC_Report <> "" THEN
        ASSIGN cIndex    = cIndex + " REP#" + TRIM(LC_Report).

    IF LL_TotalLoss THEN DO:
        IF cStatus <> "" THEN
            ASSIGN cIndex = cIndex + " TL#" + TRIM(cStatus).
        ELSE
            ASSIGN cIndex = cIndex + " TL#*".
    END.

    IF LL_TotalLoss AND cLocation <> "" THEN
        ASSIGN cIndex = cIndex + " LOC#" + TRIM(cLocation).
        
    IF LC_Plate <> "" THEN
        ASSIGN cIndex    = cIndex + " PL#" + LC_Plate .
               
    IF cChassis <> "" THEN
        ASSIGN cIndex    = cIndex + " CHS#" + cChassis.
                                                       
    IF cEngine <> "" THEN
        ASSIGN cIndex    = cIndex + " EG#" + cEngine.
    
    IF iYear <> 0 THEN DO:
        ASSIGN cIndex = cIndex + " DAT#" + TRIM(STRING(iYear),"9999")
                      + (IF iMonth = 0 THEN "*" ELSE (IF iDay = 0 THEN TRIM(STRING(ENTRY(iMonth,LC_Month))) + "*" ELSE
                       TRIM(STRING(ENTRY(iMonth,LC_Month))) + TRIM(STRING(iDay,"99"))     )) .
    END.
    
    IF cDriver  <> "" THEN RUN FixString (cDriver,  OUTPUT LC_Driver).
    IF cPHolder <> "" THEN RUN FixString (cPHolder, OUTPUT LC_Holder).
    IF cBrand   <> "" THEN RUN FixString (cBrand,   OUTPUT LC_Brand).

    IF LC_Driver <> "" THEN
        DO j = 1 TO NUM-ENTRIES(LC_Driver, " "):
            ASSIGN cIndex = cIndex + " DRV#" + ENTRY(j,LC_Driver, " ") .
        END.

    IF LC_Brand <> "" THEN
        DO j = 1 TO NUM-ENTRIES(LC_Brand, " "):
            ASSIGN cIndex    = cIndex + " BRD#" + ENTRY(j,LC_Brand, " ") .
        END.

    IF LC_Holder <> "" THEN
        DO j = 1 TO NUM-ENTRIES(LC_Holder, " "):
            ASSIGN cIndex = cIndex + " HLD#" + ENTRY(j,LC_Holder, " ").
        END.

    FOR EACH ClmDetails WHERE ClmDetails.WordIdx CONTAINS cIndex NO-LOCK,
        EACH Claims     WHERE Claims.ClaimSerNo = ClmDetails.ClaimSerNo NO-LOCK :
        CREATE T-ClaimantDetails.
        BUFFER-COPY ClmDetails TO T-ClaimantDetails .
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FixString Dialog-Frame 
PROCEDURE FixString :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
    DEF INPUT  PARAM cString  AS CHAR NO-UNDO.
    DEF OUTPUT PARAM cFString AS CHAR NO-UNDO.

    DEF VAR iCount   AS INT  NO-UNDO.
    DEF VAR nEntries AS INT  NO-UNDO.
    DEF VAR LC_Entry AS CHAR NO-UNDO.

   ASSIGN nEntries = NUM-ENTRIES(cString, " ").
   DO iCount = 1 TO nEntries:
       ASSIGN LC_Entry = ENTRY(iCount,cString," ").
       IF LENGTH(LC_Entry) < 3 THEN NEXT.
       ASSIGN cFString = cFString + " " + LC_Entry. 
   END.
   ASSIGN cFString = TRIM(cFString).
   RETURN cFString.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Dialog-Frame 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-FRAME:
    OPEN QUERY HELP-BRW  
        FOR EACH ClmDetails WHERE ClmDetails.WordIdx CONTAINS cIndex NO-LOCK,
            EACH Claims     WHERE Claims.ClaimSerNo = ClmDetails.ClaimSerNo NO-LOCK,                   
            EACH MOTORCLAIM OF Claims NO-LOCK,                                               
            EACH POLCOM OF Claims NO-LOCK.  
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
DO WITH FRAME Dialog-Frame :
    /*ASSIGN cPHolder:SENSITIVE = FALSE.*/
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateData Dialog-Frame 
PROCEDURE ValidateData :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF VAR LC_Result AS CHAR NO-UNDO.

DO WITH FRAME Dialog-Frame:
    ASSIGN LC_Report  = TRIM(REPLACE(LC_Report, " ", ""))
           LC_Plate   = TRIM(REPLACE(LC_Plate, " ", "")) 
           cChassis   = TRIM(REPLACE(cChassis, " ", ""))
           cEngine    = TRIM(REPLACE(cEngine, " " ,""))
           cDriver    = TRIM(cDriver)  
           CPHolder   = TRIM(CPHolder) 
           cBrand     = TRIM(cBrand)
           cLocation  = TRIM(cLocation)
           RB_Who iDay iMonth iYear.
    
    IF iMonth = 0 AND iDay <> 0 THEN DO:
        MESSAGE "The month of the date is empty!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    IF iYear = 0 AND iMonth <> 0 THEN DO:
        MESSAGE "The year of the date is empty!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    IF iYear = 0 AND iDay <> 0 THEN DO:
        MESSAGE "The day of the date is empty!"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
    IF iDay <> 0 AND iMonth <> 0 AND iYear <> 0 THEN DO:
        RUN Lib\ChkDate.p(STRING(iDay) + "/" + STRING(iMonth) + "/" + STRING(iYear) , OUTPUT LC_Result).
        IF LC_Result = "NO" THEN DO:
            MESSAGE "The Date is Wrong!"
                VIEW-AS ALERT-BOX ERROR.
            RETURN "Error".
        END.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

