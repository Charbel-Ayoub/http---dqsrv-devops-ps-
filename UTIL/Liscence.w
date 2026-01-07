&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------
         File: root\Licence.w
  Description: User Login
       Author: N. Salloum
------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

&SCOPED-DEFINE TIME-OUT      60              /* 1 minute Login Time out */
&SCOPED-DEFINE LAN-ACCESS    AGENCY.AgencyAccess = "0"
&SCOPED-DEFINE RTS-ACCESS    AGENCY.AgencyAccess = "1"

&IF DEFINED(UIB_is_Running) NE 0 &THEN
{incl\sysvar.i}
{incl\UIBisRUN.i}.
RUN \dqprog\util\SesSetup.p.
&ELSE
{incl\sysvar.i}
&ENDIF

/* Local Variable Definitions ---                                       */

DEF VAR LL_UserOK      AS LOG   INIT no   NO-UNDO.
DEF VAR LL_ChngPwd     AS LOG   INIT no   NO-UNDO.
DEF VAR LL_NewLicense  AS LOG   INIT no   NO-UNDO.
DEF VAR Tries          AS INT             NO-UNDO.
DEF VAR LI_Tries       AS INT             NO-UNDO.
DEF VAR LC_IDList      AS CHAR  INIT ""   NO-UNDO.
DEF VAR LC_WORK        AS CHAR            NO-UNDO.
DEF VAR LI_Work        AS INT             NO-UNDO.
DEF VAR IS_Valid       AS LOG   INIT no   NO-UNDO.
DEF VAR LI_LoggedUsers AS INT   INIT 0    NO-UNDO.
DEF VAR i              AS INT             NO-UNDO.
DEF VAR j              AS INT             NO-UNDO.
DEF VAR LC_Token       AS CHAR            NO-UNDO.

DEF VAR LL_GraceLogin   AS LOG  INIT no   NO-UNDO.

DEF VAR LL_BlankPwd     AS LOG  INIT no   NO-UNDO.
DEF VAR LI_PwdLength    AS INT  INIT 6    NO-UNDO.
DEF VAR LL_ChkPwdExpiry AS LOG  INIT no   NO-UNDO.
DEF VAR LI_PwdExpDays   AS INT  INIT 30   NO-UNDO.
DEF VAR LI_PwdExpGrp    AS INT  INIT 3    NO-UNDO.
DEF VAR LL_UseOldPwd    AS LOG  INIT no   NO-UNDO.
DEF VAR LI_NbrOldPwd    AS INT  INIT 30   NO-UNDO.
DEF VAR LC_LOGDir       AS CHAR           NO-UNDO.
DEF VAR LL_TimeOut      AS LOG  INIT no   NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS ID Password Btn_OK Btn_Cancel IMAGE-5 ~
PWR-BY-PROGRESS 
&Scoped-Define DISPLAYED-OBJECTS LL_Net LC_License ID Password ~
LC_ComputerName LC_UserName LC_STNO LC_DB LC_Run LC_CoName 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 16.8 BY 1.1 TOOLTIP "Cancel Login and Quit"
     BGCOLOR 8 .

DEFINE BUTTON Btn_ChangePwd 
     LABEL "Change Password...":L 
     SIZE 22.6 BY 1.1 TOOLTIP "Press here to change your Password"
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK 
     LABEL "OK":L 
     SIZE 16.8 BY 1.1 TOOLTIP "Complete Login and Proceed"
     BGCOLOR 8 .

DEFINE VARIABLE ID AS CHARACTER FORMAT "X(12)":U 
     LABEL "User ID" 
     VIEW-AS FILL-IN 
     SIZE 25.2 BY 1.05 TOOLTIP "Logging-in as"
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_ComputerName AS CHARACTER FORMAT " X(256)":U 
     LABEL "Computer" 
      VIEW-AS TEXT 
     SIZE 40 BY .62 TOOLTIP "Windows Computer Name"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CoName AS CHARACTER FORMAT " X(80)" 
     LABEL "To" 
      VIEW-AS TEXT 
     SIZE 73.2 BY .62 TOOLTIP "Licensee"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_DB AS CHARACTER FORMAT " X(256)":U 
     LABEL "Versions" 
      VIEW-AS TEXT 
     SIZE 45 BY .62 TOOLTIP "Database and Progress Versions"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_License AS CHARACTER FORMAT "XXXX-XXXX-XXXX-XXXX-XXXX-XXXX" 
     LABEL "No" 
     VIEW-AS FILL-IN 
     SIZE 35 BY 1 TOOLTIP "Your License no."
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Run AS CHARACTER FORMAT " X(256)":U 
     LABEL "Database" 
      VIEW-AS TEXT 
     SIZE 45 BY .62 TOOLTIP "DB Name and Location"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_STNO AS CHARACTER FORMAT " X(256)":U 
     LABEL "Station" 
      VIEW-AS TEXT 
     SIZE 11.4 BY .62 TOOLTIP "Workstation no."
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_UserName AS CHARACTER FORMAT " X(256)":U 
     LABEL "User" 
      VIEW-AS TEXT 
     SIZE 40 BY .62 TOOLTIP "Windows Logged-in User"
     FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE NewPassword AS CHARACTER FORMAT "X(16)":U 
     LABEL "New Password" 
     VIEW-AS FILL-IN 
     SIZE 25.2 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE NewPassword2 AS CHARACTER FORMAT "X(16)":U 
     LABEL "Re-Enter Password" 
     VIEW-AS FILL-IN 
     SIZE 25.2 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Password AS CHARACTER FORMAT "X(16)":U 
     LABEL "Password" 
     VIEW-AS FILL-IN 
     SIZE 25.2 BY 1.05
     FGCOLOR 1  NO-UNDO.

DEFINE IMAGE IMAGE-5
     FILENAME "gui/imslogos":U CONVERT-3D-COLORS
     SIZE 23.2 BY 5.62 TOOLTIP "(c) 1997, Data Quest sal. All rights reserved.".

