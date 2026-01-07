&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-GRPMBR FOR ims.GRPMBR.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
         File: insur\Group\ChgSubGroup.w
  Description: Change Sub-Group 
------------------------------------------------------------------------*/
{incl\sysvar.i}

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

DEF INPUT PARAMETER pGroupDesc AS CHAR NO-UNDO.
DEF INPUT PARAMETER iGrp_SerNo AS INT  NO-UNDO.
/*
DEF VAR pGroupDesc AS CHAR NO-UNDO.
DEF VAR iGrp_SerNo AS INT  INIT 18 NO-UNDO.
*/

/* Local Variable Definitions ---                                       */

DEF VAR cSGCodes AS CHAR NO-UNDO.
DEF VAR cSGNames AS CHAR NO-UNDO.
DEF VAR cFromCode AS CHAR NO-UNDO.
DEF VAR cToCode AS CHAR NO-UNDO.
DEF VAR cClassCode AS CHAR NO-UNDO.
DEF VAR cClassList AS CHAR NO-UNDO.
DEF VAR cEmployeeCode AS CHAR NO-UNDO.
DEF VAR iNbrChanged AS INT NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ims.GRPMBR

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW ims.GRPMBR.Grp_CertNo ~
ims.GRPMBR.Gender ims.GRPMBR.Grp_Ktg ims.GRPMBR.Sub_Group ~
ims.GRPMBR.IP_Class ims.GRPMBR.Grp_EmpID 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH ims.GRPMBR ~
      WHERE GRPMBR.Grp_SerNo = iGrp_SerNo NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH ims.GRPMBR ~
      WHERE GRPMBR.Grp_SerNo = iGrp_SerNo NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW ims.GRPMBR
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW ims.GRPMBR


/* Definitions for DIALOG-BOX MAIN-FRAME                                */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS cGroupDesc Btn_Close Bn_Extract CB_SubGroup ~
CB_Class cEmployeeID CB_Change MAIN-BRW RECT-144 
&Scoped-Define DISPLAYED-OBJECTS cGroupDesc CB_SubGroup cFromSubGroup ~
CB_Class cEmployeeID CB_Change cToSubGroup iNbr 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-3 Btn_OK Btn_Close 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Extract 
     LABEL "Run..." 
     SIZE 15 BY 1.

DEFINE BUTTON Btn_Close 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save & Exit"
     BGCOLOR 8 .

DEFINE VARIABLE CB_Change AS CHARACTER FORMAT "X(256)":U 
     LABEL "Change to" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 15.4 BY 1 NO-UNDO.

DEFINE VARIABLE CB_Class AS CHARACTER FORMAT "X(256)":U INITIAL "ALL" 
     LABEL "Class" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "ALL","0 - Luxe","1 - First","2 - Second","3 - Third","4 - SS" 
     DROP-DOWN-LIST
     SIZE 15.4 BY 1 TOOLTIP "Members with I/P Class" NO-UNDO.

DEFINE VARIABLE CB_SubGroup AS CHARACTER FORMAT "X(256)":U INITIAL "Any" 
     LABEL "Sub-Group" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Any" 
     DROP-DOWN-LIST
     SIZE 15.4 BY 1 TOOLTIP "Member that are Currently in" NO-UNDO.

DEFINE VARIABLE cGroupDesc AS CHARACTER 
     VIEW-AS EDITOR NO-BOX
     SIZE 73.4 BY 2.67
     BGCOLOR 15 FGCOLOR 1 FONT 23 NO-UNDO.

DEFINE VARIABLE cEmployeeID AS CHARACTER FORMAT "X(30)":U 
     LABEL "Employee ID Starting with" 
     VIEW-AS FILL-IN 
     SIZE 25 BY 1 NO-UNDO.

DEFINE VARIABLE cFromSubGroup AS CHARACTER FORMAT " X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 61.2 BY 1
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE cToSubGroup AS CHARACTER FORMAT " X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 61.2 BY 1
     BGCOLOR 15 FGCOLOR 9  NO-UNDO.

DEFINE VARIABLE iNbr AS INTEGER FORMAT " >>>,>>9":U INITIAL 0 
     LABEL "#Members" 
      VIEW-AS TEXT 
     SIZE 14 BY .76
     BGCOLOR 14 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-144
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.4 BY 1.57.

