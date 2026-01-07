&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-POLCOM FOR ims.POLCOM.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
        File: insur\PolPaym.w
 Description: Payment Frequency and Mode of POLCOM
*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* DQ-CHANGE:  Define MAIN Table, Key, WHERE clause, Order etc...       */

&SCOPED-DEFINE MODULE           POLNTMOD
&SCOPED-DEFINE MAIN-TABLE       POLCOM
/*&SCOPED-DEFINE CAPS-LIST        POLCOM.Agt_Code, POLCOM.IntrodAgt, POLCOM.Col_Code*/
&SCOPED-DEFINE RETURN-LIST      POLCOM.Pay_Mode, POLCOM.Who_Pays
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE
&SCOPED-DEFINE DQNO-HELP        yes
&SCOPED-DEFINE DIRECT-BUSINESS  (POLCOM.Src_of_Bus = "0")

{incl\TM-InitX.i}

/* PARAMETERS DEFINITIONS:                                                    */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF VAR P_Action     AS CHAR  INIT "Edit" NO-UNDO.
 /*DEF SHARED VAR LL_CanEdit    AS LOG  NO-UNDO.
 DEF SHARED VAR LL_1UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_2UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LL_3UWMember  AS LOG  NO-UNDO.
 DEF SHARED VAR LI_UWLevel    AS INT  NO-UNDO.*/

/* DEF PARAMETER BUFFER POLCOM  FOR POLCOM.*/
 DEF PARAMETER BUFFER POLCOM FOR POLCOM.
 DEF INPUT PARAMETER P_PolSerno  AS int NO-UNDO.
 DEF PARAMETER BUFFER PERSONS FOR PERSONS.
 DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
/* DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.*/
/* DEF INPUT PARAMETER P_Action   AS CHAR NO-UNDO.*/
 DEF INPUT PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
&ELSE
/*DEF VAR LL_CanEdit    AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_1UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_2UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LL_3UWMember  AS LOG  INIT yes NO-UNDO.
 DEF VAR LI_UWLevel    AS INT  INIT 0   NO-UNDO.*/
 DEF VAR ENTITY-RECID AS RECID NO-UNDO.
 DEF VAR P_Action     AS CHAR  INIT "Edit" NO-UNDO.
 FIND POLCOM WHERE POLCOM.Pol_SerNo = 1 NO-ERROR.
 IF AVAILABLE POLCOM THEN ENTITY-RECID = RECID(POLCOM).
                     ELSE ENTITY-RECID = ?.
 FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
 FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
/* FIND PRODSTR WHERE PRODSTR.Product = POLCOM.Product
                AND PRODSTR.Str_No  = POLCOM.Str_No NO-LOCK NO-ERROR.
 IF NOT AVAILABLE PRODSTR THEN RETURN "ERROR".*/
&ENDIF

DEF VAR LC_AccPINName AS CHAR NO-UNDO.
DEF VAR LL_Proposal   AS LOG  NO-UNDO.
DEF VAR LI_AgtPIN     AS INT  NO-UNDO.
DEF VAR LC_Pyramid    AS CHAR NO-UNDO.
DEF VAR LC_CurShort   AS CHAR NO-UNDO.
DEF VAR LL_CanEdit    AS LOG  NO-UNDO INIT TRUE.
DEF VAR LL_Motor      AS LOG  NO-UNDO.
DEF VAR LL_OtherBr    AS LOG  NO-UNDO.

DEF VAR LC_MsgLog     AS CHAR NO-UNDO.
DEF VAR LC_OldAgent   AS CHAR NO-UNDO.
DEF VAR LC_OldIntrod  AS CHAR NO-UNDO.
DEF VAR LI_OldInsPIN  AS INT  NO-UNDO.
DEF VAR LC_OldPayMod  AS CHAR NO-UNDO.
DEF VAR LC_OldWhoPays AS CHAR NO-UNDO.
DEF VAR LI_OldAccPIN  AS INT  NO-UNDO.
DEF VAR LI_OldAccPINSeq AS INT  NO-UNDO.
DEF VAR LI_OldAdrSeq  AS INT  NO-UNDO.
DEF VAR LI_OldCCSeq   AS INT  NO-UNDO.
DEF VAR LC_OldColCode AS CHAR NO-UNDO.
DEF VAR LC_OldPolName AS CHAR NO-UNDO.
DEF VAR LL_EditPHName AS LOG NO-UNDO.
DEF VAR LL_EditBenef  AS LOG NO-UNDO.

