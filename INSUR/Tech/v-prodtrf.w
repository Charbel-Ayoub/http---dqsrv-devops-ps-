&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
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
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES PRODTRF

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW PRODTRF.Product PRODTRF.Str_No ~
PRODTRF.ZValue PRODTRF.YValue PRODTRF.XValue[1] PRODTRF.XValue[2] ~
PRODTRF.XValue[3] PRODTRF.XValue[4] PRODTRF.XValue[5] PRODTRF.XValue[6] ~
PRODTRF.XValue[7] PRODTRF.XValue[8] PRODTRF.XValue[9] PRODTRF.XValue[10] ~
PRODTRF.XValue[11] PRODTRF.XValue[12] PRODTRF.XValue[13] PRODTRF.XValue[14] ~
PRODTRF.XValue[15] PRODTRF.XValue[16] PRODTRF.XValue[17] PRODTRF.XValue[18] ~
PRODTRF.XValue[19] PRODTRF.XValue[20] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW 
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH PRODTRF NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH PRODTRF NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW PRODTRF
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW PRODTRF


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Dump Btn_OK cProduct iStrNo MAIN-BRW 
&Scoped-Define DISPLAYED-OBJECTS cProduct iStrNo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Dump 
     LABEL "Dump..." 
     SIZE 11.2 BY 1.14.

DEFINE BUTTON Btn_OK 
     LABEL "Close" 
     SIZE 11.2 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE cProduct AS CHARACTER FORMAT "X(256)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 34.2 BY 1 NO-UNDO.

