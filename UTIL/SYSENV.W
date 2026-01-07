&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/*------------------------------------------------------------------------

         File: util\sysenv.w
  Description: System Environment Table
  Input Param: <none>
 Output Param: <none>
       Author: Nabil Salloum
      Created: 09/21/95 -  4:26 pm

------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

&IF DEFINED(UIB_is_Running) NE 0 &THEN
    {incl\sysvar.i "NEW" "GLOBAL"}.
    {incl\UIBisRun.i}
    RUN \dqprog\util\SesSetup.p.                /* Session Setup */
&ELSE
    {incl\sysvar.i}
&ENDIF

{incl\process.i}

/* Local Variable Definitions ---                                       */
DEF VAR i         AS INT  NO-UNDO.
DEF VAR lc_Month  AS CHAR NO-UNDO.
DEF VAR lc_Update AS CHAR NO-UNDO.
DEF VAR LL_OK     AS LOG  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES SYSENV

/* Definitions for FRAME MAIN-FRAME                                     */
&Scoped-define FIELDS-IN-QUERY-MAIN-FRAME SYSENV.Co_No SYSENV.Co_Name ~
SYSENV.Co_Short SYSENV.Co_PIN SYSENV.Liscence_No SYSENV.App_language ~
SYSENV.Base_Cur SYSENV.USD_Cur SYSENV.Budget_Cur SYSENV.Acc_Unit ~
SYSENV.Retain_Years SYSENV.Fin_Beg_MM SYSENV.Auto_GL_Create SYSENV.CRCField ~
SYSENV.Auto_Trf SYSENV.AgencyDB SYSENV.Post_Dated SYSENV.Unbalanced_Doc ~
SYSENV.Fiscal_Year SYSENV.Prev_Year_Closed SYSENV.Co_Dir SYSENV.Stamp_Frq ~
SYSENV.Stamps_Program SYSENV.Stamps_Routine SYSENV.Tax_Frq ~
SYSENV.Tax_Program SYSENV.Tax_Routine SYSENV.LC_Fxd_Stp ~
SYSENV.PrvYr_Periods SYSENV.Current_Periods 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-FRAME SYSENV.Co_No ~
SYSENV.Co_Name SYSENV.Co_Short SYSENV.Co_PIN SYSENV.Liscence_No ~
SYSENV.App_language SYSENV.USD_Cur SYSENV.Budget_Cur SYSENV.Acc_Unit ~
SYSENV.Retain_Years SYSENV.Fin_Beg_MM SYSENV.Auto_GL_Create SYSENV.CRCField ~
SYSENV.Auto_Trf SYSENV.AgencyDB SYSENV.Post_Dated SYSENV.Unbalanced_Doc ~
SYSENV.Fiscal_Year SYSENV.Prev_Year_Closed SYSENV.Co_Dir SYSENV.Stamp_Frq ~
SYSENV.Stamps_Program SYSENV.Stamps_Routine SYSENV.Tax_Frq ~
SYSENV.Tax_Program SYSENV.Tax_Routine SYSENV.LC_Fxd_Stp ~
SYSENV.PrvYr_Periods SYSENV.Current_Periods 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-FRAME SYSENV
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-FRAME SYSENV