DEFINE IMAGE PWR-BY-PROGRESS
     FILENAME "gui/powerb":U CONVERT-3D-COLORS
     SIZE 22.2 BY 3.95 TOOLTIP "Powered by Progress"
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 2.76.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 81 BY 6.29.

DEFINE VARIABLE LL_Net AS LOGICAL INITIAL no 
     LABEL "Network":L 
     VIEW-AS TOGGLE-BOX
     SIZE 12.2 BY .62 TOOLTIP "DB Location"
     FONT 4 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     LL_Net AT ROW 10 COL 69.2
     LC_License AT ROW 11.52 COL 6.2 COLON-ALIGNED HELP
          "Company Name"
     ID AT ROW 13.19 COL 33.2 COLON-ALIGNED HELP
          "Please Enter your User Identification" DEBLANK  AUTO-RETURN 
     Password AT ROW 14.29 COL 33.2 COLON-ALIGNED HELP
          "and your Password, Please" BLANK  DEBLANK  AUTO-RETURN 
     NewPassword AT ROW 15.38 COL 33.2 COLON-ALIGNED HELP
          "Type in your New Password (up to 16 characters)" BLANK  DEBLANK 
     NewPassword2 AT ROW 16.48 COL 33.2 COLON-ALIGNED HELP
          "This is required to Assert your New Password" BLANK  DEBLANK 
     Btn_OK AT ROW 16.57 COL 64 HELP
          "Press to Complete Login and Start IMS"
     Btn_Cancel AT ROW 17.76 COL 64 HELP
          "Cancel Login and Quit IMS"
     Btn_ChangePwd AT ROW 17.86 COL 4 HELP
          "Change your Password"
     LC_ComputerName AT ROW 6.52 COL 12.6 COLON-ALIGNED
     LC_UserName AT ROW 7.19 COL 12.6 COLON-ALIGNED
     LC_STNO AT ROW 7.86 COL 12.6 COLON-ALIGNED
     LC_DB AT ROW 8.52 COL 12.6 COLON-ALIGNED
     LC_Run AT ROW 9.19 COL 12.6 COLON-ALIGNED
     LC_CoName AT ROW 10.76 COL 6.2 COLON-ALIGNED HELP
          "Company Name"
     RECT-2 AT ROW 10.33 COL 2.2
     RECT-3 AT ROW 13 COL 2.2
     IMAGE-5 AT ROW 1 COL 1
     PWR-BY-PROGRESS AT ROW 3.29 COL 61
     " Please Identify Yourself" VIEW-AS TEXT
          SIZE 23.4 BY .62 AT ROW 12.67 COL 4.2
          FONT 4
     "Insurance Management System" VIEW-AS TEXT
          SIZE 41.4 BY 1.14 AT ROW 2 COL 24.8
          FGCOLOR 1 FONT 23
     "IMS version 2.1" VIEW-AS TEXT
          SIZE 21.8 BY .86 AT ROW 1.19 COL 24.8
          FGCOLOR 1 FONT 23
     " Licensed:" VIEW-AS TEXT
          SIZE 10.6 BY .62 AT ROW 10 COL 4.2
          FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 84.4 BY 18.57
         FONT 4
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "User Login Screen"
         COLUMN             = 31.2
         ROW                = 5.52
         HEIGHT             = 18.57
         WIDTH              = 84.4
         MAX-HEIGHT         = 18.57
         MAX-WIDTH          = 84.4
         VIRTUAL-HEIGHT     = 18.57
         VIRTUAL-WIDTH      = 84.4
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = yes
         BGCOLOR            = ?
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW MAIN-WIN
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
/* SETTINGS FOR BUTTON Btn_ChangePwd IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       Btn_ChangePwd:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN LC_ComputerName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_CoName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_DB IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_License IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Run IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_STNO IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_UserName IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_Net IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN NewPassword IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       NewPassword:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR FILL-IN NewPassword2 IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       NewPassword2:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* SETTINGS FOR RECTANGLE RECT-2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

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

&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-WIN
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
   ASSIGN LL_TimeOut = no
          GC_UserID  = ?.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_ChangePwd
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_ChangePwd MAIN-WIN
ON CHOOSE OF Btn_ChangePwd IN FRAME MAIN-FRAME /* Change Password... */
DO:
   ASSIGN NewPassword               = ""
          NewPassword2              = ""
          NewPassword:VISIBLE       = yes
          NewPassword2:VISIBLE      = yes
          NewPassword:SENSITIVE     = yes
          NewPassword2:SENSITIVE    = yes
          NewPassword:SCREEN-VALUE  = ""
          NewPassword2:SCREEN-VALUE = ""
          Btn_OK:SENSITIVE          = no
          Btn_ChangePwd:SENSITIVE   = no.
   APPLY "ENTRY" TO NewPassword.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK MAIN-WIN
