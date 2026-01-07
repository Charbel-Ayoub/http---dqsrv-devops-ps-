&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE SHARED TEMP-TABLE TT-GRPMBSI LIKE GRPMBSI
       FIELD ProrataGross LIKE GRPMBSI.BnfGrossPrem
       FIELD NbrClaims AS INT FORMAT ">>>,>>9"
       FIELD TotIPClaims AS DEC FORMAT ">>>,>>>,>>>,>>9.99<".


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\group\mdgsa\CertDetails.w
  Description: Certificate Premium Details
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.       */
/*----------------------------------------------------------------------*/
{incl\sysvar.i}
{incl\GetProg.i}

/* Parameters Definitions ---                                           */
DEF INPUT PARAMETER PI_GrpSerNo LIKE GROUPS.Grp_SerNo NO-UNDO.
DEF INPUT PARAMETER PI_GrpCertNo LIKE GRPMBR.Grp_CertNo NO-UNDO.
DEF INPUT PARAMETER PC_Header AS CHAR NO-UNDO.

/* Local Variable Definitions ---                                       */
DEF VAR LC_Program AS CHAR NO-UNDO.
DEF VAR cCur_Code AS CHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MBR-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES TT-GRPMBSI GBENEFIT GRPCVR CURRENCY MSMADEP

/* Definitions for BROWSE MBR-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-MBR-BRW TT-GRPMBSI.Dep_no GetInsName(TT-GRPMBSI.PIN, MSMADEP.DepName) TT-GRPMBSI.Age ENTRY(INDEX("01234", TT-GRPMBSI.DepRelation), "Self,Spouse,Child,Parent,Other") MSMADEP.Gender TT-GRPMBSI.GCV_BnfID + "." + TT-GRPMBSI.GCV_OptID CURRENCY.Cur_Short TT-GRPMBSI.BnfSI TT-GRPMBSI.IP_Class TT-GRPMBSI.OPCode TT-GRPMBSI.BnfGrossPrem TT-GRPMBSI.BnfPrem TT-GRPMBSI.BnfCharges TT-GRPMBSI.BnfCost TT-GRPMBSI.BnfStamps TT-GRPMBSI.BnfTax TT-GRPMBSI.Penalty TT-GRPMBSI.AuthAmt TT-GRPMBSI.TotClaims (IF TT-GRPMBSI.BnfSubType <> "" THEN (TT-GRPMBSI.BnfSubType + ":" + TRIM(STRING(TT-GRPMBSI.BnfSubValue))) ELSE "") TT-GRPMBSI.EmpShare TT-GRPMBSI.BnfRIPrem /* TT-GRPMBSI.BnfAccum */ DECIMAL(ENTRY(1,TT-GRPMBSI.RI-DistList)) DECIMAL(ENTRY(2,TT-GRPMBSI.RI-DistList)) DECIMAL(ENTRY(3,TT-GRPMBSI.RI-DistList)) DECIMAL(ENTRY(4,TT-GRPMBSI.RI-DistList)) DECIMAL(ENTRY(5,TT-GRPMBSI.RI-DistList)) /* DECIMAL(ENTRY(6,TT-GRPMBSI.RI-DistList)) DECIMAL(ENTRY(7,TT-GRPMBSI.RI-DistList)) DECIMAL(ENTRY(8,TT-GRPMBSI.RI-DistList)) */   
&Scoped-define ENABLED-FIELDS-IN-QUERY-MBR-BRW   
&Scoped-define SELF-NAME MBR-BRW
&Scoped-define QUERY-STRING-MBR-BRW FOR EACH TT-GRPMBSI WHERE TT-GRPMBSI.Grp_SerNo = PI_GrpSerNo                              AND TT-GRPMBSI.Grp_CertNo = PI_GrpCertNo NO-LOCK, ~
                  EACH GBENEFIT WHERE GBENEFIT.GB_Minor  = TT-GRPMBSI.GCV_BnfID NO-LOCK, ~
                  EACH GRPCVR WHERE GRPCVR.Grp_Serial = TT-GRPMBSI.Grp_Serial                          AND GRPCVR.GCV_BnfID = TT-GRPMBSI.GCV_BnfID                          AND GRPCVR.GCV_OptID = TT-GRPMBSI.GCV_OptID NO-LOCK, ~
                  EACH CURRENCY WHERE CURRENCY.Cur_Code = (IF GRPCVR.Cur_Code = ""                                                        THEN cCur_Code                                                        ELSE GRPCVR.Cur_Code) NO-LOCK, ~
                  EACH MSMADEP WHERE MSMADEP.Product = "_GR"                           AND MSMADEP.Policy_No = PI_GrpSerNo                           AND MSMADEP.CertNo = PI_GrpCertNo                           AND MSMADEP.CertNo = TT-GRPMBSI.Grp_CertNo                           AND MSMADEP.Dep_No = TT-GRPMBSI.Dep_No                           AND MSMADEP.RecType = TT-GRPMBSI.RecType NO-LOCK