DEFINE RECTANGLE RECT-145
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 90.6 BY 4.71.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      ims.GRPMBR SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      ims.GRPMBR.Grp_CertNo FORMAT ">>>>>9":U WIDTH 10.8
      ims.GRPMBR.Gender COLUMN-LABEL "Gndr" FORMAT "X(1)":U WIDTH 6
      ims.GRPMBR.Grp_Ktg COLUMN-LABEL "Ktgory" FORMAT "X(3)":U
      ims.GRPMBR.Sub_Group COLUMN-LABEL "Old!Sub-Group" FORMAT "X(6)":U
            WIDTH 11.2
      ims.GRPMBR.IP_Class FORMAT "X(3)":U WIDTH 6.4
      ims.GRPMBR.Grp_EmpID FORMAT "X(30)":U WIDTH 36.8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 85.6 BY 7.29
         FONT 4 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     cGroupDesc AT ROW 1.1 COL 1.6 NO-LABEL
     Btn_OK AT ROW 1.29 COL 76.4
     Btn_Close AT ROW 1.29 COL 85.6 HELP
          "Cancel Update"
     Bn_Extract AT ROW 2.76 COL 75.8
     CB_SubGroup AT ROW 4.81 COL 11.6 COLON-ALIGNED
     cFromSubGroup AT ROW 4.81 COL 27.6 COLON-ALIGNED NO-LABEL
     CB_Class AT ROW 5.91 COL 11.6 COLON-ALIGNED
     cEmployeeID AT ROW 7.1 COL 27.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
     CB_Change AT ROW 8.19 COL 11.6 COLON-ALIGNED
     cToSubGroup AT ROW 8.19 COL 27.6 COLON-ALIGNED NO-LABEL
     MAIN-BRW AT ROW 10.48 COL 6.4
     iNbr AT ROW 9.62 COL 74.8 COLON-ALIGNED AUTO-RETURN 
     RECT-145 AT ROW 4.67 COL 1.6
     RECT-144 AT ROW 1.14 COL 75.6
     " Members that will Move" VIEW-AS TEXT
          SIZE 24 BY .76 AT ROW 9.71 COL 6.4
          BGCOLOR 0 FGCOLOR 15 FONT 4
     " Set your Criteria to Select Members to Move" VIEW-AS TEXT
          SIZE 43 BY .76 AT ROW 3.91 COL 1.6
          BGCOLOR 0 FGCOLOR 15 
     SPACE(48.19) SKIP(13.27)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 4
         TITLE "Moving Members between Sub-Groups...".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-GRPMBR B "?" ? ims GRPMBR
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW cToSubGroup MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

/* SETTINGS FOR BUTTON Btn_Close IN FRAME MAIN-FRAME
   3                                                                    */
/* SETTINGS FOR BUTTON Btn_OK IN FRAME MAIN-FRAME
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN cFromSubGroup IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       cGroupDesc:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN cToSubGroup IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN iNbr IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       iNbr:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-145 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.GRPMBR"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "GRPMBR.Grp_SerNo = iGrp_SerNo"
     _FldNameList[1]   > ims.GRPMBR.Grp_CertNo
"Grp_CertNo" ? ">>>>>9" "integer" ? ? ? ? ? ? no ? no no "10.8" yes no no "U" "" ""
     _FldNameList[2]   > ims.GRPMBR.Gender
"Gender" "Gndr" ? "character" ? ? ? ? ? ? no ? no no "6" yes no no "U" "" ""
     _FldNameList[3]   > ims.GRPMBR.Grp_Ktg
"Grp_Ktg" "Ktgory" ? "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.GRPMBR.Sub_Group
"Sub_Group" "Old!Sub-Group" ? "character" ? ? ? ? ? ? no ? no no "11.2" yes no no "U" "" ""
     _FldNameList[5]   > ims.GRPMBR.IP_Class
"IP_Class" ? ? "character" ? ? ? ? ? ? no ? no no "6.4" yes no no "U" "" ""
     _FldNameList[6]   > ims.GRPMBR.Grp_EmpID
"Grp_EmpID" ? "X(30)" "character" ? ? ? ? ? ? no ? no no "36.8" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Moving Members between Sub-Groups... */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Extract
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Extract MAIN-FRAME
ON CHOOSE OF Bn_Extract IN FRAME MAIN-FRAME /* Run... */
DO:
   RUN OpenQuery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-FRAME
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* Save */
DO:
   RUN SaveChanges.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Change
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Change MAIN-FRAME
ON ENTRY OF CB_Change IN FRAME MAIN-FRAME /* Change to */
DO:
  ASSIGN Btn_OK:SENSITIVE = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Change MAIN-FRAME