&Scoped-define FIELD-PAIRS-IN-QUERY-MAIN-FRAME~
 ~{&FP1}Co_No ~{&FP2}Co_No ~{&FP3}~
 ~{&FP1}Co_Name ~{&FP2}Co_Name ~{&FP3}~
 ~{&FP1}Co_Short ~{&FP2}Co_Short ~{&FP3}~
 ~{&FP1}Co_PIN ~{&FP2}Co_PIN ~{&FP3}~
 ~{&FP1}Liscence_No ~{&FP2}Liscence_No ~{&FP3}~
 ~{&FP1}USD_Cur ~{&FP2}USD_Cur ~{&FP3}~
 ~{&FP1}Budget_Cur ~{&FP2}Budget_Cur ~{&FP3}~
 ~{&FP1}Acc_Unit ~{&FP2}Acc_Unit ~{&FP3}~
 ~{&FP1}Retain_Years ~{&FP2}Retain_Years ~{&FP3}~
 ~{&FP1}Fin_Beg_MM ~{&FP2}Fin_Beg_MM ~{&FP3}~
 ~{&FP1}CRCField ~{&FP2}CRCField ~{&FP3}~
 ~{&FP1}AgencyDB ~{&FP2}AgencyDB ~{&FP3}~
 ~{&FP1}Fiscal_Year ~{&FP2}Fiscal_Year ~{&FP3}~
 ~{&FP1}Co_Dir ~{&FP2}Co_Dir ~{&FP3}~
 ~{&FP1}Stamp_Frq ~{&FP2}Stamp_Frq ~{&FP3}~
 ~{&FP1}Stamps_Program ~{&FP2}Stamps_Program ~{&FP3}~
 ~{&FP1}Stamps_Routine ~{&FP2}Stamps_Routine ~{&FP3}~
 ~{&FP1}Tax_Frq ~{&FP2}Tax_Frq ~{&FP3}~
 ~{&FP1}Tax_Program ~{&FP2}Tax_Program ~{&FP3}~
 ~{&FP1}Tax_Routine ~{&FP2}Tax_Routine ~{&FP3}~
 ~{&FP1}LC_Fxd_Stp ~{&FP2}LC_Fxd_Stp ~{&FP3}~
 ~{&FP1}PrvYr_Periods ~{&FP2}PrvYr_Periods ~{&FP3}~
 ~{&FP1}Current_Periods ~{&FP2}Current_Periods ~{&FP3}
&Scoped-define OPEN-QUERY-MAIN-FRAME OPEN QUERY MAIN-FRAME FOR EACH SYSENV SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-FRAME SYSENV
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-FRAME SYSENV


/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS SYSENV.Co_No SYSENV.Co_Name SYSENV.Co_Short ~
SYSENV.Co_PIN SYSENV.Liscence_No SYSENV.App_language SYSENV.USD_Cur ~
SYSENV.Budget_Cur SYSENV.Acc_Unit SYSENV.Retain_Years SYSENV.Fin_Beg_MM ~
SYSENV.Auto_GL_Create SYSENV.CRCField SYSENV.Auto_Trf SYSENV.AgencyDB ~
SYSENV.Post_Dated SYSENV.Unbalanced_Doc SYSENV.Fiscal_Year ~
SYSENV.Prev_Year_Closed SYSENV.Co_Dir SYSENV.Stamp_Frq ~
SYSENV.Stamps_Program SYSENV.Stamps_Routine SYSENV.Tax_Frq ~
SYSENV.Tax_Program SYSENV.Tax_Routine SYSENV.LC_Fxd_Stp ~
SYSENV.PrvYr_Periods SYSENV.Current_Periods 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Co_No ~{&FP2}Co_No ~{&FP3}~
 ~{&FP1}Co_Name ~{&FP2}Co_Name ~{&FP3}~
 ~{&FP1}Co_Short ~{&FP2}Co_Short ~{&FP3}~
 ~{&FP1}Co_PIN ~{&FP2}Co_PIN ~{&FP3}~
 ~{&FP1}Liscence_No ~{&FP2}Liscence_No ~{&FP3}~
 ~{&FP1}USD_Cur ~{&FP2}USD_Cur ~{&FP3}~
 ~{&FP1}Budget_Cur ~{&FP2}Budget_Cur ~{&FP3}~
 ~{&FP1}Acc_Unit ~{&FP2}Acc_Unit ~{&FP3}~
 ~{&FP1}Retain_Years ~{&FP2}Retain_Years ~{&FP3}~
 ~{&FP1}Fin_Beg_MM ~{&FP2}Fin_Beg_MM ~{&FP3}~
 ~{&FP1}CRCField ~{&FP2}CRCField ~{&FP3}~
 ~{&FP1}AgencyDB ~{&FP2}AgencyDB ~{&FP3}~
 ~{&FP1}Fiscal_Year ~{&FP2}Fiscal_Year ~{&FP3}~
 ~{&FP1}Co_Dir ~{&FP2}Co_Dir ~{&FP3}~
 ~{&FP1}Stamp_Frq ~{&FP2}Stamp_Frq ~{&FP3}~
 ~{&FP1}Stamps_Program ~{&FP2}Stamps_Program ~{&FP3}~
 ~{&FP1}Stamps_Routine ~{&FP2}Stamps_Routine ~{&FP3}~
 ~{&FP1}Tax_Frq ~{&FP2}Tax_Frq ~{&FP3}~
 ~{&FP1}Tax_Program ~{&FP2}Tax_Program ~{&FP3}~
 ~{&FP1}Tax_Routine ~{&FP2}Tax_Routine ~{&FP3}~
 ~{&FP1}LC_Fxd_Stp ~{&FP2}LC_Fxd_Stp ~{&FP3}~
 ~{&FP1}PrvYr_Periods ~{&FP2}PrvYr_Periods ~{&FP3}~
 ~{&FP1}Current_Periods ~{&FP2}Current_Periods ~{&FP3}