DEFINE VARIABLE iStrNo AS INTEGER FORMAT ">>,>>>,>>9":U INITIAL 0 
     LABEL "Serial no" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      PRODTRF SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW Dialog-Frame _STRUCTURED
  QUERY MAIN-BRW DISPLAY
      PRODTRF.Product FORMAT "X(20)":U COLUMN-BGCOLOR 14
      PRODTRF.Str_No COLUMN-LABEL "Strategy no" FORMAT ">>>>>>>>>9":U
            COLUMN-BGCOLOR 14
      PRODTRF.ZValue FORMAT "X(16)":U COLUMN-BGCOLOR 14
      PRODTRF.YValue FORMAT "X(16)":U COLUMN-BGCOLOR 14
      PRODTRF.XValue[1] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[2] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[3] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[4] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[5] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[6] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[7] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[8] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[9] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[10] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[11] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[12] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[13] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[14] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[15] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[16] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[17] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[18] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[19] FORMAT ">>>,>>>,>>9.99":U
      PRODTRF.XValue[20] FORMAT ">>>,>>>,>>9.99":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 175.6 BY 25.29
         BGCOLOR 15 FGCOLOR 1 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     Bn_Dump AT ROW 1.24 COL 131
     Btn_OK AT ROW 1.24 COL 165.4
     cProduct AT ROW 1.38 COL 9 COLON-ALIGNED DEBLANK 
     iStrNo AT ROW 1.38 COL 63 COLON-ALIGNED AUTO-RETURN 
     MAIN-BRW AT ROW 2.52 COL 1.4
     SPACE(1.19) SKIP(0.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "ProtTrf".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
   EXP-POSITION                                                         */
/* BROWSE-TAB MAIN-BRW iStrNo Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:ROW              = 1
       FRAME Dialog-Frame:COLUMN           = 1
       FRAME Dialog-Frame:HIDDEN           = TRUE.

ASSIGN 
       MAIN-BRW:NUM-LOCKED-COLUMNS IN FRAME Dialog-Frame     = 4.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.PRODTRF"
     _FldNameList[1]   > ims.PRODTRF.Product
"PRODTRF.Product" ? "X(20)" "character" 14 ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.PRODTRF.Str_No
"PRODTRF.Str_No" "Strategy no" ">>>>>>>>>9" "integer" 14 ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[3]   > ims.PRODTRF.ZValue
"PRODTRF.ZValue" ? "X(16)" "character" 14 ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[4]   > ims.PRODTRF.YValue
"PRODTRF.YValue" ? "X(16)" "character" 14 ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[5]   > ims.PRODTRF.XValue[1]
"PRODTRF.XValue[1]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[6]   > ims.PRODTRF.XValue[2]
"PRODTRF.XValue[2]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[7]   > ims.PRODTRF.XValue[3]
"PRODTRF.XValue[3]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[8]   > ims.PRODTRF.XValue[4]
"PRODTRF.XValue[4]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[9]   > ims.PRODTRF.XValue[5]
"PRODTRF.XValue[5]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[10]   > ims.PRODTRF.XValue[6]
"PRODTRF.XValue[6]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[11]   > ims.PRODTRF.XValue[7]
"PRODTRF.XValue[7]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[12]   > ims.PRODTRF.XValue[8]
"PRODTRF.XValue[8]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[13]   > ims.PRODTRF.XValue[9]
"PRODTRF.XValue[9]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[14]   > ims.PRODTRF.XValue[10]
"PRODTRF.XValue[10]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[15]   > ims.PRODTRF.XValue[11]
"PRODTRF.XValue[11]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[16]   > ims.PRODTRF.XValue[12]
"PRODTRF.XValue[12]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[17]   > ims.PRODTRF.XValue[13]
"PRODTRF.XValue[13]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[18]   > ims.PRODTRF.XValue[14]
"PRODTRF.XValue[14]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[19]   > ims.PRODTRF.XValue[15]
"PRODTRF.XValue[15]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[20]   > ims.PRODTRF.XValue[16]
"PRODTRF.XValue[16]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[21]   > ims.PRODTRF.XValue[17]
"PRODTRF.XValue[17]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[22]   > ims.PRODTRF.XValue[18]
"PRODTRF.XValue[18]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[23]   > ims.PRODTRF.XValue[19]
"PRODTRF.XValue[19]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[24]   > ims.PRODTRF.XValue[20]
"PRODTRF.XValue[20]" ? ">>>,>>>,>>9.99" "decimal" ? ? ? ? ? ? no ? no no ? yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* ProtTrf */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Dump
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Dump Dialog-Frame
ON CHOOSE OF Bn_Dump IN FRAME Dialog-Frame /* Dump... */
DO:
   RUN DumpData.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME cProduct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL cProduct Dialog-Frame
ON LEAVE OF cProduct IN FRAME Dialog-Frame /* Product */
DO:
   assign {&self-name}.
   run openquery.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME iStrNo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL iStrNo Dialog-Frame
ON LEAVE OF iStrNo IN FRAME Dialog-Frame /* Serial no */
DO:
   assign {&self-name}.
   run openquery. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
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
   WAIT-FOR CHOOSE OF Btn_OK.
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DumpData Dialog-Frame 
PROCEDURE DumpData :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   OUTPUT TO "c:\ims\V-Prodtrf.txt".
   GET FIRST MAIN-BRW.
   DO WHILE AVAILABLE PRODTRF:
      EXPORT PRODTRF.
      GET NEXT MAIN-BRW.
   END.
   OUTPUT CLOSE.
END.
RETURN "".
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
  DISPLAY cProduct iStrNo 
      WITH FRAME Dialog-Frame.
  ENABLE Bn_Dump Btn_OK cProduct iStrNo MAIN-BRW 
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
------------------------------------------------------------------------------*/
do with frame Dialog-Frame:
   assign cProduct
          iStrNo.
   if cProduct = "" then do:
      OPEN QUERY MAIN-BRW
             FOR EACH PRODTRF NO-LOCK.
   end.
   else do:
      IF SUBSTR(cProduct,1,1) = "_" THEN DO:
         
      END.
      if iStrNo = 0 THEN DO:
         OPEN QUERY MAIN-BRW
                FOR EACH PRODTRF WHERE PRODTRF.Product BEGINS cProduct NO-LOCK.
      end.
      else do:
         OPEN QUERY MAIN-BRW
                FOR EACH PRODTRF WHERE PRODTRF.Product BEGINS cProduct 
                                    AND PRODTRF.Str_No  = iStrNo NO-LOCK.
      end.
   end.
   APPLY "ENTRY" TO MAIN-BRW.
end.
return "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