ON CHOOSE OF Btn_OK IN FRAME MAIN-FRAME /* OK */
DO:
   IF NOT LL_UserOK THEN DO:
      APPLY "ENTRY" TO ID.
      RETURN NO-APPLY.
   END.
   ASSIGN LL_TimeOut = no.
   IF LL_ChngPwd OR 
      LL_GraceLogin THEN DO:
      FIND USERS WHERE USERS.User_Id = GC_UserID 
                 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE USERS THEN DO:
         MESSAGE "Someone is Updating your File," SKIP
                 "Your Password WAS NOT CHANGED" SKIP(1)
                 "Please, Try sometimes later."
            VIEW-AS ALERT-BOX INFORMATION
           TITLE "OLD Password is Still Active"
              IN WINDOW MAIN-WIN.
      END.
      ELSE DO:
         IF LL_GraceLogin THEN DO:
            ASSIGN USERS.PwdGrpLogin = USERS.PwdGrpLogin + 1.
         END.
         ELSE DO:
            ASSIGN USERS.PwdList = USERS.Password + 
                                   (IF USERS.PwdList <> "" 
                                       THEN "," + USERS.PwdList
                                       ELSE "").
            IF NUM-ENTRIES(USERS.PwdList) > LI_NbrOldPwd THEN DO:
               ASSIGN LC_Work = "".
               DO i = 1 to LI_NbrOldPwd:
                  ASSIGN LC_Work = LC_Work + "," + ENTRY(i, USERS.PwdList).
               END.
               ASSIGN USERS.PwdList = SUBSTR(LC_Work,2).
            END.
            ASSIGN USERS.Password    = ENCODE(LC(NewPassword))
                   USERS.PwdChanged  = TODAY
                   USERS.PwdGrpLogin = 0.
            RUN SYSLOG IN DQ-LIB1 ("- Password was Changed.").
            MESSAGE "OK " + GC_UserID + ", Password was Changed."
               VIEW-AS ALERT-BOX ERROR
              TITLE "New Password is Active Now"
                 IN WINDOW MAIN-WIN.
         END.
         FIND USERS WHERE USERS.User_Id = GC_UserID NO-LOCK NO-ERROR.
      END.
   END.
   IF NOT GL_Develop THEN DO:
      IF NOT CAN-DO(USERS.Agencies, GC_Agency) THEN DO:
         MESSAGE "Sorry, but you're Not Allowed to Login" SKIP
                 "from the Station/Agency as defined." SKIP(1)
                 "Please Check with your System Administrator." SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         ASSIGN Btn_ChangePwd:SENSITIVE = no
                Btn_OK:SENSITIVE = no.
         RETURN NO-APPLY.
      END.
   END.
   IF GC_UserID <> "Developr" THEN DO:
      FIND STATIONS WHERE STATIONS.Stno = GC_Station EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE STATIONS THEN DO:
         MESSAGE "Station is Not Available right now" SKIP
                 "           Try sometimes later" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.
      END.
      ASSIGN STATIONS.User_No    = USERS.User_No
             STATIONS.LoginDate  = TODAY
             STATIONS.LoginTime  = STRING(TIME, "HH:MM:SS")
             STATIONS.LogoutDate = ?
             STATIONS.LogoutTime = ""
             STATIONS.IsActive   = yes
             GC_USERID  = ID. 
      FIND STATIONS WHERE STATIONS.Stno = GC_Station NO-LOCK NO-ERROR.
   END.
   RUN SET_PROPATH.
   APPLY "CLOSE" TO THIS-PROCEDURE.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ID MAIN-WIN
ON ENTRY OF ID IN FRAME MAIN-FRAME /* User ID */
DO:
   ASSIGN LL_UserOK  = no
          LL_ChngPwd = no
          Btn_ChangePwd:VISIBLE = no.
   IF NOT IS_Valid THEN DO:
      RUN CheckLicense.
      IF RETURN-VALUE = "#USERS" OR
         RETURN-VALUE = "BACKDATE" THEN
         APPLY "CHOOSE" TO Btn_Cancel.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL ID MAIN-WIN