&Scoped-define ENABLED-TABLES SYSENV
&Scoped-define FIRST-ENABLED-TABLE SYSENV
&Scoped-Define ENABLED-OBJECTS Btn_Help Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS SYSENV.Co_No SYSENV.Co_Name SYSENV.Co_Short ~
SYSENV.Co_PIN SYSENV.Liscence_No SYSENV.App_language SYSENV.Base_Cur ~
SYSENV.USD_Cur SYSENV.Budget_Cur SYSENV.Acc_Unit SYSENV.Retain_Years ~
SYSENV.Fin_Beg_MM SYSENV.Auto_GL_Create SYSENV.CRCField SYSENV.Auto_Trf ~
SYSENV.AgencyDB SYSENV.Post_Dated SYSENV.Unbalanced_Doc SYSENV.Fiscal_Year ~
SYSENV.Prev_Year_Closed SYSENV.Co_Dir SYSENV.Stamp_Frq ~
SYSENV.Stamps_Program SYSENV.Stamps_Routine SYSENV.Tax_Frq ~
SYSENV.Tax_Program SYSENV.Tax_Routine SYSENV.LC_Fxd_Stp ~
SYSENV.PrvYr_Periods SYSENV.Current_Periods 
&Scoped-Define DISPLAYED-OBJECTS LC_Periods 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 SYSENV.Co_No SYSENV.Co_Name SYSENV.Co_Short ~
SYSENV.Co_PIN SYSENV.Liscence_No SYSENV.App_language SYSENV.USD_Cur ~
SYSENV.Budget_Cur SYSENV.Acc_Unit SYSENV.Retain_Years SYSENV.Fin_Beg_MM ~
SYSENV.Auto_GL_Create SYSENV.CRCField SYSENV.Auto_Trf SYSENV.AgencyDB ~
SYSENV.Post_Dated SYSENV.Unbalanced_Doc SYSENV.Fiscal_Year ~
SYSENV.Prev_Year_Closed SYSENV.Co_Dir SYSENV.Stamp_Frq ~
SYSENV.Stamps_Program SYSENV.Stamps_Routine SYSENV.Tax_Frq ~
SYSENV.Tax_Program SYSENV.Tax_Routine SYSENV.LC_Fxd_Stp ~
SYSENV.PrvYr_Periods SYSENV.Current_Periods 
&Scoped-define List-3 SYSENV.Liscence_No SYSENV.Auto_GL_Create ~
SYSENV.CRCField SYSENV.Auto_Trf SYSENV.Post_Dated SYSENV.Unbalanced_Doc ~
SYSENV.Co_Dir SYSENV.Stamps_Program SYSENV.Stamps_Routine ~
SYSENV.Tax_Program SYSENV.Tax_Routine Btn_Cancel 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     IMAGE-UP FILE "icons/cancel-u":U
     IMAGE-DOWN FILE "icons/cancel-d":U
     IMAGE-INSENSITIVE FILE "icons/cancel-h":U
     LABEL "Cancel":L 
     SIZE 15.2 BY 1.38 TOOLTIP "Cancel"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Help DEFAULT 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U NO-FOCUS
     LABEL "&Help":L 
     SIZE 5.6 BY 1.38 TOOLTIP "Help"
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     IMAGE-UP FILE "icons/ok-u":U
     IMAGE-DOWN FILE "icons/ok-d":U
     IMAGE-INSENSITIVE FILE "icons/ok-h":U
     LABEL "OK":L 
     SIZE 15.2 BY 1.38 TOOLTIP "Done"
     BGCOLOR 8 .

