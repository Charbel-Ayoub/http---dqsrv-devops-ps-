&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-USERS FOR USERS.
DEFINE TEMP-TABLE T-Users NO-UNDO LIKE USERS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Frame 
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

/* Local Variable Definitions ---                                       */
{incl\sysvar.i}

&SCOPED-DEFINE MENU_RUN     yes

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\UIBisRUN.i}
&ELSE
&IF "{&MENU_RUN}" = "yes" &THEN
{incl\process.i}
&ENDIF
&ENDIF



DEF BUFFER BB-Users FOR users.


DEF VAR LI_NbrSelected AS INT  NO-UNDO.
DEF VAR LC_Work AS CHAR NO-UNDO.
DEF VAR same AS LOG INITIAL YES.

DEF VAR nbrinlist AS INT.
DEF VAR myLocalList AS CHAR.
DEF VAR i AS INT.

DEF VAR expuserfilepath AS CHAR INITIAL "C:\IMS\AllUsers.d".
DEF VAR expaccessfilepath AS CHAR INITIAL "C:\IMS\AccessRights.d".

DEF TEMP-TABLE t-access 
        
        FIELD t-module AS CHAR
        FIELD t-button AS CHAR
        FIELDS t-user AS CHAR
        FIELD t-unit AS CHAR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Frame
&Scoped-define BROWSE-NAME ACCESS-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ACCESS USERS B-USERS

/* Definitions for BROWSE ACCESS-BRW                                    */
&Scoped-define FIELDS-IN-QUERY-ACCESS-BRW ACCESS.Module ACCESS.Button ~
ACCESS.Button_Desc 
&Scoped-define ENABLED-FIELDS-IN-QUERY-ACCESS-BRW 
&Scoped-define QUERY-STRING-ACCESS-BRW FOR EACH ACCESS ~
      WHERE lookup(users.user_id,access.users) > 0 NO-LOCK
&Scoped-define OPEN-QUERY-ACCESS-BRW OPEN QUERY ACCESS-BRW FOR EACH ACCESS ~
      WHERE lookup(users.user_id,access.users) > 0 NO-LOCK.
&Scoped-define TABLES-IN-QUERY-ACCESS-BRW ACCESS
&Scoped-define FIRST-TABLE-IN-QUERY-ACCESS-BRW ACCESS


/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW USERS.User_Id USERS.User_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH USERS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH USERS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW USERS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW USERS


/* Definitions for BROWSE MAIN-BRW-2                                    */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW-2 B-USERS.User_Id B-USERS.User_Name 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW-2 
&Scoped-define QUERY-STRING-MAIN-BRW-2 FOR EACH B-USERS NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW-2 OPEN QUERY MAIN-BRW-2 FOR EACH B-USERS NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW-2 B-USERS
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW-2 B-USERS