&Scoped-define OPEN-QUERY-MBR-BRW OPEN QUERY {&SELF-NAME}        FOR EACH TT-GRPMBSI WHERE TT-GRPMBSI.Grp_SerNo = PI_GrpSerNo                              AND TT-GRPMBSI.Grp_CertNo = PI_GrpCertNo NO-LOCK, ~
                  EACH GBENEFIT WHERE GBENEFIT.GB_Minor  = TT-GRPMBSI.GCV_BnfID NO-LOCK, ~
                  EACH GRPCVR WHERE GRPCVR.Grp_Serial = TT-GRPMBSI.Grp_Serial                          AND GRPCVR.GCV_BnfID = TT-GRPMBSI.GCV_BnfID                          AND GRPCVR.GCV_OptID = TT-GRPMBSI.GCV_OptID NO-LOCK, ~
                  EACH CURRENCY WHERE CURRENCY.Cur_Code = (IF GRPCVR.Cur_Code = ""                                                        THEN cCur_Code                                                        ELSE GRPCVR.Cur_Code) NO-LOCK, ~
                  EACH MSMADEP WHERE MSMADEP.Product = "_GR"                           AND MSMADEP.Policy_No = PI_GrpSerNo                           AND MSMADEP.CertNo = PI_GrpCertNo                           AND MSMADEP.CertNo = TT-GRPMBSI.Grp_CertNo                           AND MSMADEP.Dep_No = TT-GRPMBSI.Dep_No                           AND MSMADEP.RecType = TT-GRPMBSI.RecType NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MBR-BRW TT-GRPMBSI GBENEFIT GRPCVR CURRENCY ~
MSMADEP
&Scoped-define FIRST-TABLE-IN-QUERY-MBR-BRW TT-GRPMBSI
&Scoped-define SECOND-TABLE-IN-QUERY-MBR-BRW GBENEFIT
&Scoped-define THIRD-TABLE-IN-QUERY-MBR-BRW GRPCVR
&Scoped-define FOURTH-TABLE-IN-QUERY-MBR-BRW CURRENCY
&Scoped-define FIFTH-TABLE-IN-QUERY-MBR-BRW MSMADEP


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MBR-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cHeader B_Print Btn_OK MBR-BRW cCover ~
RECT-96 
&Scoped-Define DISPLAYED-OBJECTS cHeader cCover 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetInsName MAIN-FRAME 
FUNCTION GetInsName RETURNS CHARACTER
( PI_PIN AS INT, PC_Name AS CHAR)  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Print 
     IMAGE-UP FILE "icons/print_u.bmp":U
     IMAGE-DOWN FILE "icons/print_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/print_h.bmp":U
     LABEL "Print":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Print"
     BGCOLOR 8 .