DEFINE VARIABLE LC_Periods AS CHARACTER FORMAT "X(48)":U INITIAL "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec" 
     VIEW-AS FILL-IN 
     SIZE 77 BY 1
     FGCOLOR 0 FONT 25 NO-UNDO.

DEFINE RECTANGLE RECT-28
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 17 BY 2.95.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 117.8 BY 3.67.

DEFINE RECTANGLE RECT-4
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 43 BY 1.86.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-FRAME FOR 
      SYSENV SCROLLING.
&ANALYZE-RESUME

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     SYSENV.Co_No AT ROW 1.43 COL 12.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Licensed to"
          VIEW-AS FILL-IN 
          SIZE 5 BY 1
          BGCOLOR 15 FGCOLOR 4 
     SYSENV.Co_Name AT ROW 1.43 COL 23 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT "X(80)"
          VIEW-AS FILL-IN 
          SIZE 78 BY 1
          BGCOLOR 15 FGCOLOR 4 
     SYSENV.Co_Short AT ROW 1.43 COL 101.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN  FORMAT "X(10)"
          VIEW-AS FILL-IN 
          SIZE 17.2 BY 1
          BGCOLOR 15 FGCOLOR 4 
     SYSENV.Co_PIN AT ROW 2.52 COL 23 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 4 FONT 1
     SYSENV.Liscence_No AT ROW 2.52 COL 49.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "XXXX-XXXX-XXXX-XXXX-XXXX-XXXX"
          VIEW-AS FILL-IN 
          SIZE 43 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SYSENV.App_language AT ROW 3.24 COL 105 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "English", "0":U,