/* Definitions for DIALOG-BOX Main-Frame                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Main-Frame ~
    ~{&OPEN-QUERY-MAIN-BRW}~
    ~{&OPEN-QUERY-MAIN-BRW-2}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS bCancel cFindUser cFindUser-2 MAIN-BRW ~
MAIN-BRW-2 exuser_btn exaccess_btn imaccess_btn copy_btn ACCESS-BRW ~
FILL-IN-3 FILL-IN-4 RECT-2 RECT-3 
&Scoped-Define DISPLAYED-OBJECTS cFindUser cFindUser-2 FILL-IN-3 FILL-IN-4 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON bCancel AUTO-END-KEY  NO-FOCUS
     LABEL "Cancel" 
     SIZE 15 BY 1.14.

DEFINE BUTTON copy_btn 
     LABEL "Copy" 
     SIZE 15 BY 1.14
     FONT 8.

DEFINE BUTTON exaccess_btn 
     LABEL "Rights" 
     SIZE 15 BY 1.14.

DEFINE BUTTON exuser_btn 
     LABEL "Users" 
     SIZE 15 BY 1.14.

DEFINE BUTTON imaccess_btn 
     LABEL "Rights" 
     SIZE 15 BY 1.14.

DEFINE VARIABLE cFindUser AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 29.6 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE cFindUser-2 AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 29.6 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE FILL-IN-3 AS CHARACTER FORMAT "X(256)":U INITIAL "Export" 
      VIEW-AS TEXT 
     SIZE 8.2 BY .62
     FONT 8 NO-UNDO.

DEFINE VARIABLE FILL-IN-4 AS CHARACTER FORMAT "X(256)":U INITIAL "Import" 
      VIEW-AS TEXT 
     SIZE 8.6 BY .67
     FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20 BY 3.67.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 20 BY 2.38.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY ACCESS-BRW FOR 
      ACCESS SCROLLING.

DEFINE QUERY MAIN-BRW FOR 
      USERS SCROLLING.

DEFINE QUERY MAIN-BRW-2 FOR 
      B-USERS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE ACCESS-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS ACCESS-BRW Main-Frame _STRUCTURED
  QUERY ACCESS-BRW NO-LOCK DISPLAY
      ACCESS.Module COLUMN-LABEL "Module" FORMAT "X(10)":U WIDTH 21.8
      ACCESS.Button FORMAT "X(45)":U WIDTH 56
      ACCESS.Button_Desc FORMAT "X(45)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 133.8 BY 9.14
         BGCOLOR 15 FGCOLOR 1 FONT 8 ROW-HEIGHT-CHARS .52 EXPANDABLE TOOLTIP "Group Members".

DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Main-Frame _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      USERS.User_Id FORMAT "X(12)":U WIDTH 20
      USERS.User_Name FORMAT "X(30)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 55.2 BY 10.86
         BGCOLOR 15 FGCOLOR 1 FONT 8
         TITLE BGCOLOR 15 FGCOLOR 1 "From" ROW-HEIGHT-CHARS .6 EXPANDABLE.

DEFINE BROWSE MAIN-BRW-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW-2 Main-Frame _STRUCTURED
  QUERY MAIN-BRW-2 NO-LOCK DISPLAY
      B-USERS.User_Id FORMAT "X(12)":U WIDTH 20
      B-USERS.User_Name FORMAT "X(30)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-COLUMN-SCROLLING SEPARATORS SIZE 54 BY 10.86
         BGCOLOR 8 FGCOLOR 1 FONT 8
         TITLE BGCOLOR 8 FGCOLOR 1 "To" ROW-HEIGHT-CHARS .6 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Frame
     bCancel AT ROW 1.43 COL 116.8
     cFindUser AT ROW 1.48 COL 2.4 HELP
          "Find Group" NO-LABEL DEBLANK  AUTO-RETURN 
     cFindUser-2 AT ROW 1.48 COL 58 HELP
          "Find Group" NO-LABEL DEBLANK  AUTO-RETURN 
     MAIN-BRW AT ROW 2.52 COL 2.4 HELP
          "Select Group"
     MAIN-BRW-2 AT ROW 2.52 COL 58 HELP
          "Select Group"
     exuser_btn AT ROW 4.29 COL 116.8
     exaccess_btn AT ROW 5.71 COL 116.8
     imaccess_btn AT ROW 9.76 COL 116.8
     copy_btn AT ROW 12.19 COL 116.8
     ACCESS-BRW AT ROW 13.48 COL 2.2 HELP
          "Group Members"
     FILL-IN-3 AT ROW 3.43 COL 114 COLON-ALIGNED NO-LABEL
     FILL-IN-4 AT ROW 8.91 COL 114 COLON-ALIGNED NO-LABEL
     RECT-2 AT ROW 3.76 COL 114.6
     RECT-3 AT ROW 9.19 COL 114.6
     SPACE(2.39) SKIP(11.37)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "<insert dialog title>"
         CANCEL-BUTTON bCancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-USERS B "?" ? ims USERS
      TABLE: T-Users T "?" NO-UNDO ims USERS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Frame
                                                                        */
/* BROWSE-TAB MAIN-BRW cFindUser-2 Main-Frame */
/* BROWSE-TAB MAIN-BRW-2 MAIN-BRW Main-Frame */
/* BROWSE-TAB ACCESS-BRW copy_btn Main-Frame */
ASSIGN 
       FRAME Main-Frame:SCROLLABLE       = FALSE
       FRAME Main-Frame:HIDDEN           = TRUE.

ASSIGN 
       ACCESS-BRW:NUM-LOCKED-COLUMNS IN FRAME Main-Frame     = 3.

/* SETTINGS FOR FILL-IN cFindUser IN FRAME Main-Frame
   ALIGN-L                                                              */
/* SETTINGS FOR FILL-IN cFindUser-2 IN FRAME Main-Frame
   ALIGN-L                                                              */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE ACCESS-BRW