DEFINE VARIABLE cHeader AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 127.8 BY 2.1
     BGCOLOR 15 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE cCover AS CHARACTER FORMAT " X(256)":U 
     LABEL "Cover" 
      VIEW-AS TEXT 
     SIZE 134.6 BY .81
     BGCOLOR 14 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE RECTANGLE RECT-96
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13 BY 1.43.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MBR-BRW FOR 
      TT-GRPMBSI, 
      GBENEFIT, 
      GRPCVR, 
      CURRENCY, 
      MSMADEP SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MBR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MBR-BRW MAIN-FRAME _FREEFORM
  QUERY MBR-BRW NO-LOCK DISPLAY
      TT-GRPMBSI.Dep_no     COLUMN-LABEL "D#" FORMAT ">>" COLUMN-FGCOLOR 4
      GetInsName(TT-GRPMBSI.PIN, MSMADEP.DepName) COLUMN-LABEL "Insured's Name" FORMAT "X(31)"
      TT-GRPMBSI.Age COLUMN-LABEL "Age" FORMAT ">>9"
      ENTRY(INDEX("01234", TT-GRPMBSI.DepRelation), "Self,Spouse,Child,Parent,Other")
                     COLUMN-LABEL "Relation" FORMAT "X(7)"
      MSMADEP.Gender COLUMN-LABEL "Sex" FORMAT " X"
      TT-GRPMBSI.GCV_BnfID + "." + TT-GRPMBSI.GCV_OptID COLUMN-LABEL "Benefit" FORMAT "X(6)"
      CURRENCY.Cur_Short COLUMN-LABEL "SI C/Y" FORMAT "X(6)"
      TT-GRPMBSI.BnfSI COLUMN-LABEL "Sum Insured" FORMAT ">>>,>>>,>>9"
      TT-GRPMBSI.IP_Class COLUMN-LABEL "I/P" FORMAT " X(1)"
      TT-GRPMBSI.OPCode   COLUMN-LABEL "O/P" FORMAT " X(1)"
      TT-GRPMBSI.BnfGrossPrem FORMAT "->,>>>,>>9.99<" COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      TT-GRPMBSI.BnfPrem FORMAT "->>>>,>>9.99<" COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      TT-GRPMBSI.BnfCharges   FORMAT "->,>>>,>>9.99<" COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      TT-GRPMBSI.BnfCost      FORMAT "->,>>>,>>9.99<" COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      TT-GRPMBSI.BnfStamps    FORMAT "->,>>>,>>9.99<" COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      TT-GRPMBSI.BnfTax       FORMAT "->,>>>,>>9.99<" COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      TT-GRPMBSI.Penalty   COLUMN-LABEL "Penalty" FORMAT "->,>>>,>>9.99<" COLUMN-FGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      TT-GRPMBSI.AuthAmt   COLUMN-LABEL "Authorized" FORMAT "->,>>>,>>9.99<" COLUMN-FGCOLOR 9 LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      TT-GRPMBSI.TotClaims COLUMN-LABEL "Claims" FORMAT "->>,>>>,>>9.99<" COLUMN-FGCOLOR 12 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
      (IF TT-GRPMBSI.BnfSubType <> "" THEN (TT-GRPMBSI.BnfSubType +  ":" + TRIM(STRING(TT-GRPMBSI.BnfSubValue))) ELSE "") COLUMN-LABEL " Substandard" FORMAT "X(14)"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      TT-GRPMBSI.EmpShare COLUMN-LABEL " E/Share" FORMAT "->,>>>,>>9.99<"
      TT-GRPMBSI.BnfRIPrem COLUMN-LABEL " R/I Prem." FORMAT "->,>>>,>>9.99<"
            COLUMN-FGCOLOR 14 COLUMN-BGCOLOR 7 LABEL-FGCOLOR 7 LABEL-BGCOLOR 14
      /*
      TT-GRPMBSI.BnfAccum COLUMN-LABEL " Accumulation" FORMAT ">>>,>>>,>>>"
            COLUMN-FGCOLOR 12 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      */
      DECIMAL(ENTRY(1,TT-GRPMBSI.RI-DistList)) COLUMN-LABEL " Facultative" FORMAT ">>,>>>,>>>,>>>"
            COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      DECIMAL(ENTRY(2,TT-GRPMBSI.RI-DistList)) COLUMN-LABEL " Q / Share" FORMAT ">>,>>>,>>>,>>>"
            COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      DECIMAL(ENTRY(3,TT-GRPMBSI.RI-DistList)) COLUMN-LABEL " Surplus-1" FORMAT ">>,>>>,>>>,>>>"
            COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      DECIMAL(ENTRY(4,TT-GRPMBSI.RI-DistList)) COLUMN-LABEL " Surplus-2" FORMAT ">>,>>>,>>>,>>>"
            COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      DECIMAL(ENTRY(5,TT-GRPMBSI.RI-DistList)) COLUMN-LABEL " Surplus-3" FORMAT ">>,>>>,>>>,>>>"
            COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      /*
      DECIMAL(ENTRY(6,TT-GRPMBSI.RI-DistList)) COLUMN-LABEL " FacOB - 1" FORMAT ">>,>>>,>>>,>>>"
            COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      DECIMAL(ENTRY(7,TT-GRPMBSI.RI-DistList)) COLUMN-LABEL " FacOB - 2" FORMAT ">>,>>>,>>>,>>>"
            COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      DECIMAL(ENTRY(8,TT-GRPMBSI.RI-DistList)) COLUMN-LABEL " FacOB - 3" FORMAT ">>,>>>,>>>,>>>"
            COLUMN-FGCOLOR 0 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 0
      */
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 142 BY 10.71
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .62 EXPANDABLE TOOLTIP "Premium Details".


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cHeader AT ROW 1.05 COL 1.6 NO-LABEL
     B_Print AT ROW 1.14 COL 130.8 HELP
          "Exit this Process"
     Btn_OK AT ROW 1.14 COL 136.8 HELP
          "Exit this Process"
     MBR-BRW AT ROW 3.38 COL 1
     cCover AT ROW 14.33 COL 6.2 COLON-ALIGNED
     RECT-96 AT ROW 1.05 COL 130
     SPACE(1.39) SKIP(12.75)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Certificate Dependants Medical Benefits Premium Details".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: TT-GRPMBSI T "SHARED" ? ims GRPMBSI
      ADDITIONAL-FIELDS:
          FIELD ProrataGross LIKE GRPMBSI.BnfGrossPrem
          FIELD NbrClaims AS INT FORMAT ">>>,>>9"
          FIELD TotIPClaims AS DEC FORMAT ">>>,>>>,>>>,>>9.99<"
      END-FIELDS.
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MBR-BRW Btn_OK MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       cHeader:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