DEF VAR LD_Com1Rate   AS DEC  NO-UNDO.
DEF VAR LD_Com2Rate   AS DEC  NO-UNDO.
DEF VAR LD_Com3Rate   AS DEC  NO-UNDO.
DEF VAR LI_Com2Period AS INT  NO-UNDO.
DEF VAR LI_Com3Period AS INT  NO-UNDO.

DEF VAR LI_Unpaid       AS INT  NO-UNDO.
DEF VAR LI_InCollection AS INT  NO-UNDO.
DEF VAR LL_OldSpcCom  AS LOG  NO-UNDO.
DEF VAR LD_OldCom1    AS DEC  NO-UNDO.
DEF VAR LD_OldCom2    AS DEC  NO-UNDO.
DEF VAR LI_OldPer2    AS INT  NO-UNDO.
DEF VAR LD_OldCom3    AS DEC  NO-UNDO.
DEF VAR LI_OldPer3    AS INT  NO-UNDO.
DEF VAR LI_IntCom1    AS INT  NO-UNDO.
DEF VAR LI_IntCom2    AS INT  NO-UNDO.
DEF VAR LL_Unpaid     AS LOG  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
POLCOM.Adr_Seq 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Adr_Seq ~{&FP2}Adr_Seq ~{&FP3}
&Scoped-define ENABLED-TABLES POLCOM
&Scoped-define FIRST-ENABLED-TABLE POLCOM
&Scoped-Define ENABLED-OBJECTS B_Done Bn_PolicyName LC_Address LC_ColAdr 
&Scoped-Define DISPLAYED-FIELDS POLCOM.Rec_Type POLCOM.Src_of_Bus ~
POLCOM.OldSystem POLCOM.PolicyName POLCOM.Adr_Seq POLCOM.Col_Code ~
POLCOM.Policy_No POLCOM.Policy_Seq POLCOM.Product POLCOM.Proposal ~
POLCOM.Endors_No 
&Scoped-Define DISPLAYED-OBJECTS LC_Address LC_ColAdr LC_ColCode LI_PIN ~
LC_PINName LC_Product LC_CurCode 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 POLCOM.Rec_Type POLCOM.Src_of_Bus LC_Address ~
LC_ColAdr LC_ColCode LI_PIN LC_PINName POLCOM.Policy_No POLCOM.Product ~
LC_Product POLCOM.Proposal LC_CurCode 
&Scoped-define List-2 POLCOM.Adr_Seq POLCOM.Col_Code 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_PolicyName 
     LABEL "Policy Holder" 
     SIZE 17.8 BY 1.14 TOOLTIP "Edit Policy Holder Name"
     FONT 4.

DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Done":L 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE LC_Address AS CHARACTER 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 50 BY 3.33 TOOLTIP "Policy Legal Address"
     BGCOLOR 15 FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ColAdr AS CHARACTER INITIAL ? 
     VIEW-AS EDITOR SCROLLBAR-VERTICAL
     SIZE 50.2 BY 3.33 TOOLTIP "Policy Collection Address"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ColCode AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 70.2 BY 1.05 TOOLTIP "Collector Name"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CurCode AS CHARACTER FORMAT " X(256)":U 
     LABEL "C/Y" 
      VIEW-AS TEXT 
     SIZE 33.8 BY .62 TOOLTIP "Policy Currency"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PINName AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 57 BY .62 TOOLTIP "Policy Holder"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT " X(256)":U 
      VIEW-AS TEXT 
     SIZE 57 BY .62 TOOLTIP "Insurance Product"
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LI_PIN AS INTEGER FORMAT " >>>>>>>9":U INITIAL 0 
     LABEL "PIN" 
      VIEW-AS TEXT 
     SIZE 13 BY .62 TOOLTIP "Policy Holder PIN"
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-140
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.4 BY 2.62.

DEFINE RECTANGLE RECT-141
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 15.8 BY 2.43.

DEFINE RECTANGLE RECT-60
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 123.4 BY 5.1.

DEFINE RECTANGLE RECT-70
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 123.4 BY 6.1.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     POLCOM.Rec_Type AT ROW 1.38 COL 81.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Proposal", "0":U,
"Policy", "1":U,
"History", "2":U
          SIZE 12.4 BY 2.1 TOOLTIP "Record type"
          FGCOLOR 1 FONT 4
     POLCOM.Src_of_Bus AT ROW 3.33 COL 65.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Direct", "0":U,
