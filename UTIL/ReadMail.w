&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CODES FOR ims.CODES.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: util\ReadMail.w
  Description: Read IMS.2 Mail

------------------------------------------------------------------------*/
{incl\sysvar.i}

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR LC_ReadMail         AS CHAR    NO-UNDO.
DEF VAR LC_MailBox          AS CHAR    NO-UNDO.
DEF VAR LL_CanSend          AS LOG     NO-UNDO.
DEF VAR LL_CanClean         AS LOG     NO-UNDO.
DEF VAR LC_MailID           AS CHAR    NO-UNDO.
DEF VAR LC_Action           AS CHAR    NO-UNDO.
DEF VAR LL_Unread           AS LOG     NO-UNDO.
DEF VAR MAIL-RECID          AS RECID   NO-UNDO.
DEF VAR LL_SuperUser        AS LOG     NO-UNDO.
DEF VAR LC_ReadBy           AS CHAR    NO-UNDO.
DEF VAR LC_Work             AS CHAR    NO-UNDO.
DEF VAR cAttachements       AS CHAR    NO-UNDO.

DEF STREAM R-STREAM.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME MAIL-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES CODES

/* Definitions for BROWSE MAIL-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIL-BRW CODES.Code CODES.Repl_With ~
CODES.Eng_Short CODES.Eng_Full 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIL-BRW 
&Scoped-define FIELD-PAIRS-IN-QUERY-MAIL-BRW
&Scoped-define OPEN-QUERY-MAIL-BRW OPEN QUERY MAIL-BRW FOR EACH CODES ~
      WHERE CODES.WordIndex CONTAINS LC_MailBox ~
 AND (LL_Unread = no OR LOOKUP(CODES.Code, LC_ReadMail) = 0)  NO-LOCK ~
    BY CODES.Repl_With DESCENDING.
&Scoped-define TABLES-IN-QUERY-MAIL-BRW CODES
&Scoped-define FIRST-TABLE-IN-QUERY-MAIL-BRW CODES


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-MAIL-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_New Btn_Help Btn_Close CB_Show MAIL-BRW ~
LC_Users LC_Units LC_Subject LC_Priority 
&Scoped-Define DISPLAYED-OBJECTS CB_Show LC_Users LC_Units LC_Subject ~
LC_Priority LC_Date 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LC_Date 
&Scoped-define List-2 LC_Users LC_Units LC_Subject LC_Priority Mail-Detail 
&Scoped-define List-5 B_Users B_Units B_Attach 
&Scoped-define List-6 Btn_Open Btn_New Btn_Edit Btn_Delete Btn_Print ~
Btn_Help MAIL-BRW 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Delete 
     IMAGE-UP FILE "icons\del_u":U
     IMAGE-DOWN FILE "icons\del_d":U
     IMAGE-INSENSITIVE FILE "icons\del_h":U
     LABEL "Delete" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "Edit Mail" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Help 
     IMAGE-UP FILE "icons\help_u":U
     IMAGE-DOWN FILE "icons\help_d":U
     IMAGE-INSENSITIVE FILE "icons\help_h":U
     LABEL "&Help" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_New 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Send Mail" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Open 
     IMAGE-UP FILE "icons\view_u":U
     IMAGE-DOWN FILE "icons\view_d":U
     IMAGE-INSENSITIVE FILE "icons\view_h":U
     LABEL "Read" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE BUTTON B_Attach 
     IMAGE-UP FILE "icons\posts":U
     LABEL "Attachements" 
     SIZE 5 BY 1.05 TOOLTIP "Attachements".

DEFINE BUTTON B_Cancel 
     IMAGE-UP FILE "icons\cross":U
     LABEL "Cancel" 
     SIZE 6.2 BY 1.38.

DEFINE BUTTON B_Save 
     IMAGE-UP FILE "icons\check":U
     LABEL "Save" 
     SIZE 6.2 BY 1.38.

DEFINE BUTTON B_Units 
     IMAGE-UP FILE "icons\units":U
     LABEL "Users" 
     SIZE 6 BY 1.38.

DEFINE BUTTON B_Users 
     IMAGE-UP FILE "icons\users":U
     LABEL "Users" 
     SIZE 5 BY 1.05.

DEFINE VARIABLE CB_Show AS CHARACTER FORMAT "X(256)":U INITIAL "All my Mail" 
     LABEL "Show me" 
     VIEW-AS COMBO-BOX INNER-LINES 2
     LIST-ITEMS "All my Mail","Unread Mail Only" 
     SIZE 27.4 BY 1
     FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE Mail-Detail AS CHARACTER 
     VIEW-AS EDITOR MAX-CHARS 4000 SCROLLBAR-VERTICAL
     SIZE 123 BY 7.05
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Date AS CHARACTER FORMAT "X(256)":U 
     LABEL "Date/Time" 
     VIEW-AS FILL-IN 
     SIZE 35.6 BY 1
     BGCOLOR 12 FGCOLOR 15  NO-UNDO.

DEFINE VARIABLE LC_Subject AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 119.6 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Units AS CHARACTER FORMAT "X(256)":U 
     LABEL "Units" 
     VIEW-AS FILL-IN 
     SIZE 122 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Users AS CHARACTER FORMAT "X(1000)":U 
     LABEL "Users" 
     VIEW-AS FILL-IN 
     SIZE 122 BY 1
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE IMAGE IMG-High
     FILENAME "gui\misc01":U
     SIZE 7.2 BY 1.62 TOOLTIP "High Priority".

DEFINE IMAGE IMG-Low
     FILENAME "gui\misc02":U
     SIZE 7.2 BY 1.62 TOOLTIP "Low Priority".

DEFINE IMAGE IMG-Medium
     FILENAME "gui\misc05":U
     SIZE 7.2 BY 1.62 TOOLTIP "Medium Priority".

DEFINE VARIABLE LC_Priority AS CHARACTER INITIAL "1" 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "Low", "1",
"Medium", "2",
"High", "3"
     SIZE 11 BY 2.1 TOOLTIP "Priority"
     FGCOLOR 4  NO-UNDO.

DEFINE RECTANGLE RECT-22
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 137.4 BY 1.62.

DEFINE RECTANGLE RECT-23
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 136 BY 3.57.

DEFINE RECTANGLE RECT-24
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 122.8 BY 1.52.

DEFINE RECTANGLE RECT-25
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 13.6 BY 2.62.

DEFINE VARIABLE LL_Read AS LOGICAL INITIAL no 
     LABEL "Read" 
     VIEW-AS TOGGLE-BOX
     SIZE 10.6 BY .81
     FGCOLOR 4 FONT 4 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIL-BRW FOR 
      CODES SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIL-BRW Dialog-Frame _STRUCTURED
  QUERY MAIL-BRW DISPLAY
      CODES.Code COLUMN-LABEL "Mail ID" FORMAT "X(17)" COLUMN-FGCOLOR 4
      CODES.Repl_With COLUMN-LABEL "Date / Time" FORMAT "X(23)"
            COLUMN-FGCOLOR 4
      CODES.Eng_Short COLUMN-LABEL "From" COLUMN-FGCOLOR 4
      CODES.Eng_Full COLUMN-LABEL "Subject" FORMAT "X(70)"
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 137.4 BY 5.86
         BGCOLOR 15 FGCOLOR 1 FONT 4.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     Btn_Open AT ROW 1.33 COL 1.6
     Btn_New AT ROW 1.33 COL 7.4
     Btn_Edit AT ROW 1.33 COL 13
     Btn_Delete AT ROW 1.33 COL 18.4
     Btn_Print AT ROW 1.33 COL 120.2
     Btn_Help AT ROW 1.33 COL 126.2
     Btn_Close AT ROW 1.33 COL 132.2
     CB_Show AT ROW 1.48 COL 41.4 COLON-ALIGNED
     MAIL-BRW AT ROW 2.91 COL 1
     B_Users AT ROW 9.62 COL 3.2
     LC_Users AT ROW 9.62 COL 13.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     B_Units AT ROW 10.86 COL 3.2
     LC_Units AT ROW 11.24 COL 13.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     LC_Subject AT ROW 13 COL 2.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
     LC_Priority AT ROW 13 COL 126 NO-LABEL
     B_Attach AT ROW 14.24 COL 119
     LC_Date AT ROW 14.29 COL 11.8 COLON-ALIGNED
     Mail-Detail AT ROW 15.33 COL 2.4 NO-LABEL
     LL_Read AT ROW 18.24 COL 126.2
     B_Save AT ROW 21 COL 126
     B_Cancel AT ROW 21 COL 132.8
     RECT-22 AT ROW 1.14 COL 1
     " To:" VIEW-AS TEXT
          SIZE 4.4 BY .62 AT ROW 8.91 COL 3.6
     RECT-23 AT ROW 9.19 COL 2.4
     " Subject" VIEW-AS TEXT
          SIZE 8.4 BY .62 AT ROW 12.33 COL 3.8
     " Priority" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 12.33 COL 126
     RECT-24 AT ROW 12.67 COL 2.4
     RECT-25 AT ROW 12.67 COL 124.8
     IMG-High AT ROW 15.52 COL 125.8
     IMG-Medium AT ROW 15.52 COL 125.8
     IMG-Low AT ROW 15.52 COL 125.8
     SPACE(6.19) SKIP(5.52)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "IMS.2 Mail Manager".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-CODES B "?" ? ims CODES
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB MAIL-BRW CB_Show Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Delete IN FRAME Dialog-Frame
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Btn_Edit IN FRAME Dialog-Frame
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Btn_Help IN FRAME Dialog-Frame
   6                                                                    */
