&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-GRPMBSI FOR GRPMBSI.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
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




{incl\sysvar.i}

/* ***************************  Definitions  ************************** */
DEF VAR LN_BnfPrem AS DECIMAL NO-UNDO.


/* Parameters Definitions ---                                           */


&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAM PI_Pol_Serno AS INTEGER NO-UNDO.

&ELSE
    DEF VAR PI_Pol_Serno AS INTEGER INIT 140087 NO-UNDO.

{incl\UIBisRUN.i}
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME Cover_BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES GRPMBSI COVERAGE MSMADEP PERSONS

/* Definitions for BROWSE Cover_BRW                                     */
&Scoped-define FIELDS-IN-QUERY-Cover_BRW GRPMBSI.GCV_BnfID ~
COVERAGE.Eng_Desc GRPMBSI.BnfSI GRPMBSI.BnfPrem GRPMBSI.BnfTax ~
GRPMBSI.BnfStamps GRPMBSI.BnfCharges GRPMBSI.BnfGrossPrem 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Cover_BRW 
&Scoped-define QUERY-STRING-Cover_BRW FOR EACH GRPMBSI NO-LOCK, ~
      EACH COVERAGE WHERE COVERAGE.Cover =  GRPMBSI.GCV_BnfID NO-LOCK
&Scoped-define OPEN-QUERY-Cover_BRW OPEN QUERY Cover_BRW FOR EACH GRPMBSI NO-LOCK, ~
      EACH COVERAGE WHERE COVERAGE.Cover =  GRPMBSI.GCV_BnfID NO-LOCK.
&Scoped-define TABLES-IN-QUERY-Cover_BRW GRPMBSI COVERAGE
&Scoped-define FIRST-TABLE-IN-QUERY-Cover_BRW GRPMBSI
&Scoped-define SECOND-TABLE-IN-QUERY-Cover_BRW COVERAGE


/* Definitions for BROWSE Dep_BRW                                       */
&Scoped-define FIELDS-IN-QUERY-Dep_BRW MSMADEP.PIN MSMADEP.Dep_no ~
Trim(PERSONS.FirstName) + " " + Trim(PERSONS.Father) + " " + Trim(PERSONS.Family) ~
MSMADEP.Age MSMADEP.Gender MSMADEP.Cancelled MSMADEP.StatusDate ~
MSMADEP.EntryDate LN_BnfPrem 
&Scoped-define ENABLED-FIELDS-IN-QUERY-Dep_BRW 
&Scoped-define QUERY-STRING-Dep_BRW FOR EACH MSMADEP NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = MSMADEP.PIN NO-LOCK
&Scoped-define OPEN-QUERY-Dep_BRW OPEN QUERY Dep_BRW FOR EACH MSMADEP NO-LOCK, ~
      EACH PERSONS WHERE PERSONS.PIN = MSMADEP.PIN NO-LOCK.
&Scoped-define TABLES-IN-QUERY-Dep_BRW MSMADEP PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-Dep_BRW MSMADEP
&Scoped-define SECOND-TABLE-IN-QUERY-Dep_BRW PERSONS


/* Definitions for DIALOG-BOX Dialog-Frame                              */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Dep_BRW Cover_BRW Btn_CLose 
&Scoped-Define DISPLAYED-OBJECTS cF_PolCur Fd_Inception FC_Policy_no ~
Fd_Expiry Fc_Holder 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_CLose 
     IMAGE-UP FILE "icons/close_u.bmp":U
     IMAGE-DOWN FILE "icons/close_d.bmp":U
     IMAGE-INSENSITIVE FILE "icons/close_h.bmp":U
     LABEL "Cancel" 
     SIZE 5.6 BY 1.24
     BGCOLOR 8 .

DEFINE VARIABLE cF_PolCur AS CHARACTER FORMAT " X(10)":U 
     LABEL "Currency" 
     VIEW-AS FILL-IN 
     SIZE 7.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE Fc_Holder AS CHARACTER FORMAT " X(256)":U 
     LABEL "Holder Name" 
     VIEW-AS FILL-IN 
     SIZE 76.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE FC_Policy_no AS CHARACTER FORMAT " X(15)":U 
     LABEL "Policy No" 
     VIEW-AS FILL-IN 
     SIZE 19.6 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE Fd_Expiry AS DATE FORMAT "99/99/9999":U 
     LABEL "Expiry" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 12 FONT 8 NO-UNDO.