/* Query rebuild information for BROWSE ACCESS-BRW
     _TblList          = "ims.ACCESS"
     _Options          = "NO-LOCK"
     _Where[1]         = "lookup(users.user_id,access.users) > 0"
     _FldNameList[1]   > ims.ACCESS.Module
"ACCESS.Module" "Module" ? "character" ? ? ? ? ? ? no ? no no "21.8" yes no no "U" "" ""
     _FldNameList[2]   > ims.ACCESS.Button
"ACCESS.Button" ? "X(45)" "character" ? ? ? ? ? ? no ? no no "56" yes no no "U" "" ""
     _FldNameList[3]   > ims.ACCESS.Button_Desc
"ACCESS.Button_Desc" ? "X(45)" "character" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE ACCESS-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.USERS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > ims.USERS.User_Id
"USERS.User_Id" ? ? "character" ? ? ? ? ? ? no ? no no "20" yes no no "U" "" ""
     _FldNameList[2]   = ims.USERS.User_Name
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW-2
/* Query rebuild information for BROWSE MAIN-BRW-2
     _TblList          = "B-USERS"
     _Options          = "NO-LOCK"
     _FldNameList[1]   > Temp-Tables.B-USERS.User_Id
"B-USERS.User_Id" ? ? "character" ? ? ? ? ? ? no ? no no "20" yes no no "U" "" ""
     _FldNameList[2]   = Temp-Tables.B-USERS.User_Name
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW-2 */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Frame Main-Frame
ON WINDOW-CLOSE OF FRAME Main-Frame /* <insert dialog title> */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cFindUser
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cFindUser Main-Frame
ON LEAVE OF cFindUser IN FRAME Main-Frame
DO:
    IF AVAILABLE Users THEN 
      REPOSITION MAIN-BRW TO RECID RECID(Users) NO-ERROR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cFindUser Main-Frame
ON VALUE-CHANGED OF cFindUser IN FRAME Main-Frame
DO:
  
   RUN GetUser.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cFindUser-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cFindUser-2 Main-Frame
ON LEAVE OF cFindUser-2 IN FRAME Main-Frame
DO: 
    IF AVAILABLE B-Users THEN 
      REPOSITION MAIN-BRW-2 TO RECID RECID(B-Users) NO-ERROR.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cFindUser-2 Main-Frame
ON VALUE-CHANGED OF cFindUser-2 IN FRAME Main-Frame
DO:
  
   RUN GetOtherUser.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME copy_btn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL copy_btn Main-Frame
ON CHOOSE OF copy_btn IN FRAME Main-Frame /* Copy */
DO:
/*
    IF users.level > 50 THEN DO:
        MESSAGE "Cant Copy from User " + users.USER_id + " due to Administrative reasons"
                + CHR(10) + "Check your System Administrator"  VIEW-AS ALERT-BOX ERROR TITLE "Administrative Level".
        APPLY "choose" TO cancel_btn.
        RETURN "".
    END.
*/    
RUN verifycopy.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME exaccess_btn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL exaccess_btn Main-Frame
ON CHOOSE OF exaccess_btn IN FRAME Main-Frame /* Rights */
DO:
    RUN AskMsgexp("Access",expaccessfilepath).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME exuser_btn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL exuser_btn Main-Frame
ON CHOOSE OF exuser_btn IN FRAME Main-Frame /* Users */
DO:
   RUN AskMsgexp("Users",expuserfilepath). 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME imaccess_btn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL imaccess_btn Main-Frame
ON CHOOSE OF imaccess_btn IN FRAME Main-Frame /* Rights */
DO:
    RUN AskMsg("Access",expaccessfilepath).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Frame
ON ENTRY OF MAIN-BRW IN FRAME Main-Frame /* From */
DO:
  APPLY "VALUE-CHANGED" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW Main-Frame
ON VALUE-CHANGED OF MAIN-BRW IN FRAME Main-Frame /* From */
DO:
    
   IF AVAILABLE Users THEN DO:
       ASSIGN
          cFindUser:SCREEN-VALUE = Users.User_ID
          ACCESS-BRW:BGCOLOR = 15.
       OPEN QUERY ACCESS-BRW
              FOR EACH access WHERE lookup(users.user_id,access.users) > 0 NO-LOCK.
       DISPLAY ACCESS-BRW WITH FRAME MAIN-FRAME.
   END.
   ELSE
       CLOSE QUERY ACCESS-BRW.    
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW-2
&Scoped-define SELF-NAME MAIN-BRW-2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW-2 Main-Frame
ON ENTRY OF MAIN-BRW-2 IN FRAME Main-Frame /* To */
DO:
  APPLY "VALUE-CHANGED" TO SELF. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW-2 Main-Frame