"French", "1":U,
"Arabic", "2":U
          SIZE 13 BY 2.24 TOOLTIP "Application Language"
          FGCOLOR 1 
     SYSENV.Base_Cur AT ROW 3.62 COL 23 COLON-ALIGNED AUTO-RETURN 
          LABEL "Local C/Y"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 7 FGCOLOR 14 
     SYSENV.USD_Cur AT ROW 3.62 COL 49.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "USD C/Y Code"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 9 
     SYSENV.Budget_Cur AT ROW 3.62 COL 86.8 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 9 
     SYSENV.Acc_Unit AT ROW 4.71 COL 23 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 9 
     SYSENV.Retain_Years AT ROW 4.71 COL 49.4 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 9 
     SYSENV.Fin_Beg_MM AT ROW 4.71 COL 86.8 COLON-ALIGNED AUTO-RETURN  FORMAT "99"
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 9 
     SYSENV.Auto_GL_Create AT ROW 5.86 COL 25
          VIEW-AS TOGGLE-BOX
          SIZE 19.4 BY 1
          FGCOLOR 1 
     SYSENV.CRCField AT ROW 5.86 COL 49.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 69 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SYSENV.Auto_Trf AT ROW 6.81 COL 25
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY 1
          FGCOLOR 1 
     SYSENV.AgencyDB AT ROW 6.95 COL 86.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Database Owner Agency no"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 15 FGCOLOR 9 
     SYSENV.Post_Dated AT ROW 7.67 COL 25
          VIEW-AS TOGGLE-BOX
          SIZE 19.8 BY 1
          FGCOLOR 1 
     SYSENV.Unbalanced_Doc AT ROW 8.62 COL 25
          VIEW-AS TOGGLE-BOX
          SIZE 20.8 BY 1
          FGCOLOR 1 
     Btn_Help AT ROW 18.81 COL 37.2 HELP
          "Help"
     SYSENV.Fiscal_Year AT ROW 9.67 COL 23 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7.8 BY 1
          BGCOLOR 15 FGCOLOR 4 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     SYSENV.Prev_Year_Closed AT ROW 9.67 COL 35.8
          VIEW-AS TOGGLE-BOX
          SIZE 23.6 BY 1
          FGCOLOR 1 
     SYSENV.Co_Dir AT ROW 9.67 COL 88.4 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SYSENV.Stamp_Frq AT ROW 10.76 COL 23 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SYSENV.Stamps_Program AT ROW 10.76 COL 39.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 35 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SYSENV.Stamps_Routine AT ROW 10.76 COL 88.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SYSENV.Tax_Frq AT ROW 11.91 COL 23 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SYSENV.Tax_Program AT ROW 11.91 COL 39.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 35 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SYSENV.Tax_Routine AT ROW 11.91 COL 88.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 30 BY 1
          BGCOLOR 15 FGCOLOR 1 
     SYSENV.LC_Fxd_Stp AT ROW 13.05 COL 23 COLON-ALIGNED
          VIEW-AS FILL-IN 
          SIZE 14 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_Periods AT ROW 15.05 COL 23.4 COLON-ALIGNED NO-LABEL
     SYSENV.PrvYr_Periods AT ROW 16.14 COL 23.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Previous Year" FORMAT " X   X   X   X   X   X   X   X   X   X   X   X"
          VIEW-AS FILL-IN 
          SIZE 77 BY 1
          BGCOLOR 15 FGCOLOR 4 FONT 25
     SYSENV.Current_Periods AT ROW 17.24 COL 23.4 COLON-ALIGNED AUTO-RETURN 
          LABEL "Current Year" FORMAT " X   X   X   X   X   X   X   X   X   X   X   X"
          VIEW-AS FILL-IN 
          SIZE 77 BY 1
          BGCOLOR 15 FGCOLOR 4 FONT 25
     Btn_OK AT ROW 18.81 COL 4 HELP
          "Ok"
     Btn_Cancel AT ROW 18.81 COL 19.8 HELP
          "Cancel"
     RECT-28 AT ROW 2.76 COL 103
     " Periods  Status" VIEW-AS TEXT
          SIZE 16.2 BY .76 AT ROW 14.38 COL 3.8
          FGCOLOR 4 
     RECT-3 AT ROW 14.81 COL 2.2
     RECT-4 AT ROW 18.57 COL 1.8
     "Note: ( X ) means Month Closed, Journal Not Printed," VIEW-AS TEXT
          SIZE 54.8 BY .71 AT ROW 18.62 COL 45.6
          FGCOLOR 4 FONT 4
     "( P ) means Month Closed, Journal is Printed." VIEW-AS TEXT
          SIZE 44.2 BY .71 AT ROW 19.48 COL 51.6
          FGCOLOR 4 FONT 4
     " Language" VIEW-AS TEXT
          SIZE 11.2 BY .62 AT ROW 2.52 COL 104.2
     " Options:" VIEW-AS TEXT
          SIZE 8.6 BY .81 AT ROW 6 COL 16
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 121 BY 19.57
         FONT 1.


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
         TITLE              = "IMS version 2.0 (c) Copyright 1997, Data Quest. All rights reserved"
         COLUMN             = 23.2
         ROW                = 3.57
         HEIGHT             = 19.57
         WIDTH              = 121
         MAX-HEIGHT         = 19.57
         MAX-WIDTH          = 121
         VIRTUAL-HEIGHT     = 19.57
         VIRTUAL-WIDTH      = 121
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
/* SETTINGS FOR FILL-IN SYSENV.Acc_Unit IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       SYSENV.Acc_Unit:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR FILL-IN SYSENV.AgencyDB IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR RADIO-SET SYSENV.App_language IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR TOGGLE-BOX SYSENV.Auto_GL_Create IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR TOGGLE-BOX SYSENV.Auto_Trf IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR FILL-IN SYSENV.Base_Cur IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR BUTTON Btn_Cancel IN FRAME MAIN-FRAME
   3                                                                    */