ON VALUE-CHANGED OF CB_Change IN FRAME MAIN-FRAME /* Change to */
DO:
    ASSIGN CB_Change
           cToSubGroup:SCREEN-VALUE = ENTRY(LOOKUP(CB_Change:SCREEN-VALUE, CB_Change:LIST-ITEMS),
                                        cSGNames).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Class
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Class MAIN-FRAME
ON ENTRY OF CB_Class IN FRAME MAIN-FRAME /* Class */
DO:
  ASSIGN Btn_OK:SENSITIVE = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_SubGroup
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_SubGroup MAIN-FRAME
ON ENTRY OF CB_SubGroup IN FRAME MAIN-FRAME /* Sub-Group */
DO:
   ASSIGN Btn_OK:SENSITIVE = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_SubGroup MAIN-FRAME
ON VALUE-CHANGED OF CB_SubGroup IN FRAME MAIN-FRAME /* Sub-Group */
DO:
   ASSIGN CB_SubGroup
          cFromSubGroup:SCREEN-VALUE = ENTRY(LOOKUP(CB_SubGroup:SCREEN-VALUE, CB_SubGroup:LIST-ITEMS),
                                       cSGNames).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cEmployeeID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cEmployeeID MAIN-FRAME
ON ENTRY OF cEmployeeID IN FRAME MAIN-FRAME /* Employee ID Starting with */
DO:
  ASSIGN Btn_OK:SENSITIVE = NO.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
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
   ASSIGN CB_SubGroup:SCREEN-VALUE = ENTRY(1,CB_SubGroup:LIST-ITEMS)
          CB_SubGroup = ENTRY(1,CB_SubGroup:LIST-ITEMS).
   APPLY "VALUE-CHANGED" TO CB_SubGroup.
   APPLY "ENTRY" TO CB_SubGroup.
   WAIT-FOR CHOOSE OF Btn_Close.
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
  DISPLAY cGroupDesc CB_SubGroup cFromSubGroup CB_Class cEmployeeID CB_Change 
          cToSubGroup iNbr 
      WITH FRAME MAIN-FRAME.
  ENABLE cGroupDesc Btn_Close Bn_Extract CB_SubGroup CB_Class cEmployeeID 
         CB_Change MAIN-BRW RECT-144 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery MAIN-FRAME 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN iNbr = 0
          cFromCode = CB_SubGroup:SCREEN-VALUE
          cFromCode = (IF cFromCode = "Any" THEN "" ELSE cFromCode)
          cToCode   = CB_Change:SCREEN-VALUE
          cToCode   = (IF cToCode = ? THEN "" ELSE cToCode)
          cClassCode = CB_Class:SCREEN-VALUE
          cClassList = (IF cClassCode <> "ALL"
                           THEN SUBSTR(cClassCode,1,1)
                           ELSE "012 34")
          cEmployeeID.
   IF cToCode = "" THEN DO:
      MESSAGE "You Must Define Where Members are to be Moved to!" SKIP(1)
              "Please Define the [Change to] field, then Retry." SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   IF cFromCode = cToCode THEN DO:
       MESSAGE "Why Bother? They are Already in the Sub-Group:" cFromCode SKIP(1)
               "The [Sub-Group] and the [Change to] fields are Identical!" SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".
   END.
   IF cEmployeeID <> "" AND
      INDEX(cEmployeeID, "*") = 0 THEN DO:
      MESSAGE "The Employee ID as Entered Would Select at Most One Member," SKIP(1)
              "To Select a Group of Members using the Employee ID, you" SKIP
              "Enter a {*} at the End of your Entry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
   CLOSE QUERY MAIN-BRW.
   SESSION:SET-WAIT-STATE("GENERAL").
   IF cEmployeeID <> "" THEN DO:
      cEmployeeCode = REPLACE(cEmployeeID, "*", "").
      IF cFromCode <> "" THEN DO:
         OPEN QUERY MAIN-BRW 
                FOR EACH GRPMBR WHERE GRPMBR.Grp_SerNo = iGrp_SerNo
                                  AND GRPMBR.Grp_EmpID BEGINS cEmployeeCode
                                  AND GRPMBR.Sub_Group = cFromCode
                                  AND INDEX(cClassList,GRPMBR.IP_Class) > 0 NO-LOCK.
      END.
      ELSE DO:
          OPEN QUERY MAIN-BRW 
                 FOR EACH GRPMBR WHERE GRPMBR.Grp_SerNo = iGrp_SerNo
                                   AND GRPMBR.Grp_EmpID BEGINS cEmployeeCode
                                   AND GRPMBR.Sub_Group <> cToCode
                                   AND INDEX(cClassList,GRPMBR.IP_Class) > 0 NO-LOCK.
      END.
   END.
   ELSE DO:
       IF cFromCode <> "" THEN DO:
          OPEN QUERY MAIN-BRW 
                 FOR EACH GRPMBR WHERE GRPMBR.Grp_SerNo = iGrp_SerNo
                                   AND GRPMBR.Sub_Group = cFromCode
                                   AND INDEX(cClassList,GRPMBR.IP_Class) > 0 NO-LOCK.
       END.
       ELSE DO:
           OPEN QUERY MAIN-BRW 
                  FOR EACH GRPMBR WHERE GRPMBR.Grp_SerNo = iGrp_SerNo
                                    AND GRPMBR.Sub_Group <> cToCode
                                    AND INDEX(cClassList,GRPMBR.IP_Class) > 0 NO-LOCK.
       END.
   END.
   /* Count Members */
   iNbr = 0.
   GET FIRST MAIN-BRW.
   DO WHILE AVAILABLE GRPMBR:
      iNbr = iNbr + 1.
      GET NEXT MAIN-BRW.
   END.
   SESSION:SET-WAIT-STATE("").
   DISPLAY iNbr WITH FRAME MAIN-FRAME.
   ASSIGN Btn_OK:SENSITIVE = (iNbr > 0).
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveChanges MAIN-FRAME 
PROCEDURE SaveChanges :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Work AS LOG NO-UNDO.
DEF VAR cMsg AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LL_Work = NO.
   MESSAGE "Are you Sure you Want to" SKIP(1)
           "MOVE the" TRIM(STRING(iNbr,">>>,>>9")) "Listed Members" SKIP(1)
           "To Sub-Group:" cToCode "-" cToSubGroup:SCREEN-VALUE + "?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Moving Members between Sub-Groups..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   SESSION:SET-WAIT-STATE("GENERAL").
   iNbrChanged = 0.
   GET FIRST MAIN-BRW.
   DO WHILE AVAILABLE GRPMBR:
      FIND B-GRPMBR WHERE RECID(B-GRPMBR) = RECID(GRPMBR) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF AVAILABLE B-GRPMBR THEN DO:
         ASSIGN GRPMBR.Sub_Group = cToCode
                iNbrChanged = iNbrChanged + 1.
      END.
      GET NEXT MAIN-BRW.
   END.
   SESSION:SET-WAIT-STATE("").
   ASSIGN Btn_OK:SENSITIVE = NO
          cMsg = cGroupDesc + ". " + 
                 TRIM(STRING(iNbrChanged,">>>,>>9")) + " Members out of " +
                 TRIM(STRING(iNbr,">>>>>9")) + " were Moved " +
                 "To Sub-Group: " + cToCode + " - " + cToSubGroup:SCREEN-VALUE.
   RUN DBSysLog IN DQ-LIB1 ("U/W","Group",55,cMsg).
   MESSAGE TRIM(STRING(iNbrChanged,">>>>>9")) "Members out of"
           TRIM(STRING(iNbr,">>>>>9")) "were Moved" SKIP(1)
           "To Sub-Group:" cToCode "-" cToSubGroup:SCREEN-VALUE SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   RUN OpenQuery.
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
   ASSIGN cSGNames = ""
          cSGCodes = "".
   FOR EACH GRPSUB WHERE GRPSUB.Grp_SerNo = iGrp_SerNo NO-LOCK:
       ASSIGN cSGCodes = cSGCodes + "," + GRPSUB.Sub_Group 
              cSGNames = cSGNames + "," + REPLACE(GRPSUB.SG_Desc, ",", " ").
   END.
   IF cSGCodes = "" THEN DO:
      MESSAGE "No Sub-Group is Yet Defined!" SKIP(1)
          VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   IF NUM-ENTRIES(cSGCodes) = 2 THEN DO:
       MESSAGE "Only One Sub-Group is Defined!" SKIP(1)
               "What is it that you want to Change?" SKIP(1)
               "To Move Members you need at least 2 Sub-Groups." SKIP(1)
           VIEW-AS ALERT-BOX WARNING.
       RETURN "ERROR".
   END.
   ASSIGN cGroupDesc = pGroupDesc
          CB_SubGroup:LIST-ITEMS = "Any" + cSGCodes
          CB_Change:LIST-ITEMS = cSGCodes.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