ASSIGN 
       MBR-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME     = 2.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MBR-BRW
/* Query rebuild information for BROWSE MBR-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
       FOR EACH TT-GRPMBSI WHERE TT-GRPMBSI.Grp_SerNo = PI_GrpSerNo
                             AND TT-GRPMBSI.Grp_CertNo = PI_GrpCertNo NO-LOCK,
           EACH GBENEFIT WHERE GBENEFIT.GB_Minor  = TT-GRPMBSI.GCV_BnfID NO-LOCK,
           EACH GRPCVR WHERE GRPCVR.Grp_Serial = TT-GRPMBSI.Grp_Serial
                         AND GRPCVR.GCV_BnfID = TT-GRPMBSI.GCV_BnfID
                         AND GRPCVR.GCV_OptID = TT-GRPMBSI.GCV_OptID NO-LOCK,
           EACH CURRENCY WHERE CURRENCY.Cur_Code = (IF GRPCVR.Cur_Code = ""
                                                       THEN cCur_Code
                                                       ELSE GRPCVR.Cur_Code) NO-LOCK,
           EACH MSMADEP WHERE MSMADEP.Product = "_GR"
                          AND MSMADEP.Policy_No = PI_GrpSerNo
                          AND MSMADEP.CertNo = PI_GrpCertNo
                          AND MSMADEP.CertNo = TT-GRPMBSI.Grp_CertNo
                          AND MSMADEP.Dep_No = TT-GRPMBSI.Dep_No
                          AND MSMADEP.RecType = TT-GRPMBSI.RecType NO-LOCK.
     _END_FREEFORM
     _Options          = "NO-LOCK"
     _Where[1]         = "T-GRPMBSI.RecType > LC_RecType
 AND T-GRPMBSI.GCV_BnfID = LC_BnfID
 AND T-GRPMBSI.GCV_OptID = LC_OptID"
     _Query            is OPENED
*/  /* BROWSE MBR-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Certificate Dependants Medical Benefits Premium Details */
DO:
   APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Done */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Print MAIN-FRAME