"Accepted", "1":U
          SIZE 13.4 BY 1.81 TOOLTIP "Source of Business"
          FGCOLOR 4 FONT 4
     POLCOM.OldSystem AT ROW 4.48 COL 80.6
          VIEW-AS TOGGLE-BOX
          SIZE 15.2 BY .62
          FGCOLOR 3 FONT 4
     B_Done AT ROW 5.43 COL 118.6 HELP
          "Done"
     Bn_PolicyName AT ROW 5.52 COL 100 HELP
          "Modify Policy Holder of an Issued Policy"
     POLCOM.PolicyName AT ROW 5.57 COL 11.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "P/Holder" FORMAT "X(80)"
          VIEW-AS FILL-IN 
          SIZE 85.4 BY 1 TOOLTIP "PolicyHolder Name as it'll be Printed"
          BGCOLOR 15 FGCOLOR 1 FONT 4
     POLCOM.Adr_Seq AT ROW 7.57 COL 12 COLON-ALIGNED AUTO-RETURN 
          LABEL "Address"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_Address AT ROW 7.57 COL 21.2 HELP
          "Policy Legal Address" NO-LABEL
     LC_ColAdr AT ROW 7.57 COL 72.2 HELP
          "Collection Address" NO-LABEL
     POLCOM.Col_Code AT ROW 11 COL 12 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Collector"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_ColCode AT ROW 11 COL 26.6 NO-LABEL
     LI_PIN AT ROW 1.38 COL 7.2 COLON-ALIGNED
     LC_PINName AT ROW 1.38 COL 22.4 NO-LABEL
     POLCOM.Policy_No AT ROW 1.38 COL 102 COLON-ALIGNED AUTO-RETURN  FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 13 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Policy_Seq AT ROW 1.38 COL 115.4 COLON-ALIGNED NO-LABEL FORMAT " 9999"
           VIEW-AS TEXT 
          SIZE 6.4 BY .62
          BGCOLOR 7 FGCOLOR 14 
     POLCOM.Product AT ROW 2.05 COL 11.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT " X(3)"
           VIEW-AS TEXT 
          SIZE 8.6 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_Product AT ROW 2.05 COL 22.4 NO-LABEL
     POLCOM.Proposal AT ROW 2.05 COL 107.8 COLON-ALIGNED AUTO-RETURN 
          LABEL "Proposal" FORMAT " >>>>>>>9"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     LC_CurCode AT ROW 2.71 COL 11.6 COLON-ALIGNED
     POLCOM.Endors_No AT ROW 2.71 COL 107.8 COLON-ALIGNED
          LABEL "Endors.no" FORMAT " >>>>>>>>"
           VIEW-AS TEXT 
          SIZE 14 BY .62
          BGCOLOR 7 FGCOLOR 14 
     RECT-70 AT ROW 1.14 COL 1.8
     RECT-140 AT ROW 1.14 COL 80
     " Source" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 2.71 COL 65.8
          FONT 4
     RECT-141 AT ROW 3 COL 64.6
     " L e g a l    A d d r e s s" VIEW-AS TEXT
          SIZE 23.6 BY .62 AT ROW 6.81 COL 21.4
          FONT 4
     " C o l l e c t i o n   A d d r e s s" VIEW-AS TEXT
          SIZE 30.6 BY .62 AT ROW 6.81 COL 72.2
          FONT 4
     RECT-60 AT ROW 7.14 COL 1.8
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 125.2 BY 11.76
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-POLCOM B "?" ? ims POLCOM
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Non Technical Amendment (External Products)"
         COLUMN             = 13.2
         ROW                = 7.1
         HEIGHT             = 11.86
         WIDTH              = 125.2
         MAX-HEIGHT         = 33.29
         MAX-WIDTH          = 204.8
         VIRTUAL-HEIGHT     = 33.29
         VIRTUAL-WIDTH      = 204.8
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* SETTINGS FOR FILL-IN POLCOM.Adr_Seq IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       POLCOM.Adr_Seq:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Col_Code IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL                                                */
ASSIGN 
       POLCOM.Col_Code:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Endors_No IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR EDITOR LC_Address IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_Address:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR EDITOR LC_ColAdr IN FRAME MAIN-FRAME
   1                                                                    */
ASSIGN 
       LC_ColAdr:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_ColCode IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_CurCode IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_PINName IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LI_PIN IN FRAME MAIN-FRAME
   NO-ENABLE 1                                                          */