ASSIGN 
       Btn_Cancel:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "1,,1,".

ASSIGN 
       Btn_Help:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "SYSENV-FORM".

ASSIGN 
       Btn_OK:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "1,,1,".

/* SETTINGS FOR FILL-IN SYSENV.Budget_Cur IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN SYSENV.Co_Dir IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR FILL-IN SYSENV.Co_Name IN FRAME MAIN-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN SYSENV.Co_No IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN SYSENV.Co_PIN IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN SYSENV.Co_Short IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN SYSENV.CRCField IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR FILL-IN SYSENV.Current_Periods IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN SYSENV.Fin_Beg_MM IN FRAME MAIN-FRAME
   2 EXP-FORMAT                                                         */
/* SETTINGS FOR FILL-IN SYSENV.Fiscal_Year IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN SYSENV.LC_Fxd_Stp IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN LC_Periods IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SYSENV.Liscence_No IN FRAME MAIN-FRAME
   2 3 EXP-FORMAT                                                       */
/* SETTINGS FOR TOGGLE-BOX SYSENV.Post_Dated IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR TOGGLE-BOX SYSENV.Prev_Year_Closed IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN SYSENV.PrvYr_Periods IN FRAME MAIN-FRAME
   2 EXP-LABEL EXP-FORMAT                                               */
ASSIGN 
       SYSENV.PrvYr_Periods:MANUAL-HIGHLIGHT IN FRAME MAIN-FRAME = TRUE.

/* SETTINGS FOR RECTANGLE RECT-28 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-3 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-4 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN SYSENV.Retain_Years IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN SYSENV.Stamps_Program IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR FILL-IN SYSENV.Stamps_Routine IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR FILL-IN SYSENV.Stamp_Frq IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN SYSENV.Tax_Frq IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN SYSENV.Tax_Program IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR FILL-IN SYSENV.Tax_Routine IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR TOGGLE-BOX SYSENV.Unbalanced_Doc IN FRAME MAIN-FRAME
   2 3                                                                  */