DEFINE VARIABLE Fd_Inception AS DATE FORMAT "99/99/9999":U 
     LABEL "Inception" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE RECTANGLE RECT-92
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 135.4 BY 2.76.

DEFINE RECTANGLE RECT-93
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 7.2 BY 1.62.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY Cover_BRW FOR 
      GRPMBSI, 
      COVERAGE SCROLLING.

DEFINE QUERY Dep_BRW FOR 
      MSMADEP, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE Cover_BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Cover_BRW Dialog-Frame _STRUCTURED
  QUERY Cover_BRW NO-LOCK DISPLAY
      GRPMBSI.GCV_BnfID COLUMN-LABEL "Cover" FORMAT "X(6)":U WIDTH 12
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      COVERAGE.Eng_Desc COLUMN-LABEL "Cover Description" FORMAT "X(100)":U
            WIDTH 34 COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      GRPMBSI.BnfSI COLUMN-LABEL "Sum Insured" FORMAT ">>>,>>>,>>9":U
            WIDTH 13 COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 15 LABEL-BGCOLOR 12
      GRPMBSI.BnfPrem FORMAT "->>>,>>>,>>9.99<":U WIDTH 13 COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      GRPMBSI.BnfTax FORMAT "->>>,>>>,>>9.99<":U WIDTH 13 COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 3
      GRPMBSI.BnfStamps FORMAT "->>>,>>>,>>9.99<":U WIDTH 13 COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 1
      GRPMBSI.BnfCharges FORMAT "->>>,>>>,>>9.99<":U WIDTH 13 COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 15 LABEL-BGCOLOR 9
      GRPMBSI.BnfGrossPrem COLUMN-LABEL "Gross Prem" FORMAT "->>>,>>>,>>9.99<":U
            WIDTH 13 COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 12 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 135.6 BY 5.81
         BGCOLOR 15 FGCOLOR 1  EXPANDABLE.

DEFINE BROWSE Dep_BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS Dep_BRW Dialog-Frame _STRUCTURED
  QUERY Dep_BRW NO-LOCK DISPLAY
      MSMADEP.PIN COLUMN-LABEL "PIN" FORMAT ">>>>>>>9":U WIDTH 12
            COLUMN-FGCOLOR 9 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      MSMADEP.Dep_no COLUMN-LABEL "Dep No." FORMAT ">>":U WIDTH 8.4
            COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      Trim(PERSONS.FirstName) + " " + Trim(PERSONS.Father) + " " + Trim(PERSONS.Family) COLUMN-LABEL "Full Name" FORMAT "X(40)":U
            WIDTH 45 COLUMN-FGCOLOR 9 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      MSMADEP.Age FORMAT ">>9":U WIDTH 4 COLUMN-FGCOLOR 9 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      MSMADEP.Gender FORMAT "X(1)":U COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      MSMADEP.Cancelled FORMAT "yes/no":U WIDTH 10 COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      MSMADEP.StatusDate COLUMN-LABEL "Effective" FORMAT "99/99/9999":U
            WIDTH 13 COLUMN-FGCOLOR 9 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      MSMADEP.EntryDate FORMAT "99/99/9999":U WIDTH 13 COLUMN-FGCOLOR 9
            LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
      LN_BnfPrem COLUMN-LABEL "Total Net" FORMAT "->>>,>>>,>>9.99<":U
            WIDTH 12.4 COLUMN-FGCOLOR 9 COLUMN-BGCOLOR 15 LABEL-FGCOLOR 1 LABEL-BGCOLOR 15
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 135.6 BY 6.57
         BGCOLOR 15 FGCOLOR 1  EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     Dep_BRW AT ROW 4.52 COL 1.4
     Cover_BRW AT ROW 11.48 COL 1.4
     Btn_CLose AT ROW 1.57 COL 130.4
     cF_PolCur AT ROW 1.71 COL 82.8 COLON-ALIGNED
     Fd_Inception AT ROW 1.71 COL 108.8 COLON-ALIGNED
     FC_Policy_no AT ROW 1.81 COL 14 COLON-ALIGNED
     Fd_Expiry AT ROW 2.81 COL 108.8 COLON-ALIGNED
     Fc_Holder AT ROW 2.91 COL 14 COLON-ALIGNED
     RECT-92 AT ROW 1.38 COL 1.4
     RECT-93 AT ROW 1.38 COL 129.6
     SPACE(0.19) SKIP(14.47)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Covers Premium".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-GRPMBSI B "?" ? ims GRPMBSI
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
   Custom                                                               */