/* SETTINGS FOR TOGGLE-BOX POLCOM.OldSystem IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN POLCOM.Policy_No IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME MAIN-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN POLCOM.Product IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-FORMAT                                               */
ASSIGN 
       POLCOM.Product:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN POLCOM.Proposal IN FRAME MAIN-FRAME
   NO-ENABLE 1 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR RECTANGLE RECT-140 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-141 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-60 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-70 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET POLCOM.Rec_Type IN FRAME MAIN-FRAME
   1                                                                    */
/* SETTINGS FOR RADIO-SET POLCOM.Src_of_Bus IN FRAME MAIN-FRAME
   1                                                                    */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = yes.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME POLCOM.Adr_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Adr_Seq MAIN-WIN
ON HELP OF POLCOM.Adr_Seq IN FRAME MAIN-FRAME /* Address */
DO:
   {incl\FldHelp.i "help\adr_no.w(LI_PIN,True, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Adr_Seq MAIN-WIN
ON LEAVE OF POLCOM.Adr_Seq IN FRAME MAIN-FRAME /* Address */
DO:
   ASSIGN {&SELF-NAME}.
   {incl\IFHelpGo.i}
   IF {&SELF-NAME} = 0 THEN DO:
      LC_Address = CRLF + CRLF + " NOT RELATED TO AN ADDRESS! ".
   END.
   ELSE DO:
      FIND ADDRESS WHERE ADDRESS.PIN     = LI_PIN
                     AND ADDRESS.Adr_Seq = {&SELF-NAME} NO-LOCK NO-ERROR.
      IF NOT AVAILABLE ADDRESS THEN DO:
         APPLY "HELP" TO SELF.
         RETURN NO-APPLY.
      END.
      RUN FillAddress.
   END.
   LC_Address:SCREEN-VALUE = LC_Address.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_PolicyName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_PolicyName MAIN-WIN
ON CHOOSE OF Bn_PolicyName IN FRAME MAIN-FRAME /* Policy Holder */
DO:
   ENABLE POLCOM.PolicyName WITH FRAME MAIN-FRAME.
   DISABLE Bn_PolicyName    WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO POLCOM.PolicyName.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Done */
DO:
   DEF VAR LL_Reflected   AS LOG    NO-UNDO.
   IF P_ACTION <> "VIEW" THEN DO:
/*      APPLY "VALUE-CHANGED" TO POLCOM.Pay_Mode.*/
      ASSIGN {&LIST-2}
             {&LIST-3}
             LC_MsgLog = "".
/*             LL_Reflected = LL_Unpaid.*/
   end.
   FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
   APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Col_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Col_Code MAIN-WIN
ON HELP OF POLCOM.Col_Code IN FRAME MAIN-FRAME /* Collector */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_ColCode
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl/fldhelp.i "help/col_code.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Col_Code MAIN-WIN
ON LEAVE OF POLCOM.Col_Code IN FRAME MAIN-FRAME /* Collector */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_ColCode
  &SCOPED-DEFINE DISPLAY-MSG       yes
  ASSIGN {&SELF-NAME}.
  {incl\IfHelpGo.i}
  IF {&SELF-NAME} = "" THEN DO:
     ASSIGN {&DESC-FIELD}:SCREEN-VALUE = "** Collection Done by Agent **".
     RETURN.
  END.
  RUN lib\GetColct.p ({&SELF-NAME}, {&DISPLAY-MSG}, OUTPUT {&DESC-FIELD}).
  IF RETURN-VALUE = "" THEN DO:
     {&DESC-FIELD}:SCREEN-VALUE = {&DESC-FIELD}.
  END.
  ELSE DO:
     APPLY "HELP" TO {&SELF-NAME}.
     RETURN NO-APPLY.
  END.
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.PolicyName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.PolicyName MAIN-WIN
ON END-ERROR OF POLCOM.PolicyName IN FRAME MAIN-FRAME /* P/Holder */
DO:
   ASSIGN POLCOM.PolicyName = LC_OldPolName.
   DISPLAY POLCOM.PolicyName WITH FRAME MAIN-FRAME.
   DISABLE POLCOM.PolicyName WITH FRAME MAIN-FRAME.
   ENABLE  Bn_PolicyName     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.PolicyName MAIN-WIN
ON LEAVE OF POLCOM.PolicyName IN FRAME MAIN-FRAME /* P/Holder */
DO:
   DEF VAR LC_BothNames  AS CHAR        NO-UNDO.
   DEF VAR LC_Token      AS CHAR        NO-UNDO.
   DEF VAR i             AS INT         NO-UNDO.

   ASSIGN LC_Work = {&SELF-NAME}:SCREEN-VALUE.
   {insur\AdjStr.i LC_Work}
   IF TRIM(LC_Work) = "" OR
      LENGTH(TRIM(LC_Work)) < 3 THEN DO:
      ASSIGN {&SELF-NAME}:SCREEN-VALUE = LC_OldPolName
             {&SELF-NAME}.
      DISABLE POLCOM.PolicyName WITH FRAME MAIN-FRAME.
      ENABLE  Bn_PolicyName     WITH FRAME MAIN-FRAME.
      RETURN.
   END.
   ASSIGN LI_Work = NUM-ENTRIES(LC_Work, " ")
          LL_Work = no
          LC_Work = LC_PINName.
   {insur\AdjStr.i LC_Work}
   ASSIGN LC_BothNames = LC_Work.
/*   IF LI_PIN <> POLCOM.InsPIN AND
      POLCOM.InsPIN > 0 THEN DO:
      LC_Work = LC_InsuredName.
      {insur\AdjStr.i LC_Work}
      ASSIGN LC_BothNames = LC_BothNames + " " + LC_Work.
   END.
*/
   DO i = 1 TO LI_WORK:
      LC_Token = ENTRY(i, LC_Work, " ").
      IF LC_Token = "" OR LENGTH(LC_Token) < 3 THEN NEXT.
      IF LOOKUP(LC_Token, LC_BothNames, " ") > 0 THEN DO:
         LL_Work = yes.
         LEAVE.
      END.
   END.
   IF NOT LL_Work THEN DO:
      MESSAGE "I Could not Match your Entry with either the" SKIP 
              "Policy Holder or the Insured Names. Are you" SKIP
              "Sure you want to keep the entered Name?"
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Please Confirm..."
       UPDATE LL_Work.
      IF NOT LL_Work THEN RETURN NO-APPLY.
   END.
   ASSIGN POLCOM.PolicyName.
   IF POLCOM.PolicyName <> LC_OldPolName THEN DO:
      ASSIGN LC_Work = "P/Holder Name - Old: [" + 
                        LC_OldPolName + "] New: [" + POLCOM.PolicyName + "]".
      RUN LogPolicy("  - " + LC_Work).
   END.

   DISABLE POLCOM.PolicyName WITH FRAME MAIN-FRAME.
   ENABLE  Bn_PolicyName     WITH FRAME MAIN-FRAME.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Rec_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Rec_Type MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Rec_Type IN FRAME MAIN-FRAME /* Record Type */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME POLCOM.Src_of_Bus
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL POLCOM.Src_of_Bus MAIN-WIN
ON VALUE-CHANGED OF POLCOM.Src_of_Bus IN FRAME MAIN-FRAME /* Source */
DO:
   {incl\NoChgRB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN  FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.
ASSIGN THIS-PROCEDURE:CURRENT-WINDOW = MAIN-WIN.

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   RUN SetFrame.
   RUN lib\CanDoIt.p  ("PolCom", "Policy Holder",     OUTPUT LL_EditPHName).

FIND POLCOM WHERE POLCOM.POL_SERNO = P_PolSerno NO-ERROR.
FIND ADDRESS WHERE ADDRESS.PIN = PERSONS.PIN
               AND ADDRESS.Adr_Seq = PERSONS.Col_Adr NO-LOCK NO-ERROR.
RUN FillAddress.

ASSIGN 
       LI_OldAdrSeq   = POLCOM.Adr_Seq
       LC_OldColCode  = POLCOM.Col_Code
       LI_OldCCSeq    = POLCOM.CC_Seq
       LC_Product     = PRODUCT.Prod_Desc
       LC_OldPolName  = POLCOM.PolicyName
       LC_ColAdr      = LC_Address
       LI_PIN         = PERSONS.PIN
       LC_PINName     = {incl\FullName.i}.

FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN
               AND ADDRESS.Adr_Seq = POLCOM.Adr_Seq NO-LOCK NO-ERROR.
RUN FillAddress.

RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LC_CurCode = ENTRY(1,LC_Work)
       LC_CurShort = "in " + ENTRY(2,LC_Work).


ASSIGN LI_Work       = (POLCOM.Policy_Seq MODULO 100)
       LC_Work       = "Non Technical Amendment "
       LL_Motor      = no
       LL_OtherBr    = no AND (NOT PRODUCT.Ins_Person) AND (PRODUCT.Category = "N").


IF PRODUCT.Category = "M" AND 
   PRODUCT.Open_Cover THEN DO:
   ASSIGN POLCOM.Policy_Seq:TOOLTIP = "Certificate No".
   IF POLCOM.Policy_Seq = 0 THEN
      LC_Work = "Open Cover Policy" + (IF POLCOM.OldSystem THEN " (Old System)" ELSE "").
   ELSE
      LC_Work = "Open Cover Certificate# " + TRIM(STRING(POLCOM.Policy_Seq,">>>9")).
END.

   RUN enable_UI.
   WAIT-FOR CHOOSE OF B_Done.
END.

RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
  THEN DELETE WIDGET MAIN-WIN.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN _DEFAULT-ENABLE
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
  DISPLAY LC_Address LC_ColAdr LC_ColCode LI_PIN LC_PINName LC_Product 
          LC_CurCode 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.Rec_Type POLCOM.Src_of_Bus POLCOM.OldSystem POLCOM.PolicyName 
          POLCOM.Adr_Seq POLCOM.Col_Code POLCOM.Policy_No POLCOM.Policy_Seq 
          POLCOM.Product POLCOM.Proposal POLCOM.Endors_No 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE POLCOM.Rec_Type POLCOM.Src_of_Bus B_Done Bn_PolicyName POLCOM.Adr_Seq 
         LC_Address LC_ColAdr 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FillAddress MAIN-WIN 
PROCEDURE FillAddress :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
   DEF VAR CRLF AS CHAR NO-UNDO.
   CRLF = chr(13) + chr(10).
   IF AVAILABLE ADDRESS THEN
      Assign lc_Address = (IF ADDRESS.CoName <> "" 
                              THEN ADDRESS.CoName + CRLF ELSE "") +
                          ADDRESS.Adr_Line1 + CRLF + 
                          ADDRESS.Adr_Line2 + CRLF + 
                          ADDRESS.Adr_Line3 + CRLF + 
                          "Postal Code: " + ADDRESS.Adr_Key + CRLF + 
                          (IF ADDRESS.Adr_POBOX <> ""
                              THEN "POBox: " + ADDRESS.Adr_Pobox + CRLF 
                              ELSE "") + 
                          (IF ADDRESS.Adr_Telex <> ""
                              THEN "Telex: " + ADDRESS.Adr_Telex + CRLF 
                              ELSE "") + 
                          "Phones: " + ADDRESS.Adr_Phone[1] +
                                 " " + ADDRESS.Adr_Phone[2] +
                                 " " + ADDRESS.Adr_Phone[3] + CRLF + 
                          "Faxes: " + ADDRESS.Adr_Fax[1] +
                                " " + ADDRESS.Adr_Fax[2] + 
                                " " + ADDRESS.Adr_Fax[3].
   ELSE
      IF INTEGER(POLCOM.Adr_Seq) = 0
         THEN Assign lc_Address = CRLF + CRLF + " NOT RELATED TO AN ADDRESS! ".
         ELSE Assign lc_Address = CRLF + CRLF + " ERROR - ADDRESS NOT FOUND ON FILE! ".
  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LogPolicy MAIN-WIN 
PROCEDURE LogPolicy :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_Msg  AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo 
                  AND POLSPCL.RecType   = "7" /* Other Notes */
                  AND POLSPCL.RecNo     = 1
                  AND POLSPCL.UserDefined = yes
                EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLSPCL THEN DO:
      CREATE POLSPCL.
      ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
             POLSPCL.RecType     = "7"
             POLSPCL.RecNo       = 1
             POLSPCL.UserDefined = yes
             POLSPCL.Details     = "".
   END.
   ASSIGN POLSPCL.Details = "*** Date: " + STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME,"HH:MM:SS") + " User: " + GC_UserID + " ***" + chr(10) +
                            PC_Msg + chr(10) + chr(10) +
                            POLSPCL.Details.
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo 
                  AND POLSPCL.RecType   = "7" /* Other Notes */
                  AND POLSPCL.RecNo     = 1
                  AND POLSPCL.UserDefined = yes
                NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
     Purpose:     
  Parameters:  <none>
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF P_Action = "View" OR NOT {&DIRECT-BUSINESS} THEN DO:
      APPLY "ENTRY" TO B_Done.
      RETURN "".
   END.
   IF LL_EditPHName THEN ENABLE Bn_PolicyName   WITH FRAME MAIN-FRAME.
end.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