ASSIGN 
       Btn_Help:PRIVATE-DATA IN FRAME Dialog-Frame     = 
                "READ-MAIL".

/* SETTINGS FOR BUTTON Btn_New IN FRAME Dialog-Frame
   6                                                                    */
/* SETTINGS FOR BUTTON Btn_Open IN FRAME Dialog-Frame
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON Btn_Print IN FRAME Dialog-Frame
   NO-ENABLE 6                                                          */
/* SETTINGS FOR BUTTON B_Attach IN FRAME Dialog-Frame
   NO-ENABLE 5                                                          */
ASSIGN 
       B_Attach:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON B_Cancel IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       B_Cancel:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON B_Save IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       B_Save:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON B_Units IN FRAME Dialog-Frame
   NO-ENABLE 5                                                          */
ASSIGN 
       B_Units:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON B_Users IN FRAME Dialog-Frame
   NO-ENABLE 5                                                          */
ASSIGN 
       B_Users:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR IMAGE IMG-High IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       IMG-High:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR IMAGE IMG-Low IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       IMG-Low:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR IMAGE IMG-Medium IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       IMG-Medium:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR FILL-IN LC_Date IN FRAME Dialog-Frame
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RADIO-SET LC_Priority IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Subject IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Units IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Users IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX LL_Read IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LL_Read:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BROWSE MAIL-BRW IN FRAME Dialog-Frame
   6                                                                    */