/* BROWSE-TAB Dep_BRW 1 Dialog-Frame */
/* BROWSE-TAB Cover_BRW Dep_BRW Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN cF_PolCur IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Fc_Holder IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN FC_Policy_no IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Fd_Expiry IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Fd_Inception IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-92 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-93 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Cover_BRW
/* Query rebuild information for BROWSE Cover_BRW
     _TblList          = "ims.GRPMBSI,ims.COVERAGE WHERE ims.GRPMBSI ... ..."
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "COVERAGE.Cover =  GRPMBSI.GCV_BnfID"
     _FldNameList[1]   > ims.GRPMBSI.GCV_BnfID
"GRPMBSI.GCV_BnfID" "Cover" "X(6)" "character" 15 9 ? 15 1 ? no ? no no "12" yes no no "U" "" ""
     _FldNameList[2]   > ims.COVERAGE.Eng_Desc
"COVERAGE.Eng_Desc" "Cover Description" ? "character" 15 9 ? 15 1 ? no ? no no "34" yes no no "U" "" ""
     _FldNameList[3]   > ims.GRPMBSI.BnfSI
"GRPMBSI.BnfSI" "Sum Insured" ? "decimal" 15 9 ? 12 15 ? no ? no no "13" yes no no "U" "" ""
     _FldNameList[4]   > ims.GRPMBSI.BnfPrem
"GRPMBSI.BnfPrem" ? ? "decimal" 15 9 ? 15 1 ? no ? no no "13" yes no no "U" "" ""
     _FldNameList[5]   > ims.GRPMBSI.BnfTax
"GRPMBSI.BnfTax" ? ? "decimal" 15 9 ? 3 15 ? no ? no no "13" yes no no "U" "" ""
     _FldNameList[6]   > ims.GRPMBSI.BnfStamps
"GRPMBSI.BnfStamps" ? ? "decimal" 15 9 ? 1 15 ? no ? no no "13" yes no no "U" "" ""
     _FldNameList[7]   > ims.GRPMBSI.BnfCharges
"GRPMBSI.BnfCharges" ? ? "decimal" 15 9 ? 9 15 ? no ? no no "13" yes no no "U" "" ""
     _FldNameList[8]   > ims.GRPMBSI.BnfGrossPrem
"GRPMBSI.BnfGrossPrem" "Gross Prem" ? "decimal" 15 9 ? 15 12 ? no ? no no "13" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE Cover_BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE Dep_BRW
/* Query rebuild information for BROWSE Dep_BRW
     _TblList          = "ims.MSMADEP,ims.PERSONS WHERE ims.MSMADEP ..."
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "PERSONS.PIN = MSMADEP.PIN"
     _FldNameList[1]   > ims.MSMADEP.PIN
"MSMADEP.PIN" "PIN" ? "integer" ? 9 ? 15 1 ? no ? no no "12" yes no no "U" "" ""
     _FldNameList[2]   > ims.MSMADEP.Dep_no
"MSMADEP.Dep_no" "Dep No." ? "integer" 15 9 ? 15 1 ? no ? no no "8.4" yes no no "U" "" ""
     _FldNameList[3]   > "_<CALC>"
"Trim(PERSONS.FirstName) + "" "" + Trim(PERSONS.Father) + "" "" + Trim(PERSONS.Family)" "Full Name" "X(40)" ? ? 9 ? 15 1 ? no ? no no "45" yes no no "U" "" ""
     _FldNameList[4]   > ims.MSMADEP.Age
"MSMADEP.Age" ? ">>9" "integer" ? 9 ? 15 1 ? no ? no no "4" yes no no "U" "" ""
     _FldNameList[5]   > ims.MSMADEP.Gender
"MSMADEP.Gender" ? ? "character" 15 9 ? 15 1 ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.MSMADEP.Cancelled
"MSMADEP.Cancelled" ? ? "logical" 15 9 ? 15 1 ? no ? no no "10" yes no no "U" "" ""
     _FldNameList[7]   > ims.MSMADEP.StatusDate
"MSMADEP.StatusDate" "Effective" ? "date" ? 9 ? 15 1 ? no ? no no "13" yes no no "U" "" ""
     _FldNameList[8]   > ims.MSMADEP.EntryDate
"MSMADEP.EntryDate" ? ? "date" ? 9 ? 15 1 ? no ? no no "13" yes no no "U" "" ""
     _FldNameList[9]   > "_<CALC>"
"LN_BnfPrem" "Total Net" "->>>,>>>,>>9.99<" ? 15 9 ? 15 1 ? no ? no no "12.4" yes no no "U" "" ""
     _Query            is NOT OPENED
*/  /* BROWSE Dep_BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Covers Premium */
DO:
/*   APPLY "END-ERROR":U TO SELF. */
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Dep_BRW
&Scoped-define SELF-NAME Dep_BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dep_BRW Dialog-Frame
ON ROW-DISPLAY OF Dep_BRW IN FRAME Dialog-Frame
DO:
    LN_BnfPrem = 0.
    FOR EACH B-GRPMBSI WHERE B-GRPMBSI.Grp_SerNo = MSMADEP.Policy_No
                         AND B-GRPMBSI.Pin       = MSMADEP.Pin     NO-LOCK:
        LN_BnfPrem = LN_BnfPrem + B-GRPMBSI.BnfPrem.
    END.

    IF MSMADEP.CANCELLED = TRUE THEN DO:            
        MSMADEP.CANCELLED:FGCOLOR IN BROWSE Dep_BRW = 15.                                              
        MSMADEP.CANCELLED:BGCOLOR IN BROWSE Dep_BRW = 12. 
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dep_BRW Dialog-Frame
ON VALUE-CHANGED OF Dep_BRW IN FRAME Dialog-Frame
DO:
  RUN OVC-Cov-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME Cover_BRW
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


  RUN SetFrame.
  IF RETURN-VALUE <> "" THEN DO:
    UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
  END.

  RUN enable_UI.

  WAIT-FOR CHOOSE OF Btn_Close IN FRAME {&FRAME-NAME}.
  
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
  DISPLAY cF_PolCur Fd_Inception FC_Policy_no Fd_Expiry Fc_Holder 
      WITH FRAME Dialog-Frame.
  ENABLE Dep_BRW Cover_BRW Btn_CLose 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenQuery Dialog-Frame 