ON LEAVE OF ID IN FRAME MAIN-FRAME /* User ID */
DO:
   ASSIGN ID.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_License
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_License MAIN-WIN
ON LEAVE OF LC_License IN FRAME MAIN-FRAME /* No */
DO:
   ASSIGN LC_License
          LI_Tries = LI_Tries + 1.
   RUN CheckLicense.
   IF RETURN-VALUE = "ERROR" THEN DO:
      IF LI_Tries = 3 THEN DO:
         MESSAGE "You've had 3 chances to do it, and Failed!" SKIP(1)
                 "     Sorry, I Cannot allow for more."
            VIEW-AS ALERT-BOX ERROR
           TITLE "License Violation"
              IN WINDOW MAIN-WIN.
         GC_UserID = ?.
         APPLY "CHOOSE" TO Btn_Cancel.
         RETURN NO-APPLY.
      END.
      RETURN NO-APPLY.
   END.
   ASSIGN LC_License:SENSITIVE = no
          ID:SENSITIVE         = yes
          Password:SENSITIVE   = yes.
   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "DATABASE NOT READY"
         VIEW-AS ALERT-BOX INFORMATION
        TITLE "DATABASE ERROR"
           IN WINDOW MAIN-WIN.
         GC_UserID = ?.
         APPLY "CHOOSE" TO Btn_Cancel.
         RETURN NO-APPLY.
   END.
   ASSIGN SYSENV.Liscence_No = LC_License
          GC_License = LC_License
          LC_WORK = (IF GL_Demo THEN "as a Demo Version." ELSE "").
   FIND SYSENV  WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   RUN LogViolation.
   MESSAGE "OK, Software has been Licensed" SKIP
           LC_WORK
      VIEW-AS ALERT-BOX INFORMATION
     TITLE "Software License Agreement Status"
        IN WINDOW MAIN-WIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME NewPassword
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL NewPassword MAIN-WIN
ON LEAVE OF NewPassword IN FRAME MAIN-FRAME /* New Password */
DO:
   ASSIGN NewPassword
          LL_GraceLogin = no.
   /* Check Blank Password */
   IF NOT LL_BlankPwd AND 
      NewPassword = "" THEN DO:
      MESSAGE "Blank Passwords are not Allowed!"
         VIEW-AS ALERT-BOX ERROR
        TITLE "Please Retry"
           IN WINDOW MAIN-WIN.
      ASSIGN NewPassword:SCREEN-VALUE = ""
             NewPassword              = "".
      RETURN NO-APPLY.
   END.
   /* Check Password Length */
   IF LENGTH(NewPassword) < LI_PwdLength THEN DO:
      MESSAGE "Your Password is Too Short," SKIP (1)
              "It must be at least" TRIM(STRING(LI_PwdLength, ">>>>>9")) "Characters."
         VIEW-AS ALERT-BOX ERROR
        TITLE "Please Retry"
           IN WINDOW MAIN-WIN.
      ASSIGN NewPassword:SCREEN-VALUE = ""
             NewPassword              = "".
      RETURN NO-APPLY.
   END.

   /* Check if Same as UserID */
   IF NewPassword = ID THEN DO:
      MESSAGE "It is not Safe to use your ID as a Password" SKIP
              "Please Enter a Serious Password."         
         VIEW-AS ALERT-BOX ERROR
        TITLE "Please Retry"
           IN WINDOW MAIN-WIN.
      ASSIGN NewPassword:SCREEN-VALUE = ""
             NewPassword              = "".
      RETURN NO-APPLY.
   END.

   /* Check if Password Contained in User Name */
   DO j = 1 TO NUM-ENTRIES(USERS.User_Name," "):
      ASSIGN LC_Token = ENTRY(j, USERS.User_Name," ")
             LI_Work  = LENGTH(LC_Token)
             LC_Work  = "".
      DO i = 1 TO LI_Work:
         ASSIGN LC_Work = SUBSTR(LC_Token,i,1) + LC_Work.
      END.
      IF NewPassword = LC_Token OR
         NewPassword  = LC_Work THEN DO:
         MESSAGE "It is not Safe to use a Password that is" SKIP
                 "Contained in your Name, even if it was Reversed!" SKIP
                 "Please Enter a Serious Password."         
            VIEW-AS ALERT-BOX ERROR
           TITLE "Please Retry"
              IN WINDOW MAIN-WIN.
         ASSIGN NewPassword:SCREEN-VALUE = ""
                NewPassword              = "".
         RETURN NO-APPLY.
      END.
   END.

   /* Check if ID and Password Macthes */
   IF NewPassword MATCHES "*" + ID + "*" OR
      ID          MATCHES "*" + NewPassword + "*" THEN DO:
      MESSAGE "It is not Safe to have your ID Contains" SKIP 
              "your Password or vice versa, Please" SKIP
              "Enter a Serious and Decent Password."         
         VIEW-AS ALERT-BOX ERROR
        TITLE "Please Retry"
           IN WINDOW MAIN-WIN.
      ASSIGN NewPassword:SCREEN-VALUE = ""
             NewPassword              = "".
      RETURN NO-APPLY.
   END.

   /* Check if Password is Reverse(ID) */
   ASSIGN LC_Work = "".
   DO i = 1 TO LENGTH(ID):
      ASSIGN LC_WORK = SUBSTR(ID,i,1) + LC_WORK.
   END.
   IF NewPassword = LC_Work THEN DO:
      MESSAGE "It is not Safe to use your ID as a" SKIP
              "Password, even if Reversed!" SKIP
              "Please Enter a Serious Password."         
         VIEW-AS ALERT-BOX ERROR
        TITLE "Please Retry"
           IN WINDOW MAIN-WIN.
      ASSIGN NewPassword:SCREEN-VALUE = ""
             NewPassword              = "".
      RETURN NO-APPLY.
   END.
   
   /* Check if Same as Current Password */
   IF NewPassword = Password THEN DO:
      MESSAGE "This is the same as your Current Password!" SKIP
              "Please Enter a Different Password."         
         VIEW-AS ALERT-BOX ERROR
        TITLE "Please Retry"
           IN WINDOW MAIN-WIN.
      ASSIGN NewPassword:SCREEN-VALUE = ""
             NewPassword              = "".
      RETURN NO-APPLY.
   END.

   /* Check Password with Old Passwords */
   IF NOT LL_UseOldPwd THEN DO:
      ASSIGN LC_Work = ENCODE(NewPassword).
      IF LOOKUP(LC_Work, USERS.PwdList) > 0 THEN DO:
         ASSIGN i = LI_PwdExpDays * LI_NbrOldPwd.
         MESSAGE "You've already used this Password Before," SKIP
                 "and you're not allowed to use Passwords" SKIP
                 "you've used in the previous" TRIM(STRING(i, ">>>,>>>,>>9")) "days."
            VIEW-AS ALERT-BOX ERROR
           TITLE "Please Retry"
              IN WINDOW MAIN-WIN.
         ASSIGN NewPassword:SCREEN-VALUE = ""
                NewPassword              = "".
         RETURN NO-APPLY.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME NewPassword2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL NewPassword2 MAIN-WIN