/* SETTINGS FOR EDITOR Mail-Detail IN FRAME Dialog-Frame
   NO-DISPLAY NO-ENABLE 2                                               */
ASSIGN 
       Mail-Detail:HIDDEN IN FRAME Dialog-Frame           = TRUE
       Mail-Detail:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

/* SETTINGS FOR RECTANGLE RECT-22 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-23 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-24 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-25 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIL-BRW
/* Query rebuild information for BROWSE MAIL-BRW
     _TblList          = "ims.CODES"
     _OrdList          = "ims.CODES.Repl_With|no"
     _Where[1]         = "CODES.WordIndex CONTAINS LC_MailBox
 AND (LL_Unread = no OR LOOKUP(CODES.Code, LC_ReadMail) = 0) "
     _FldNameList[1]   > ims.CODES.Code
"CODES.Code" "Mail ID" "X(17)" "character" ? 4 ? ? ? ? no ?
     _FldNameList[2]   > ims.CODES.Repl_With
"CODES.Repl_With" "Date / Time" "X(23)" "character" ? 4 ? ? ? ? no ?
     _FldNameList[3]   > ims.CODES.Eng_Short
"CODES.Eng_Short" "From" ? "character" ? 4 ? ? ? ? no ?
     _FldNameList[4]   > ims.CODES.Eng_Full
"CODES.Eng_Full" "Subject" "X(70)" "character" ? ? ? ? ? ? no ""
     _Query            is OPENED
*/  /* BROWSE MAIL-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON END-ERROR OF FRAME Dialog-Frame /* IMS.2 Mail Manager */
DO:
  IF B_Save:VISIBLE THEN DO:
     APPLY "CHOOSE" TO B_Cancel.
     RETURN NO-APPLY.
  END.
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* IMS.2 Mail Manager */
DO:
  IF B_Save:VISIBLE THEN DO:
     APPLY "CHOOSE" TO B_Cancel.
     RETURN NO-APPLY.
  END.
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Close
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Close Dialog-Frame
ON CHOOSE OF Btn_Close IN FRAME Dialog-Frame /* Close */
DO:
   IF LC_ReadMail <> "" AND
      LC_ReadMail <> "," THEN DO:
      FIND CODES WHERE CODES.Tbl_Name = "_MAIL-BOX"
                   AND CODES.Code = GC_UserID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE CODES THEN DO:
         ASSIGN CODES.Repl_With = STRING(TODAY,"99/99/9999")
                CODES.Eng_Full  = LC_ReadMail.
      END.
      ELSE DO:
         CREATE CODES.
         ASSIGN CODES.Tbl_Name = "_MAIL-BOX"
                CODES.Code = GC_UserID
                CODES.Repl_With = STRING(TODAY,"99/99/9999")
                CODES.Eng_Full  = LC_ReadMail.
      END.
   END.
   ELSE DO:
      FIND CODES WHERE CODES.Tbl_Name = "_MAIL-BOX"
                   AND CODES.Code = GC_UserID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE CODES THEN 
         DELETE CODES.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Delete
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Delete Dialog-Frame
ON CHOOSE OF Btn_Delete IN FRAME Dialog-Frame /* Delete */
DO:
   IF MAIL-RECID <> ? THEN DO:
      FIND CODES WHERE RECID(CODES) = MAIL-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE CODES THEN DO:
         DELETE CODES.
      END.
      RUN OpenQuery.
      APPLY "VALUE-CHANGED" TO MAIL-BRW.
      APPLY "ENTRY" TO MAIL-BRW.      
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Edit Dialog-Frame
ON CHOOSE OF Btn_Edit IN FRAME Dialog-Frame /* Edit Mail */
DO:
   ASSIGN LC_Action = "Edit".
   RUN ComposeMail.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_New
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_New Dialog-Frame
ON CHOOSE OF Btn_New IN FRAME Dialog-Frame /* Send Mail */
DO:
   RUN CheckUser.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   ASSIGN LC_Users = "*"
          LC_Units = "*"
          LC_Subject = ""
          Mail-Detail = ""
          LC_Action = "Add"
          LC_Date = STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME, "HH:MM:SS").
   RUN ComposeMail.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Dialog-Frame