PROCEDURE OpenQuery :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:

    OPEN QUERY Dep_BRW
        FOR EACH MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                           AND MSMADEP.Policy_No = POLCOM.Pol_Serno NO-LOCK,
            EACH PERSONS WHERE PERSONS.Pin       = MSMADEP.Pin     NO-LOCK.
        
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-COV-BRW Dialog-Frame 
PROCEDURE OVC-COV-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
    OPEN QUERY Cover_BRW
        FOR EACH GRPMBSI  WHERE GRPMBSI.Grp_SerNo = PI_Pol_Serno
                            AND GRPMBSI.PIN       = MSMADEP.Pin NO-LOCK,
            EACH COVERAGE WHERE COVERAGE.Cover    =  GRPMBSI.GCV_BnfID NO-LOCK.       
    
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
DO WITH FRAME Dialog-Frame:
    FIND POLCOM WHERE POLCOM.Pol_Serno = PI_Pol_Serno NO-LOCK NO-ERROR.
    IF NOT AVAIL POLCOM THEN DO:
        RETURN "No Plocom".
    END.
    FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAIL CURRENCY THEN DO:
        RETURN "No Currency".
    END.
    ASSIGN
        FC_Policy_no = POLCOM.Product + "/" + String(POLCOM.Policy_No)
        Fd_Expiry    = POLCOM.Expiry
        Fd_Inception = POLCOM.Inception
        CF_PolCur    = CURRENCY.Cur_Short.
    FIND PERSONS WHERE PERSONS.Pin = POLCOM.Pin NO-LOCK NO-ERROR.
    IF NOT AVAIL PERSONS THEN DO:
        RETURN "No Policy Holder".
    END.
    Fc_Holder = Trim(PERSONS.FirstName) + " " + Trim(PERSONS.Father) + " " + Trim(PERSONS.Family).

    RUN OpenQuery.
    APPLY "Value-Changed" TO Dep_BRW.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