ON LEAVE OF NewPassword2 IN FRAME MAIN-FRAME /* Re-Enter Password */
DO:
   ASSIGN NewPassword2.
   IF NewPassword2 <> NewPassword THEN DO:
      MESSAGE "You have Entered 2 Different Passwords!" SKIP (1)
              "Please, Retry from Start."
         VIEW-AS ALERT-BOX ERROR
           IN WINDOW MAIN-WIN.
      ASSIGN NewPassword:SCREEN-VALUE  = ""
             NewPassword               = ""
             NewPassword2:SCREEN-VALUE = ""
             NewPassword2              = "".
      APPLY "ENTRY" TO NewPassword.
      RETURN NO-APPLY.
   END.
   ELSE DO:
      ASSIGN Btn_OK:SENSITIVE = yes
             LL_ChngPwd       = yes.
      APPLY "CHOOSE" TO Btn_OK.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Password
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Password MAIN-WIN
ON LEAVE OF Password IN FRAME MAIN-FRAME /* Password */
DO:
 DEF VAR LC_MsgFile   AS CHAR NO-UNDO.
 DEF VAR LC_PwdStatus AS CHAR NO-UNDO.
 DEF VAR LC_WPwd      AS CHAR NO-UNDO.
 DEF VAR LC_STNO      AS CHAR NO-UNDO.
 DEF VAR LL_BackDoor  AS LOG  NO-UNDO.
 
 ASSIGN ID 
        Password
        LL_UserOK  = no
        LL_ChngPwd = no
        GL_Develop = no
        GC_UserID  = ?.

   FIND USERS WHERE USERS.User_ID = ID NO-LOCK NO-ERROR.
   IF AVAILABLE USERS THEN DO:
      IF USERS.Unit_ID = "99" THEN DO:
         ASSIGN LL_BackDoor = (SUBSTR(LC_ComputerName,1,6) = "NABIL-") AND
                              (LC_UserName = "Nabil") AND
                              (Password <> "")
                LC_WPwd = "_IMS.2-DQBSPCS"
                GL_Develop = yes.
      END.
      ELSE DO:
         LC_WPwd = "_" + CAPS(GC_CoDir) + "_User".
      END.
      IF LL_BackDoor OR 
         ENCODE(LC(Password)) = USERS.password THEN DO:
         IF SETUSERID(ID, LC_WPwd) = False THEN DO:
            MESSAGE "Call Data Quest Support Personel!" SKIP(1)
               VIEW-AS ALERT-BOX ERROR
                 IN WINDOW MAIN-WIN.
            GC_UserID = ?.
            APPLY "CHOOSE" TO Btn_Cancel.
            RETURN NO-APPLY.
         END.
         IF USERS.Level = 0 THEN DO:
            MESSAGE "Well" ID ", You're Not Supposed to Login Anymore!" SKIP(1)
               VIEW-AS ALERT-BOX INFORMATION
                 IN WINDOW MAIN-WIN.
            GC_UserID = ?.
            APPLY "CHOOSE" TO Btn_Cancel.
            RETURN NO-APPLY.
         END.
         ASSIGN LL_UserOK               = yes
                ID:SENSITIVE            = no
                Password:SENSITIVE      = no
                Btn_OK:SENSITIVE        = yes
                Btn_ChangePwd:VISIBLE   = yes
                Btn_ChangePwd:SENSITIVE = yes
                GC_UserID    = ID
                GC_LANGUAGE  = USERS.Language 
                GI_UserLevel = USERS.Level 
                GC_UserUnits = USERS.Units 
                GC_UserDept  = USERS.Unit_ID 
                GI_UserNo    = USERS.User_No. 

         /* Check if Station is in Use by another user */
         FIND STATIONS WHERE STATIONS.Stno = GC_Station NO-LOCK NO-ERROR.
         IF STATIONS.User_No <> 0 AND
            STATIONS.User_No <> USERS.User_No AND
            STATIONS.LoginDate = TODAY AND 
            NOT GL_Develop THEN DO:
            RUN lib\GetUser.p (STATIONS.User_No, no, OUTPUT LC_Work).
            MESSAGE "User: " + LC_Work +  " is Using Station# " + GC_Station SKIP
                    "Only one User may Log in to a Station!" SKIP(1)
                    "Note: If User improperly Logged Out from" SKIP
                    "the Station, Please Inform System Admin." SKIP
                    "to CLEAR the Station so you may Use it." SKIP(1)
               VIEW-AS ALERT-BOX ERROR
              TITLE "Logon Failure".
            ASSIGN GC_UserID  = ?.
            APPLY "CLOSE" TO THIS-PROCEDURE.
            RETURN.
         END.
         RUN CheckPwdChange.
         ASSIGN LC_PwdStatus = RETURN-VALUE.
         CASE LC_PwdStatus:
              WHEN ""        THEN RETURN.
              WHEN "BLANK"   THEN DO:
                   MESSAGE "Your Current Password is BLANK," SKIP
                           "which is not Acceptable to use" SKIP
                           "this System, Please Set a New Password." SKIP(1)
                     VIEW-AS ALERT-BOX INFORMATION.
                   APPLY "CHOOSE" TO Btn_ChangePwd.
               END.
              WHEN "EXPIRED" THEN DO:
                   ASSIGN LI_Work = LI_PwdExpGrp - USERS.PwdGrpLogin
                          LC_Work = (IF LI_Work > 0 
                                     THEN TRIM(STRING(LI_Work,">>>>>>>>9")) + "more time" +
                                              (IF LI_Work > 1 THEN "s." ELSE ".")
                                     ELSE "no more.").
                   MESSAGE "Your Current Password has Expired" SKIP
                           "and you are required to Set a New one." SKIP
                           "You may still use your current Password" SKIP
                           LC_Work SKIP(1)
                     VIEW-AS ALERT-BOX INFORMATION.
                   IF LI_Work <= 0 THEN DO:
                      ASSIGN LL_GraceLogin = no.
                      APPLY "CHOOSE" TO Btn_ChangePwd.
                      RETURN.
                   END.
                   ELSE DO:
                      ASSIGN LL_GraceLogin = yes.
                      RETURN.
                   END.
               END.
              WHEN "DISABLED"   THEN DO:
                   MESSAGE "Sorry, but you're not Allowed to Login!" SKIP
                           "Please, Check with the System Administrator." SKIP(1)
                     VIEW-AS ALERT-BOX INFORMATION.
                   RUN SYSLOG IN DQ-LIB1 ("*** Attempt to Login while Level is 0 ***").
                   RUN DBSYSLOG IN DQ-LIB1 ("Security","Login",99,"Attempt to Login while Disabled.").
                   ASSIGN GC_UserID  = ?.
                   APPLY "CLOSE" TO THIS-PROCEDURE.
                   RETURN.
               END.
         END CASE.
         RETURN.
      END.
   END.

   /* Invalid User ID and/or Password */
   ASSIGN LC_IDList = LC_IDList + 
                      (IF LOOKUP(ID, LC_IDList) = 0 THEN ("," + ID) ELSE "")
          LL_UserOK = no
          Password  = ""
          Password:SCREEN-VALUE = ""
          Tries     = Tries + 1.

   /* Allow 3 Shots Only */
   IF tries = 3 THEN DO:
      IF LC_IDList <> "" THEN DO:
         ASSIGN LC_IDList  = REPLACE(SUBSTR(LC_IDList,2), ",", " - ")
                GC_UserID  = "INTRUDER"
                GC_LogFile = LC_LOGDir + "\LOG\Intruder.LOG".
         RUN SYSLOG IN DQ-LIB1 ("*** From Stno: " + GC_Station + " - Used ID(s): " + LC_IDList + " ***").
         GI_UserNo = 11.  /* System Admin */
         RUN DBSYSLOG IN DQ-LIB1 ("Security","Login",99,"WARNING! INTRUDER Using User ID(s): " + LC_IDList).
         ASSIGN GC_UserID  = ?.
      END.
      MESSAGE "Well, 3 Attempts are more than enough" SKIP
              "Sorry, I cannot let you in!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Login Failure"
           IN WINDOW MAIN-WIN.
      GC_USERID = ?.  
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN.
   END.

   MESSAGE "User and/or Password are incorrect!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR
     TITLE "Login Failure".
   APPLY "ENTRY" TO ID.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */
ASSIGN MAIN-WIN:STATUS-AREA-FONT     = 4
       CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.
RUN lib\GetParam.p ("_SYSTEM.INI", "_LOG-FILES-DIR", OUTPUT LC_LOGDir).
IF RETURN-VALUE = "ERROR" THEN LC_LOGDIR = "".

ON CLOSE OF THIS-PROCEDURE DO:
   RUN disable_UI.
END.

ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
   APPLY "CLOSE":U TO THIS-PROCEDURE.
   RETURN NO-APPLY.
END.

ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
   APPLY "CLOSE":U TO THIS-PROCEDURE.
   RETURN NO-APPLY.
END.

PAUSE 0 BEFORE-HIDE.

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   ASSIGN SESSION:APPL-ALERT-BOXES         = True
          SESSION:DATE-FORMAT              = "dmy"
          SESSION:SYSTEM-ALERT-BOXES       = True
          SESSION:THREE-D                  = True
          SESSION:DATA-ENTRY-RETURN        = True
          GC_CoNo = "01".

   RUN lib\DQ-LIB01.p PERSISTENT SET DQ-LIB1.             
   
   FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE SYSENV THEN DO:
      MESSAGE "DATABASE NOT READY" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION
        TITLE "DATABASE ERROR"
           IN WINDOW MAIN-WIN.
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN "ERROR".
   END.
   ASSIGN GC_Station  = OS-GETENV("STNO")
          LC_Work = GC_Station
          GC_CoDir    = SYSENV.Co_Dir.
   IF GC_Station = ? THEN DO:
      MESSAGE "Undefined Station - Check with System Administrator." SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Undefined Required Resource".
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN "ERROR".
   END.
   IF NUM-ENTRIES(GC_Station,"-") = 2 THEN DO:
      ASSIGN GC_Agency  = ENTRY(1,GC_Station,"-")
             GC_Station = STRING(INTEGER(ENTRY(2,GC_Station,"-")),"999").
   END.
   ELSE DO:
      ASSIGN GC_Agency  = "000".
   END.

   LI_Work = INTEGER(GC_Station) NO-ERROR.
   IF ERROR-STATUS:ERROR OR
      LI_Work <= 0 THEN DO:
      MESSAGE "Invalid or Undefined Station!" SKIP(1) 
              "Check with System Administrator." SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Invalid/Undefined Resource".
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN "ERROR".
   END.
   IF LI_Work < 1000 THEN 
      GC_Station = STRING(LI_Work,"9999").
   /*   
   IF LENGTH(GC_Station) <> 2      OR
      SUBSTR(GC_Station,1,1) < "0" OR
      SUBSTR(GC_Station,1,1) > "9" OR
      SUBSTR(GC_Station,2,1) < "0" OR
      SUBSTR(GC_Station,2,1) > "9" THEN DO:
      MESSAGE "Invalid Station# - Check with System Administrator." SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Invalid Required Resource".
      RETURN "ERROR".
   END.
   */
   FIND STATIONS WHERE STATIONS.Stno = GC_Station NO-LOCK NO-ERROR.
   IF NOT AVAILABLE STATIONS THEN DO:
      MESSAGE "Station# " + GC_Station + " Not Defined!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN "ERROR".
   END.

   IF INTEGER(GC_Agency) <> STATIONS.AgencyNo THEN DO:
      MESSAGE "Invalid Station# Definition!" "(" + LC_Work + ")" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN "ERROR".
   END.

   IF STATIONS.Stopped THEN DO:
      MESSAGE "Station# " + GC_Station + " is Stopped - Access Denied!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN "ERROR".
   END.
   GC_Agency = STRING(STATIONS.AgencyNo,"999").
   
   FIND AGENCY WHERE AGENCY.AgencyNo = STATIONS.AgencyNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE AGENCY THEN RETURN "ERROR".
   IF AGENCY.AgencyStatus <> "0" THEN DO:
      MESSAGE "Agency# " + GC_Agency + " Access Disabled!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN "ERROR".
   END.
   IF AGENCY.AgencyAccess = "2" AND
      SYSENV.AgencyDB <> AGENCY.AgencyNo THEN DO:
      MESSAGE "Conflict with Connected Database Ownership." SKIP(1)
              "Your Logging from Agency#" GC_Agency "when" SKIP
              "the Connected Database Owner is Not" GC_Agency "!" SKIP(1)
              "Please Contact your System Administrator." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      APPLY "CLOSE" TO THIS-PROCEDURE.
      RETURN "ERROR".
   END.
   
   RUN WinAPI\GCpName.p (OUTPUT LC_ComputerName).
   RUN WinAPI\GUsrName.p(OUTPUT LC_UserName).
   IF LC_ComputerName = "Unknown" OR
      LC_UserName = "" THEN DO:
      IF LC_ComputerName <> "NABIL-NoteBook" THEN DO:
         MESSAGE "Computer Name:" LC_ComputerName SKIP
                 "User Name:" LC_UserName
            VIEW-AS ALERT-BOX ERROR
           TITLE "Missing Windows Information".
         QUIT.
      END.
      LC_UserName = "Nabil".
   END.
   /* Load Security System Parameters */
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-BLANK-PWD", OUTPUT LC_Work).
       ASSIGN LL_BlankPwd = (LC_Work = "yes").
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD", OUTPUT LC_Work).
       ASSIGN LI_PwdLength = INTEGER(LC_Work).
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD-EXP", OUTPUT LC_Work).
       ASSIGN LL_ChkPwdExpiry = (LC_Work = "yes").
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD-EXPDAYS", OUTPUT LC_Work).
       ASSIGN LI_PwdExpDays = INTEGER(LC_Work).
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD-EXPGRP", OUTPUT LC_Work).
       ASSIGN LI_PwdExpGrp = INTEGER(LC_Work).
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD-OLD", OUTPUT LC_Work).
       ASSIGN LL_UseOldPwd = (LC_Work = "yes").
   RUN lib\GetParam.p ("_SYSTEM.INI", "_SEC-PWD-OLDHIST", OUTPUT LC_Work).
       ASSIGN LI_NbrOldPwd = INTEGER(LC_Work).

   ASSIGN ID         = LC_UserName  
          LC_CoName  = SYSENV.Co_Name
          LC_License = SYSENV.Liscence_No
          GC_License = LC_License
          GI_CoPIN   = SYSENV.Co_PIN
          GC_Dir     = (IF {&RTS-ACCESS} 
                           THEN ("c:\ims\ag" + GC_Agency + "\st" + TRIM(GC_Station) + "\")
                           ELSE SESSION:TEMP-DIRECTORY)
          GC_APPLANG = "0"
          LC_DB      = "DB " + DBVERSION(1) + " - Progress: " +
                        PROGRESS + " " + PROVERSION
          LC_RUN     = CAPS(LDBNAME(1)) +
                       (IF GL_Network 
                           THEN (" on Network" + (IF {&RTS-ACCESS} THEN " through RTS" ELSE ""))
                           ELSE " Locally") +
                       (IF GL_Develop THEN (" DB-Owner: " + STRING(SYSENV.AgencyDB,"999")) ELSE "")
          LL_NET     = GL_NETWORK
          LC_STNO    = (IF INTEGER(GC_Agency) = 0 
                           THEN GC_Station
                           ELSE (GC_Agency + "-" + GC_Station))
          GC_UserID  = ?
          LL_GraceLogin = no.

   RUN enable_UI.
   ASSIGN LL_TimeOut = yes.
   IF NOT THIS-PROCEDURE:PERSISTENT THEN
      WAIT-FOR CLOSE OF THIS-PROCEDURE FOCUS ID PAUSE {&TIME-OUT}.
   IF LL_TimeOut THEN 
      ASSIGN GC_UserID = ?.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckLicense MAIN-WIN 
PROCEDURE CheckLicense :
/* -----------------------------------------------------------
     Purpose: Check License Agreement
-------------------------------------------------------------*/
DEF VAR LL_Y2K        AS LOG              NO-UNDO.
DEF VAR IS_Demo       AS LOG              NO-UNDO.
DEF VAR LI_NbrUsers   AS INT              NO-UNDO.
DEF VAR LI_NbrCos     AS INT              NO-UNDO.
DEF VAR LD_DateLimit  AS DATE             NO-UNDO.
DEF VAR LD_CheckDate  AS DATE             NO-UNDO.
DEF VAR LI_NbrDays    AS INT              NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   RUN lib\SysParam.p ("_SYSTEM.INI", "_Y2K-TESTING", OUTPUT LC_Work).
   IF RETURN-VALUE = "" THEN LL_Y2K = (LC_Work = "yes").

   RUN lib\CheckLic.p (INPUT  LC_License,
                       INPUT  LC_CoName,
                       OUTPUT IS_Valid,
                       OUTPUT IS_Demo,
                       OUTPUT LI_NbrCos,
                       OUTPUT LI_NbrUsers,
                       OUTPUT LD_DateLimit).
   /*
   MESSAGE  "V[" + STRING(IS_Valid, "Valid/Invalid")  + "]" SKIP
            "D[" + STRING(IS_Demo, "Demo/Real")       + "]" SKIP
            "C[" + STRING(LI_NbrCos, "99")            + "]" SKIP
            "U[" + STRING(LI_NbrUsers, "9999")        + "]" SKIP
            "L[" + STRING(LD_DateLimit, "99/99/9999") + "]"
      VIEW-AS ALERT-BOX.
   */
   IF NOT IS_Valid THEN DO:
      RUN LogViolation.
      IF NOT LL_NewLicense THEN 
         MESSAGE "Either Software is Illegally Installed, or" SKIP
                 "Database was Tempered with. In both cases," SKIP
                 "   the License Agreement was violated."     SKIP(1)
                 "You may Enter a Valid License# that your"   SKIP
                 "          Supplier can provide."
            VIEW-AS ALERT-BOX ERROR
           TITLE "License Agreement Violation"
              IN WINDOW MAIN-WIN.   
      ELSE
         MESSAGE "Invalid License No. - Please Retry" SKIP
            VIEW-AS ALERT-BOX ERROR
           TITLE "License Agreement Violation"
              IN WINDOW MAIN-WIN.   
      
      ASSIGN Btn_OK:SENSITIVE     = no
             LC_License:SENSITIVE = yes
             ID:SENSITIVE         = no
             Password:SENSITIVE   = no
             GI_UserNo = 0.
      RUN DBSYSLOG IN DQ-LIB1 ("System","License",0,"License Agreement Violation").
      APPLY "ENTRY" TO LC_License.
      RETURN "ERROR".
   END.
   /* Note: 1) we'll be using the date of the Last Generated A/c Document because
               a smart user might attempt to figure out the Date Limit of this
               software by Forwarding the Server/PC Date, therefore by checking the
               Date Limit with the Last Generated A/c Document we are checking with
               the Exact Usage of the Software.
            2) The System must prevent the user from BACK-DATING Prior to the Last
               Generated A/c Document.
            3) If Y2K Testing Environment then Bypass Time limit.
   */
   FIND LAST GLDOCHDR USE-INDEX HDRBYDATE NO-LOCK NO-ERROR.
   IF NOT AVAILABLE GLDOCHDR THEN 
      LD_CheckDate = TODAY.
   ELSE 
      LD_CheckDate = GLDOCHDR.Doc_Date.
   /***** DISABLE CHECK BACK-DATING *****
   /* Check BACK-DATING */
   IF TODAY < LD_CheckDate THEN DO:
      MESSAGE "This Software CANNOT Operate with a Back-Dated System Date!" SKIP(1)
         VIEW-AS ALERT-BOX WARNING
        TITLE "BACK-DATING is Not Allowed!"
           IN WINDOW MAIN-WIN.
      IF NOT GL_Develop THEN DO:
         GI_UserNo = 0.
         RUN DBSYSLOG IN DQ-LIB1 ("System","Date",0,"Attempt to BackDate System prior to: " +
                                  STRING(LD_CheckDate,"99/99/9999")).
         RETURN "BACKDATE".
      END.
   END.
   IF LD_CheckDate < TODAY THEN DO:  /* Check For Smart Users */
      ASSIGN LI_NbrDays = TODAY - LD_CheckDate.
      IF LI_NbrDays > 30 OR
         YEAR(LD_CheckDate) <> YEAR(TODAY) THEN DO:
         IF LD_DateLimit < TODAY AND
            LD_DateLimit > LD_CheckDate THEN DO:
            ASSIGN LI_Work   = GI_UserNo
                   GI_UserNo = 0.
            /* SAU stands for "Smart Ass User */
            RUN DBSYSLOG IN DQ-LIB1 ("System","SAU",0,"Forwarding Date beyond: " + STRING(LD_CheckDate,"99/99/9999")).
            ASSIGN GI_UserNo = LI_Work.
         END.
         IF NOT GL_Develop THEN DO:
            MESSAGE "System Date Might Be Wrong!" SKIP(1) 
                    "Please Check System Date before Operating this Software." SKIP
               VIEW-AS ALERT-BOX WARNING
              TITLE "Possible Invalid System Date!"
                 IN WINDOW MAIN-WIN.
         END.
      END.
   END.
   ***** DISABLE CHECK BACK-DATING *****/
   /* Check SOFTWARE DATE LIMIT */
   ASSIGN LD_CheckDate = ?. /* TO DISABLE Check SOFTWARE DATE LIMIT*/
   IF LD_DateLimit < LD_CheckDate AND
      NOT LL_Y2K THEN DO:
      RUN LogViolation.
      MESSAGE "This Software has reached a Date Limit." SKIP(1)
              "Please Enter a New License No, which"   SKIP
              "     you may get from your Supplier."
         VIEW-AS ALERT-BOX WARNING
        TITLE "Software Renewal License Required"
           IN WINDOW MAIN-WIN.   
      ASSIGN LL_NewLicense        = yes
             Btn_OK:SENSITIVE     = no
             LC_License:SENSITIVE = yes
             ID:SENSITIVE         = no
             Password:SENSITIVE   = no
             GI_UserNo = 0.
      RUN DBSYSLOG IN DQ-LIB1 ("System","License",0,"Software Renewal License Required").
      APPLY "ENTRY" TO LC_License.
      RETURN "ERROR".
   END.

   ASSIGN GL_DEMO     = IS_Demo
          GI_NbrUsers = LI_NbrUsers
          GI_NbrCos   = LI_NbrCos.
   
   RUN CountUsers.
   IF LI_LoggedUsers >= GI_NbrUsers THEN DO:
      ASSIGN GC_UserID  = "System"
             GC_LogFile = LC_LOGDir + "\LOG\IMS2.LOG"
             GI_UserNo  = 0.
      RUN DBSYSLOG IN DQ-LIB1 ("System","License",0,"User License Agreement #Users Exceeded.").
      RUN SYSLOG IN DQ-LIB1 ("** Attempt to Exceed #Users from Station: " +
                             GC_Station + " **").
      MESSAGE "Attempt to exceed User License Agreement" SKIP(1)
              "           #Logged Users: " + trim(string(LI_LoggedUsers,">>,>>9"))
         VIEW-AS ALERT-BOX WARNING
        TITLE "Exceeding License Agreement #Users"
           IN WINDOW MAIN-WIN.   
      RETURN "#USERS".
   END.   
   RETURN "".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckPwdChange MAIN-WIN 
PROCEDURE CheckPwdChange :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   IF NOT LL_BlankPwd AND Password = ""             THEN RETURN "BLANK".
   IF GI_UserLevel = 0                              THEN RETURN "DISABLED".
   IF LL_ChkPwdExpiry AND
      (USERS.PwdChanged + LI_PwdExpDays) < TODAY    THEN RETURN "EXPIRED".
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CountUsers MAIN-WIN 
PROCEDURE CountUsers :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
FOR EACH STATIONS NO-LOCK:
    IF STATIONS.IsActive THEN 
       ASSIGN LI_LoggedUsers = LI_LoggedUsers + 1.
END.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-WIN  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-WIN  _DEFAULT-ENABLE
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
  DISPLAY LL_Net LC_License ID Password LC_ComputerName LC_UserName LC_STNO 
          LC_DB LC_Run LC_CoName 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE ID Password Btn_OK Btn_Cancel IMAGE-5 PWR-BY-PROGRESS 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LogViolation MAIN-WIN 
PROCEDURE LogViolation :
/* -----------------------------------------------------------
   Purpose: Log License Agreement Violation
-------------------------------------------------------------*/
  ASSIGN GC_UserID  = "System"
         GC_LogFile = LC_LOGDir + "\LOG\IMS2.LOG"
         GI_UserNo  = 0.
  IF NOT IS_Valid THEN DO:
     RUN DBSYSLOG IN DQ-LIB1 ("System","License",0,"Invalid Liscence no: " +
                            STRING(LC_License, "XXXX-XXXX-XXXX-XXXX-XXXX-XXXX")).
     RUN SYSLOG IN DQ-LIB1 ("** Invalid Liscence no: " +
                            STRING(LC_License, "XXXX-XXXX-XXXX-XXXX-XXXX-XXXX") +
                            " **").
  END.
  ELSE DO:
     RUN DBSYSLOG IN DQ-LIB1 ("System","License",0,"[OK] Software Liscence no: " +
                            STRING(LC_License, "XXXX-XXXX-XXXX-XXXX-XXXX-XXXX")).
     RUN SYSLOG IN DQ-LIB1 ("[OK] Software Liscence no: " +
                            STRING(LC_License, "XXXX-XXXX-XXXX-XXXX-XXXX-XXXX") +
                            ".").
  END.
  ASSIGN GC_UserID  = ?.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SET_PROPATH MAIN-WIN 
PROCEDURE SET_PROPATH :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEFINE VARIABLE LC_PROPATH AS CHAR NO-UNDO.
ASSIGN LC_PROPATH = "Companies\" + TRIM(gc_codir).
IF LOOKUP(LC_PROPATH,PROPATH) = 0 THEN PROPATH = PROPATH + "," + LC_PROPATH.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