ON CHOOSE OF Btn_Print IN FRAME Dialog-Frame /* Print */
DO:
   RUN PrintMail.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Attach
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Attach Dialog-Frame
ON CHOOSE OF B_Attach IN FRAME Dialog-Frame /* Attachements */
DO:
   IF LC_Action = "Add" THEN DO:
      RUN AttachDocuments.
   END.
   ELSE DO:
      RUN ViewAttachments.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel Dialog-Frame
ON CHOOSE OF B_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   DISABLE {&LIST-2} {&LIST-5} WITH FRAME Dialog-Frame.
   HIDE {&LIST-5} B_Save B_Cancel IN FRAME Dialog-Frame.
   ENABLE {&LIST-6} WITH FRAME Dialog-Frame.
   APPLY "VALUE-CHANGED" TO MAIL-BRW.
   APPLY "ENTRY" TO MAIL-BRW.     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Save Dialog-Frame
ON CHOOSE OF B_Save IN FRAME Dialog-Frame /* Save */
DO:
   ASSIGN {&LIST-2}.
   DISABLE {&LIST-2} {&LIST-5} WITH FRAME Dialog-Frame.
   HIDE {&LIST-5} B_Save B_Cancel IN FRAME Dialog-Frame.
   RUN Validate.
   IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
   RUN SendMail.
   RUN OpenQuery.
   FIND CODES WHERE CODES.Tbl_Name = "_IN-MAIL"
                AND CODES.Code = LC_MailID NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      REPOSITION MAIL-BRW TO RECID RECID(CODES) NO-ERROR.
   END.
   ENABLE {&LIST-6} WITH FRAME Dialog-Frame.
   APPLY "VALUE-CHANGED" TO MAIL-BRW.
   APPLY "ENTRY" TO MAIL-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Units
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Units Dialog-Frame
ON CHOOSE OF B_Units IN FRAME Dialog-Frame /* Users */
DO:
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   ASSIGN LC_Return = LC_Units.
   RUN help\Unit-Sel.w(False, INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? THEN DO:
      IF INDEX(LC_Return,"!") > 0 THEN DO:
         MESSAGE "Exclusions are Not Allowed here!" SKIP(1)
                 "Please Specifiy Explicit Units Only." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_Units = LC_Return.
      IF LC_Return <> "*" THEN DO:
         ASSIGN LC_WORK  = REPLACE(LC_Units, "*", "")
                LC_Units = LC_Work.
      END.
   END.
   DISPLAY LC_Units WITH FRAME Dialog-Frame.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Users
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Users Dialog-Frame
ON CHOOSE OF B_Users IN FRAME Dialog-Frame /* Users */
DO:
   DEF VAR LC_RETURN AS CHAR          NO-UNDO.
   ASSIGN LC_Return = LC_Users.
   RUN help\User-Sel.w(False, INPUT-OUTPUT LC_RETURN).
   IF LC_RETURN <> ? THEN DO:
      IF INDEX(LC_Return,"!") > 0 THEN DO:
         MESSAGE "Exclusions are Not Allowed here!" SKIP(1)
                 "Please Specifiy Explicit Users Only." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN LC_Users = LC_Return.
      IF LC_Return <> "*" THEN DO:
         ASSIGN LC_WORK  = REPLACE(LC_Users, "*", "")
                LC_WORK  = REPLACE(LC_Work, "!", "")
                LC_Users = LC_Work.
      END.
   END.
   DISPLAY LC_Users WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Show
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Show Dialog-Frame
ON VALUE-CHANGED OF CB_Show IN FRAME Dialog-Frame /* Show me */
DO:
   ASSIGN CB_Show.
          LL_Unread = (CB_Show <> "All my Mail").
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME IMG-High
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMG-High Dialog-Frame
ON LEFT-MOUSE-DOWN OF IMG-High IN FRAME Dialog-Frame
DO:
   IF LL_SuperUser OR
      CODES.Eng_Short = GC_UserID THEN DO:
      ASSIGN LC_Work = REPLACE(LC_ReadBy,",", chr(10))
             Mail-Detail:SCREEN-VALUE = "Date Read  Time    Read by" + chr(10) +
                                        LC_Work.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMG-High Dialog-Frame
ON LEFT-MOUSE-UP OF IMG-High IN FRAME Dialog-Frame
DO:
   DISPLAY Mail-Detail WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL IMG-High Dialog-Frame
ON RIGHT-MOUSE-CLICK OF IMG-High IN FRAME Dialog-Frame
DO:
   IF LL_SuperUser THEN DO:
      ASSIGN Mail-Detail:SCREEN-VALUE = CODES.WordIndex.
   END.  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Priority
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Priority Dialog-Frame
ON VALUE-CHANGED OF LC_Priority IN FRAME Dialog-Frame
DO:
   IF LC_Action = "View" THEN DO:
      DISPLAY LC_Priority WITH FRAME Dialog-Frame.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      ASSIGN LC_Priority.
      RUN SetPriority.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Subject
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Subject Dialog-Frame
ON LEAVE OF LC_Subject IN FRAME Dialog-Frame
DO:
   ASSIGN LC_Subject.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Units
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Units Dialog-Frame
ON HELP OF LC_Units IN FRAME Dialog-Frame /* Units */
DO:
   APPLY "CHOOSE" TO B_Units.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Units Dialog-Frame
ON LEAVE OF LC_Units IN FRAME Dialog-Frame /* Units */
DO:
   ASSIGN LC_Units.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Users
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Users Dialog-Frame
ON HELP OF LC_Users IN FRAME Dialog-Frame /* Users */
DO:
  APPLY "CHOOSE" TO B_Users.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Users Dialog-Frame
ON LEAVE OF LC_Users IN FRAME Dialog-Frame /* Users */
DO:
   ASSIGN LC_Users. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_Read
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_Read Dialog-Frame
ON VALUE-CHANGED OF LL_Read IN FRAME Dialog-Frame /* Read */
DO:
   ASSIGN LL_Read.
   RUN UpdateMailBox.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIL-BRW
&Scoped-define SELF-NAME MAIL-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIL-BRW Dialog-Frame
ON DELETE-CHARACTER OF MAIL-BRW IN FRAME Dialog-Frame
DO:
   IF Btn_Delete:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Delete.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIL-BRW Dialog-Frame
ON INSERT-MODE OF MAIL-BRW IN FRAME Dialog-Frame
DO:
   IF Btn_New:SENSITIVE THEN APPLY "CHOOSE" TO Btn_New.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIL-BRW Dialog-Frame
ON LEFT-MOUSE-DBLCLICK OF MAIL-BRW IN FRAME Dialog-Frame
DO:
   IF Btn_Edit:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIL-BRW Dialog-Frame
ON RETURN OF MAIL-BRW IN FRAME Dialog-Frame
DO:
  IF Btn_Edit:SENSITIVE THEN APPLY "CHOOSE" TO Btn_Edit.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIL-BRW Dialog-Frame
ON VALUE-CHANGED OF MAIL-BRW IN FRAME Dialog-Frame
DO:
   IF AVAILABLE CODES THEN DO:
      ASSIGN MAIL-RECID = RECID(CODES)
             LC_Action = "View"
             Mail-Detail = CODES.Frn_Full
             Mail-Detail:READ-ONLY = yes
             LC_Users = CODES.Arb_Full
             LC_Units = CODES.Arb_Short
             LC_MailID = CODES.Code
             LC_Priority = ENTRY(1,CODES.Frn_Short,"|")
             LC_ReadBy   = ENTRY(2,CODES.Frn_Short,"|")
             cAttachements = ENTRY(3,CODES.Frn_Short,"|")
             LC_Date  = SUBSTR(CODES.Repl_With, 6,3) + 
                        SUBSTR(CODES.Repl_With, 9,2) + "/" +
                        SUBSTR(CODES.Repl_With, 1,4) + " " +
                        SUBSTR(CODES.Repl_With, 12)
             LC_Subject = CODES.Eng_Full
             LL_Read = (LOOKUP(LC_MailID, LC_ReadMail) > 0).
      DISPLAY {&LIST-1} {&LIST-2} LL_Read WITH FRAME Dialog-Frame.
      DISABLE {&LIST-2} WITH FRAME Dialog-Frame.
      ASSIGN Btn_New:SENSITIVE = LL_CanSend
             Btn_Delete:SENSITIVE = (CODES.Eng_Short = GC_UserID) OR LL_SuperUser
             Btn_Edit:SENSITIVE = Btn_Delete:SENSITIVE.
      IF cAttachements <> "" THEN DO:
         DISPLAY B_Attach WITH FRAME Dialog-Frame.
         ENABLE  B_Attach WITH FRAME Dialog-Frame.
      END.
      ELSE DO:
         HIDE B_Attach IN FRAME Dialog-Frame.
      END.
      RUN SetPriority.
      ENABLE Btn_Open 
             Btn_Print 
             MAIL-Detail 
             LL_Read LC_Priority
         WITH FRAME Dialog-Frame.
   END.
   ELSE DO:
      MAIL-RECID = ?.
      HIDE IMG-Low IMG-Medium IMG-High {&LIST-1} {&LIST-2} LL_Read IN FRAME Dialog-Frame.
      DISABLE Btn_Delete Btn_Edit Btn_Open Btn_Print 
         WITH FRAME Dialog-Frame.
   END.
   ASSIGN Btn_New:SENSITIVE = LL_CanSend.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Mail-Detail
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Mail-Detail Dialog-Frame
ON LEAVE OF Mail-Detail IN FRAME Dialog-Frame
DO:
   ASSIGN Mail-Detail.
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
   FIND CODES WHERE CODES.Tbl_Name = "_MAIL-BOX"
                AND CODES.Code = GC_UserID NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      LC_ReadMail = (IF DATE(CODES.Repl_With) < TODAY THEN "" ELSE  CODES.Eng_Full).
   END.
   ELSE DO:
      LC_ReadMail = "".
   END.
   IF GL_Develop AND
      LOOKUP(GC_UserID, "Nabil,Michel") > 0 THEN
      ASSIGN LC_MailBox = "_IN-MAIL"
             LL_SuperUser = yes.
   ELSE
      ASSIGN LC_MailBox  = "_IN-MAIL (" + GC_UserID + " ^ U" + GC_UserDept + " ^ ALL-USERS ^ ALL-UNITS)"
             LL_SuperUser = no.
   RUN lib\CanDoIt.p  ("ReadMail", "Send",  OUTPUT LL_CanSend).
   RUN lib\CanDoIt.p  ("ReadMail", "Clean", OUTPUT LL_CanClean).
   LL_Unread = no.
   RUN enable_UI.
   RUN RegisterMail.
   APPLY "VALUE-CHANGED" TO MAIL-BRW.
   APPLY "ENTRY" TO MAIL-BRW.
   WAIT-FOR CHOOSE OF Btn_Close.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AttachDocuments Dialog-Frame 
PROCEDURE AttachDocuments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckUser Dialog-Frame 
PROCEDURE CheckUser :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   IF LL_SuperUser OR
      (GL_Admin AND NOT GL_Develop) THEN RETURN "".
   MESSAGE "Hey! Don't Start Playing around with this." SKIP(1)
           "This is to be used for Serious Business!" SKIP(1)
      VIEW-AS ALERT-BOX WARNING.
   RETURN "ERROR".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ComposeMail Dialog-Frame 
PROCEDURE ComposeMail :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   DISPLAY {&LIST-1} {&LIST-2} {&LIST-5} B_Save B_Cancel.
   ENABLE  {&LIST-2} {&LIST-5} B_Save B_Cancel.
   ASSIGN Mail-Detail:READ-ONLY = no.
   DISABLE {&LIST-6} LL_Read.
   APPLY "ENTRY" TO LC_Users.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame _DEFAULT-ENABLE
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
  DISPLAY CB_Show LC_Users LC_Units LC_Subject LC_Priority LC_Date 
      WITH FRAME Dialog-Frame.
  ENABLE Btn_New Btn_Help Btn_Close CB_Show MAIL-BRW LC_Users LC_Units 
         LC_Subject LC_Priority 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Ideas Dialog-Frame 
PROCEDURE Ideas :
/*------------------------------------------------------------------------------
  Ideas to Add:
  1) Write a Procedure that will Send System Mail to Specific Users/Units
  2) Save Mail and Send it Later (Work offline)
  3) Clean System Generated Mail
  4) Clean Mail Archive
  5) User MailBox Access to other Users
  6) Link a Mail to a Record in SBSysLog
  7) Attachments
------------------------------------------------------------------------------*/

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Dialog-Frame 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   OPEN QUERY MAIL-BRW
          FOR EACH CODES WHERE CODES.WordIndex CONTAINS LC_MailBox 
                           AND (LL_Unread = no OR LOOKUP(CODES.Code, LC_ReadMail) = 0) NO-LOCK
                BY CODES.Repl_With DESCENDING.
   APPLY "VALUE-CHANGED" TO MAIL-BRW.
   APPLY "ENTRY" TO MAIL-BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintMail Dialog-Frame 
PROCEDURE PrintMail :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_String   AS CHAR NO-UNDO.
DEF VAR cLine       AS CHAR NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   LC_String = Mail-Detail.
   OUTPUT STREAM R-STREAM TO VALUE(GC_Dir + "MyMail.prn") PAGED PAGE-SIZE 80.
   DISPLAY STREAM R-STREAM
           "IMS.2 Mail Message" AT 5 SKIP(1)
           "Date:"   TO 10
             LC_Date FORMAT "X(20)"
           "From:"   TO 10
             CODES.Eng_Short FORMAT "X(20)"
           "To:" TO 10               WHEN LC_Users <> ""
             LC_Users FORMAT "X(70)" WHEN LC_Users <> ""
           "Units:" TO 10               WHEN LC_Units <> ""
             LC_Units FORMAT "X(70)" WHEN LC_Units <> ""
           "Subject:" TO 10
             LC_Subject FORMAT "X(70)"
      WITH FRAME MAIL-HDR NO-LABELS STREAM-IO USE-TEXT WIDTH 240.
   RUN lib\WrapStr.p (70, 9, INPUT-OUTPUT LC_String).
   ASSIGN LC_String = "Message: " + REPLACE(LC_String, chr(13) + chr(10), chr(10)).
   DO i = 1 TO NUM-ENTRIES(LC_String, chr(10)).
      cLine = ENTRY(i, LC_String, chr(10)).
      DISPLAY STREAM R-STREAM
              cLine AT 3 FORMAT "X(80)"
         WITH FRAME MAIL-MSG DOWN NO-LABELS STREAM-IO USE-TEXT WIDTH 240.
      DOWN 1 WITH FRAME MAIL-MSG DOWN NO-LABELS STREAM-IO USE-TEXT WIDTH 240.
   END.
   OUTPUT STREAM R-STREAM CLOSE.
   RUN util\ViewFilD.w (GC_Dir + "MyMail.prn").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE PrintMailList Dialog-Frame 
PROCEDURE PrintMailList :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE RegisterMail Dialog-Frame 
PROCEDURE RegisterMail :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   GET FIRST MAIL-BRW.
   DO WHILE AVAILABLE CODES:
      IF ENTRY(1,CODES.Frn_Short,"|") = "3" THEN DO:
         LC_Work = ENTRY(2, CODES.Frn_Short,"|").
         IF CODES.Eng_Short <> GC_UserID AND
            INDEX(LC_Work, GC_UserID) = 0 THEN DO:
            REPEAT:
               FIND B-CODES WHERE RECID(B-CODES) = RECID(CODES) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
               IF LOCKED B-CODES THEN DO:
                  GET NEXT MAIL-BRW.
                  NEXT.
               END.
               ASSIGN LC_Work = ENTRY(2, B-CODES.Frn_Short,"|")
                      B-CODES.Frn_Short = "3|" + LC_Work + "," +
                                          STRING(TODAY,"99/99/9999") + " " +
                                          STRING(TIME, "HH:MM:SS")   + " " +
                                          GC_UserID + 
                                          "||||".
               FIND B-CODES WHERE RECID(B-CODES) = RECID(CODES) NO-LOCK NO-ERROR.
               LEAVE.
            END.
         END.
      END.
      GET NEXT MAIL-BRW.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SendMail Dialog-Frame 
PROCEDURE SendMail :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LC_UserNo       AS CHAR  NO-UNDO.
DEF VAR LI_MailNo       AS INT   NO-UNDO.
DO WITH FRAME Dialog-Frame:
   IF LC_Action = "Add" THEN DO:
      ASSIGN LC_UserNo = STRING(GI_UserNo,"999999") + "-"
             LI_MailNo = 1.
      FIND LAST B-CODES WHERE B-CODES.Tbl_Name = "_IN-MAIL"
                          AND B-CODES.Code BEGINS LC_UserNo NO-LOCK NO-ERROR.
      IF AVAILABLE B-CODES THEN
         LI_MailNo = INTEGER(ENTRY(2,B-CODES.Code,"-")) + 1.
      CREATE B-CODES.
      ASSIGN B-CODES.Tbl_Name  = "_IN-MAIL"
             LC_MailID       = LC_UserNo + STRING(LI_MailNo,"999999")
             B-CODES.Code      = LC_MailID.
   END.
   ELSE DO:
      FIND B-CODES WHERE B-CODES.Tbl_Name = "_IN-MAIL"
                     AND B-CODES.Code = LC_MailID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE B-CODES THEN DO:
         MESSAGE "Mail is being Locked by another user" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN "ERROR".
      END.
   END.
   ASSIGN B-CODES.Eng_Full  = LC_Subject
          B-CODES.Eng_Short = GC_UserID
          B-CODES.Frn_Full  = Mail-Detail
          B-CODES.Frn_Short = LC_Priority + "|" + 
                              (IF LC_Action = "Add" 
                                  THEN "" 
                                  ELSE LC_ReadBy) + "||||"
          B-CODES.Arb_Full  = LC_Users
          B-CODES.Arb_Short = LC_Units
          B-CODES.Repl_With = STRING(YEAR(TODAY),"9999") + "/" +
                              STRING(MONTH(TODAY),"99")  + "/" +
                              STRING(Day(TODAY),  "99")  + " " +
                              STRING(TIME,"HH:MM:SS")
          LC_Users = (IF LC_Users = "*" 
                         THEN "ALL-USERS"
                         ELSE REPLACE(LC_Users, "," , " "))
          LC_Units = (IF LC_Units = "*" 
                         THEN "ALL-UNITS"
                         ELSE "U" + REPLACE(LC_Units, "," , " U"))
          B-CODES.WordIndex = "_IN-MAIL " + LC_Users + " " + LC_Units.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetPriority Dialog-Frame 
PROCEDURE SetPriority :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
      CASE LC_Priority:
           WHEN "1" THEN DO:
                VIEW   IMG-Low IN FRAME Dialog-Frame.
                ENABLE IMG-Low WITH FRAME Dialog-Frame.
                HIDE IMG-Medium IMG-HIGH IN FRAME Dialog-Frame.
            END.
           WHEN "2" THEN DO:
                VIEW IMG-Medium IN FRAME Dialog-Frame.
                ENABLE IMG-Medium WITH FRAME Dialog-Frame.
                HIDE IMG-Low IMG-HIGH IN FRAME Dialog-Frame.
            END.
           WHEN "3" THEN DO:
                VIEW IMG-High IN FRAME Dialog-Frame.
                ENABLE IMG-High WITH FRAME Dialog-Frame.
                HIDE IMG-Medium IMG-Low IN FRAME Dialog-Frame.
            END.
      END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE UpdateMailBox Dialog-Frame 
PROCEDURE UpdateMailBox :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   IF LL_Read THEN DO:
      IF LOOKUP(LC_MailID, LC_ReadMail) = 0 THEN
         LC_ReadMail = LC_ReadMail + "," + LC_MailID.
   END.
   ELSE DO:
      IF LOOKUP(LC_MailID, LC_ReadMail) > 0 THEN
         ASSIGN LC_ReadMail = REPLACE(LC_ReadMail , LC_MailID, "")
                LC_ReadMail = REPLACE(LC_ReadMail , ",," , ",").
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Validate Dialog-Frame 
PROCEDURE Validate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   IF LC_Users = "" AND
      LC_Units = "" THEN DO:
      MESSAGE "No Destination was found!" SKIP(1)
              "Please Select User(s) / Units." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF TRIM(Mail-Detail) = "" /* AND
      TRIM(cAttached) = "" */ THEN DO:
      MESSAGE "Message Body is Empty!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF LC_Subject = "" THEN DO:
      MESSAGE "Subject is Empty!" SKIP(1)
              "This is just a Warning." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ViewAttachments Dialog-Frame 
PROCEDURE ViewAttachments :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