ON VALUE-CHANGED OF MAIN-BRW-2 IN FRAME Main-Frame /* To */
DO:
    
   IF AVAILABLE B-Users THEN DO:
            
       ASSIGN 
           cFindUser-2:SCREEN-VALUE = B-Users.User_ID
           cFindUser-2 = B-Users.User_ID
           ACCESS-BRW:BGCOLOR = 8.
       OPEN QUERY ACCESS-BRW
              FOR EACH access WHERE lookup(B-Users.user_id,access.Users) > 0 NO-LOCK.

       DISPLAY ACCESS-BRW WITH FRAME MAIN-FRAME.
    END.
    ELSE
       CLOSE QUERY ACCESS-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME ACCESS-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

FRAME Main-Frame:TITLE = "    IMS Users Management" + FILL(" ",55) +
                         User + FILL(" ",55) + 
                         STRING(TODAY,"99/99/9999") + " - " +
                         STRING(TIME,"HH:MM:SS").
/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   
  RUN enable_UI.
  RUN initialize-frame.
  
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.
&IF DEFINED(UIB_is_Running) EQ 0 &THEN
&IF "{&MENU_RUN}" = "yes" &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
&ENDIF
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AskMsg Main-Frame 
PROCEDURE AskMsg :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER tablename AS CHAR NO-UNDO.
DEF INPUT PARAMETER filepath AS CHAR NO-UNDO.

MESSAGE "Table " + tablename + " Will be Overwritten from the Data File "
         + filepath + ". Are you Sure?" 
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Verify Export" UPDATE choice AS LOGICAL.            
      CASE choice:         
          WHEN TRUE THEN DO:                        
             RUN import-access.                    
          END.
          WHEN FALSE THEN DO:                    
               MESSAGE "Export Process Aborted Manually by System User!"  VIEW-AS ALERT-BOX INFORMATION BUTTONS OK TITLE "Export Aborted".             
               RETURN NO-APPLY.          
          END.
      END CASE.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AskMsgexp Main-Frame 
PROCEDURE AskMsgexp :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER tablename AS CHAR NO-UNDO.
DEF INPUT PARAMETER filepath AS CHAR NO-UNDO.

MESSAGE "Table " + tablename + " Will be Exported To the Data File "
         + filepath + ". Are you Sure?" 
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Verify Export" UPDATE choice AS LOGICAL.            
      CASE choice:         
          WHEN TRUE THEN DO:                    
             IF filepath = expuserfilepath THEN
                                RUN export-users.
             ELSE RUN export-access.                 
          END.
          WHEN FALSE THEN DO:                          
               MESSAGE "Export Process Aborted Manually by System User!"  VIEW-AS ALERT-BOX INFORMATION BUTTONS OK TITLE "Export Aborted".             
               RETURN NO-APPLY.          
          END.
      END CASE.   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE copyUser Main-Frame 
PROCEDURE copyUser :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

FOR EACH ACCESS WHERE lookup(B-Users.User_Id,ACCESS.Users) > 0 :
    NbrInList = LOOKUP(B-Users.User_Id,ACCESS.Users).
    ENTRY(NbrInList,ACCESS.Users) = "".

    DO i = 1 TO NUM-ENTRIES(ACCESS.Users):

        IF ENTRY(i,ACCESS.Users) <> "" THEN
            IF MyLocalList = "" THEN MyLocalList = ENTRY(i,ACCESS.Users).
                ELSE MyLocalList = MyLocalList + "," + ENTRY(i,ACCESS.Users).
    END.
    
    ASSIGN ACCESS.Users = MyLocalList
           MyLocalList = "".
END.
FOR EACH ACCESS WHERE lookup(USERS.User_Id,ACCESS.Users) > 0 :
   ASSIGN 
       ACCESS.Users = REPLACE(ACCESS.Users,ACCESS.Users,ACCESS.Users + "," + B-Users.USER_Id).     
END.
MESSAGE "User " + B-Users.USER_Id + 
        " was successfully granted access similar to user " + USERS.USER_Id 
        VIEW-AS ALERT-BOX TITLE "User Copied Successfully".

RUN Initialize-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Frame  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Frame  _DEFAULT-ENABLE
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
  DISPLAY cFindUser cFindUser-2 FILL-IN-3 FILL-IN-4 
      WITH FRAME Main-Frame.
  ENABLE bCancel cFindUser cFindUser-2 MAIN-BRW MAIN-BRW-2 exuser_btn 
         exaccess_btn imaccess_btn copy_btn ACCESS-BRW FILL-IN-3 FILL-IN-4 
         RECT-2 RECT-3 
      WITH FRAME Main-Frame.
  VIEW FRAME Main-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Main-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE export-access Main-Frame 