/* SETTINGS FOR FILL-IN SYSENV.USD_Cur IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(MAIN-WIN)
THEN MAIN-WIN:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MAIN-FRAME
/* Query rebuild information for FRAME MAIN-FRAME
     _TblList          = "ims.SYSENV"
     _Query            is OPENED
*/  /* FRAME MAIN-FRAME */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON END-ERROR OF FRAME MAIN-FRAME
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  APPLY "CHOOSE" TO Btn_Help.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSENV.Acc_Unit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSENV.Acc_Unit MAIN-WIN
ON HELP OF SYSENV.Acc_Unit IN FRAME MAIN-FRAME /* A/c Unit */
DO:
   {incl\FldHelp.i "help\Unit_ID.w('A',False, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSENV.Base_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSENV.Base_Cur MAIN-WIN
ON HELP OF SYSENV.Base_Cur IN FRAME MAIN-FRAME /* Local C/Y */
DO:
   {incl/fldhelp.i "help\cur_code.w (True, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-WIN
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Help
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Help MAIN-WIN
ON CHOOSE OF Btn_Help IN FRAME MAIN-FRAME /* Help */
OR HELP OF FRAME MAIN-FRAME
DO:
   RUN help\AppHelp.p (Btn_Help:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSENV.Budget_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSENV.Budget_Cur MAIN-WIN
ON HELP OF SYSENV.Budget_Cur IN FRAME MAIN-FRAME /* Control C/Y */
DO:
   {incl/fldhelp.i "help\cur_code.w (True, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSENV.Budget_Cur MAIN-WIN
ON LEAVE OF SYSENV.Budget_Cur IN FRAME MAIN-FRAME /* Control C/Y */
DO:
   ASSIGN {&SELF-NAME}.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = {&SELF-NAME} NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Invalid C/Y Code"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "HELP" TO {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSENV.Fin_Beg_MM
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSENV.Fin_Beg_MM MAIN-WIN
ON LEAVE OF SYSENV.Fin_Beg_MM IN FRAME MAIN-FRAME /* Begin Month */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} < 1 OR {&SELF-NAME} > 12 THEN DO:
      MESSAGE "Invalid Month!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
   RUN Set_Months(Fin_Beg_MM).  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSENV.Fiscal_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSENV.Fiscal_Year MAIN-WIN
ON LEAVE OF SYSENV.Fiscal_Year IN FRAME MAIN-FRAME /* Current Fiscal Year */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} < (YEAR(TODAY) - 1) OR {&SELF-NAME} > YEAR(TODAY) THEN DO:
      MESSAGE "Invalid Fiscal Year!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSENV.Retain_Years
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSENV.Retain_Years MAIN-WIN
ON LEAVE OF SYSENV.Retain_Years IN FRAME MAIN-FRAME /* #Years to retain */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} < 3 THEN DO:
      MESSAGE "Minimum #Years is 2"
         VIEW-AS ALERT-BOX ERROR.
      RETURN NO-APPLY.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME SYSENV.USD_Cur
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSENV.USD_Cur MAIN-WIN
ON HELP OF SYSENV.USD_Cur IN FRAME MAIN-FRAME /* USD C/Y Code */
DO:
   {incl/fldhelp.i "help\cur_code.w (True, INPUT-OUTPUT LC_RETURN)"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL SYSENV.USD_Cur MAIN-WIN
ON LEAVE OF SYSENV.USD_Cur IN FRAME MAIN-FRAME /* USD C/Y Code */
DO:
   ASSIGN {&SELF-NAME}.
   FIND CURRENCY WHERE CURRENCY.Cur_Code = {&SELF-NAME} NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CURRENCY THEN DO:
      MESSAGE "Invalid C/Y Code"
         VIEW-AS ALERT-BOX ERROR.
      APPLY "HELP" TO {&SELF-NAME}.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

{incl\BtnHelp.i}                /* Button Help with RIGHT-MOUSE */

/* The CLOSE event can be used from inside or outside the procedure to
   terminate it.                                                        */

ON CLOSE OF THIS-PROCEDURE 
DO:
   &IF DEFINED(UIB_is_Running) EQ 0 &THEN
       RUN lib\Destroy.p(LH_MENU-ITEM).     /* Menu Item Handle             */
   &ENDIF 
   RUN disable_UI.
END.

/* These events will close the window and terminate the procedure.      */
/* (NOTE: this will override any user-defined triggers previously       */
/*  defined on the window.)                                             */
/*
ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  APPLY "CLOSE" TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.

ON ENDKEY, END-ERROR OF {&WINDOW-NAME} ANYWHERE DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.
*/

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   RUN lib\Security.p ("SYSENV", "Update", "Update System Environment", 
                            OUTPUT LC_Update).
   
   RUN enable_UI.
   RUN Set_Months(SYSENV.Fin_Beg_MM).
   LL_OK = True.
   IF SUBSTR(lc_Update,1,1) = "0" THEN
      LL_OK = False.
   ELSE DO:
      IF ENTRY(2,lc_Update) <> "" THEN DO:
         IF NOT GL_DEVELOP THEN DO:
           LL_OK = False.
           RUN lib\GetPwd.p(ENTRY(2, lc_Update), OUTPUT LL_OK).
         END.
      END.
   END.
   IF NOT GL_Develop THEN DO:
      DISABLE ALL EXCEPT Btn_OK Btn_Help
         WITH FRAME MAIN-FRAME.
      HIDE {&LIST-3} IN FRAME MAIN-FRAME.
      UPDATE Btn_OK 
             Btn_Help
        WITH FRAME MAIN-FRAME.
   END.
   ELSE DO:
      UPDATE {&LIST-2}
             Btn_OK 
             Btn_Cancel
             Btn_Help
        WITH FRAME MAIN-FRAME.
   END.
   APPLY "CLOSE" TO THIS-PROCEDURE.        
END.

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

  {&OPEN-QUERY-MAIN-FRAME}
  GET FIRST MAIN-FRAME.
  DISPLAY LC_Periods 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE SYSENV THEN 
    DISPLAY SYSENV.Co_No SYSENV.Co_Name SYSENV.Co_Short SYSENV.Co_PIN 
          SYSENV.Liscence_No SYSENV.App_language SYSENV.Base_Cur SYSENV.USD_Cur 
          SYSENV.Budget_Cur SYSENV.Acc_Unit SYSENV.Retain_Years 
          SYSENV.Fin_Beg_MM SYSENV.Auto_GL_Create SYSENV.CRCField 
          SYSENV.Auto_Trf SYSENV.AgencyDB SYSENV.Post_Dated 
          SYSENV.Unbalanced_Doc SYSENV.Fiscal_Year SYSENV.Prev_Year_Closed 
          SYSENV.Co_Dir SYSENV.Stamp_Frq SYSENV.Stamps_Program 
          SYSENV.Stamps_Routine SYSENV.Tax_Frq SYSENV.Tax_Program 
          SYSENV.Tax_Routine SYSENV.LC_Fxd_Stp SYSENV.PrvYr_Periods 
          SYSENV.Current_Periods 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE SYSENV.Co_No SYSENV.Co_Name SYSENV.Co_Short SYSENV.Co_PIN 
         SYSENV.Liscence_No SYSENV.App_language SYSENV.USD_Cur 
         SYSENV.Budget_Cur SYSENV.Acc_Unit SYSENV.Retain_Years 
         SYSENV.Fin_Beg_MM SYSENV.Auto_GL_Create SYSENV.CRCField 
         SYSENV.Auto_Trf SYSENV.AgencyDB SYSENV.Post_Dated 
         SYSENV.Unbalanced_Doc Btn_Help SYSENV.Fiscal_Year 
         SYSENV.Prev_Year_Closed SYSENV.Co_Dir SYSENV.Stamp_Frq 
         SYSENV.Stamps_Program SYSENV.Stamps_Routine SYSENV.Tax_Frq 
         SYSENV.Tax_Program SYSENV.Tax_Routine SYSENV.LC_Fxd_Stp 
         SYSENV.PrvYr_Periods SYSENV.Current_Periods Btn_OK Btn_Cancel 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_Months MAIN-WIN 
PROCEDURE Set_Months :
/* -----------------------------------------------------------
     Purpose:  Set Months Labels based on 1st Month of Fin.year
  Parameters:  Fin. year starting months
  Notes:       
-------------------------------------------------------------*/
DEF INPUT PARAMETER pMonth AS INT NO-UNDO.
DEF VAR j                  AS INT NO-UNDO.
DO WITH WITH FRAME MAIN-FRAME:
   LC_Periods = "".
   DO i = 1 TO 12:
      ASSIGN j = IF ((i + pMonth - 1) < 13)
                    THEN pMonth + i - 1
                    ELSE pMonth + i - 1 - 12.
             LC_Periods = LC_Periods + " " + ENTRY(j,"Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec").
   END.
   LC_Periods = SUBSTR(LC_Periods,2).
   DISPLAY LC_Periods.
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