ON CHOOSE OF B_Print IN FRAME MAIN-FRAME /* Print */
DO:
  RUN PrintReport.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MBR-BRW
&Scoped-define SELF-NAME MBR-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MBR-BRW MAIN-FRAME
ON ENTRY OF MBR-BRW IN FRAME MAIN-FRAME
DO:
   {incl\TM-FixAVC.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MBR-BRW MAIN-FRAME
ON ROW-DISPLAY OF MBR-BRW IN FRAME MAIN-FRAME
DO:
   IF TT-GRPMBSI.Penalty > 0 THEN DO:
      ASSIGN TT-GRPMBSI.Dep_No:BGCOLOR IN BROWSE MBR-BRW = 12
             TT-GRPMBSI.Dep_No:FGCOLOR IN BROWSE MBR-BRW = 15.
   END.
   IF CURRENCY.Cur_Code <> "01" THEN DO:
      ASSIGN CURRENCY.Cur_Short:BGCOLOR IN BROWSE MBR-BRW = 9
             CURRENCY.Cur_Short:FGCOLOR IN BROWSE MBR-BRW = 15
             CURRENCY.Cur_Short:FONT IN BROWSE MBR-BRW = 8
             TT-GRPMBSI.BnfSI:FONT IN BROWSE MBR-BRW = 8.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MBR-BRW MAIN-FRAME
ON VALUE-CHANGED OF MBR-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE TT-GRPMBSI THEN DO:
      cCover:SCREEN-VALUE = GBENEFIT.GB_EngDesc.
   END.
   ELSE DO:
      cCover:SCREEN-VALUE = "".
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
   RUN enable_UI.
   {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
   APPLY "ENTRY" TO MBR-BRW.
   WAIT-FOR CHOOSE OF Btn_OK.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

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
  DISPLAY cHeader cCover 
      WITH FRAME MAIN-FRAME.
  ENABLE cHeader B_Print Btn_OK MBR-BRW cCover RECT-96 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintReport MAIN-FRAME 
PROCEDURE PrintReport :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   MBR-BRW:PRIVATE-DATA = "Certificate Dependants Medical Benefits Premium Details" + chr(10) +
                            "For: " + cHeader + chr(10).
   RUN util\BrwSend.w (MBR-BRW:Handle).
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
   ASSIGN cHeader = PC_Header.
   FIND GROUPS WHERE GROUPS.Grp_SerNo = PI_GrpSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE GROUPS THEN RETURN "NO-GROUP".
   cCur_Code = GROUPS.Cur_Code.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = cCur_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN RETURN "NO-CY".
   cHeader = cHeader + " (Premiums in: " + CURRENCY.Cur_Short + ")".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetInsName MAIN-FRAME 
FUNCTION GetInsName RETURNS CHARACTER
( PI_PIN AS INT, PC_Name AS CHAR) :

{insur\group\GetInsName.i}

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