PROCEDURE export-access :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME main-frame: 
    OUTPUT TO VALUE(expaccessfilepath).
    FOR EACH Access NO-LOCK:
        EXPORT Access.module Access.BUTTON Access.users Access.units.        
    END.    
    MESSAGE "Table Access was Successfully Exported to File " 
            + expaccessfilepath VIEW-AS ALERT-BOX TITLE "Export Done".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE export-users Main-Frame 
PROCEDURE export-users :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME main-frame:
    OUTPUT TO VALUE(expuserfilepath).
    FOR EACH Users NO-LOCK:
        EXPORT Users.      
    END.
    MESSAGE "Table Users was Successfully Exported to File " 
            + expuserfilepath VIEW-AS ALERT-BOX TITLE "Export Done".   
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetOtherUser Main-Frame 
PROCEDURE GetOtherUser :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   IF cFindUser-2:SCREEN-VALUE <> cFindUser-2 AND
      cFindUser-2:SCREEN-VALUE <> "" THEN DO:
      ASSIGN cFindUser-2.
      FIND FIRST  B-Users  WHERE B-Users.User_ID BEGINS cFindUser-2 NO-LOCK NO-ERROR.
      IF AVAILABLE B-Users THEN DO:
         REPOSITION MAIN-BRW-2 TO RECID RECID(B-Users) NO-ERROR.
      END.
   END.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetUser Main-Frame 
PROCEDURE GetUser :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DO WITH FRAME MAIN-FRAME:
   IF cFindUser:SCREEN-VALUE <> cFindUser AND
      cFindUser:SCREEN-VALUE <> "" THEN DO:
      ASSIGN cFindUser.
      FIND FIRST  B-Users  WHERE B-Users.User_ID BEGINS cFindUser NO-LOCK NO-ERROR.
      IF AVAILABLE B-Users THEN DO:
         REPOSITION MAIN-BRW TO RECID RECID(B-Users) NO-ERROR.
      END.
   END.
END.
RETURN "".

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE import-access Main-Frame 
PROCEDURE import-access :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME main-frame:
    IF SEARCH(expaccessfilepath) = ? THEN MESSAGE "File " 
                + expaccessfilepath + " Was Not Found in the Given Path Name"
                + CHR(10) + "Make Sure to Export the File before Doing this Transaction"
                VIEW-AS ALERT-BOX ERROR TITLE "File Not Found".
    ELSE DO:
        INPUT FROM VALUE(expaccessfilepath).
         FOR EACH t-access NO-LOCK:
             DELETE t-access.
         END.
         REPEAT:
             CREATE t-access.
             IMPORT t-access.
             IF t-module = "" AND t-button = "" THEN DELETE t-access.
         END.
         INPUT CLOSE.

         FOR EACH access,
             EACH t-access WHERE access.module = t-access.t-module 
                             AND access.BUTTON = t-access.t-button:
             ASSIGN access.users = t-access.t-user
                    access.units = t-access.t-unit.
         END.
         MESSAGE "Table Access was Successfully Imported From File " 
                 + expuserfilepath VIEW-AS ALERT-BOX TITLE "Import Done".        
    END.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE initialize-frame Main-Frame 
PROCEDURE initialize-frame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Frame:
  ASSIGN 
      cFindUser-2:SENSITIVE = YES.
  DISPLAY main-brw   WITH FRAME main-frame.
  DISPLAY cfinduser  WITH FRAME main-frame.
  DISPLAY access-brw WITH FRAME main-frame.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE verifycopy Main-Frame 
PROCEDURE verifycopy :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/


MESSAGE "Are you Sure to Copy User " + users.USER_id + 
          " to the User " + b-users.USER_id + " ?!" 
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
          TITLE "Verify Copy" UPDATE choice AS LOGICAL.      
      
      CASE choice:         
          WHEN TRUE THEN DO:            
             RUN copyUser.               
          END.
          WHEN FALSE THEN DO:             
             MESSAGE "Copy Process Aborted Manually by System User!"  VIEW-AS ALERT-BOX INFORMATION BUTTONS OK TITLE "Copy Aborted".             
             RETURN NO-APPLY.          
          END.
      END CASE.
    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

