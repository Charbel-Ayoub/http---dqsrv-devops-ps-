&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Dlg 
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

{incl\sysvar.i}

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

{incl\ExcelDef.i}
def var i as int no-undo.
def var li_work as int no-undo.
def var lc_work as char no-undo.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Dlg

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_Print Btn_Cancel 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print AUTO-GO 
     LABEL "Print" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Dlg
     Btn_Print AT ROW 3.38 COL 60
     Btn_Cancel AT ROW 4.62 COL 60
     SPACE(2.59) SKIP(0.71)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "<insert dialog title>"
         DEFAULT-BUTTON Btn_Print CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Dlg
                                                                        */
ASSIGN 
       FRAME Main-Dlg:SCROLLABLE       = FALSE
       FRAME Main-Dlg:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Dlg
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Dlg Main-Dlg
ON WINDOW-CLOSE OF FRAME Main-Dlg /* <insert dialog title> */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Print
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Print Main-Dlg
ON CHOOSE OF Btn_Print IN FRAME Main-Dlg /* Print */
DO:
   RUN Generate.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Dlg 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   ASSIGN GC_CoName = "SNA"
          GC_UserID = "Nabil".
   RUN enable_UI.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

{incl\ExclProc.i}

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Dlg _DEFAULT-DISABLE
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
  HIDE FRAME Main-Dlg.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Dlg _DEFAULT-ENABLE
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
  ENABLE Btn_Print Btn_Cancel 
      WITH FRAME Main-Dlg.
  VIEW FRAME Main-Dlg.
  {&OPEN-BROWSERS-IN-QUERY-Main-Dlg}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Generate Main-Dlg 
PROCEDURE Generate :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LI_NBR AS INT NO-UNDO.
DEF VAR LC_FileName AS CHAR NO-UNDO.
ASSIGN LC_FileName = GC_Dir + "Agentsh.txt".
       
OUTPUT STREAM DataStream TO VALUE(LC_FileName).
EXPORT STREAM DataStream DELIMITER ","
       GC_CoName
       GC_UserID
       STRING(TODAY,"99/99/9999")
       STRING(Time, "HH:MM").
ASSIGN cSheetsList = LC_FileName
       cDestSheetCol = ""
       cXLSNRec      = "1".
/* Close Stream */
OUTPUT STREAM DataStream CLOSE.
ASSIGN LC_FileName   = GC_Dir + "Agents.TXT"
       LI_Nbr = 0
       cSheetsList   = cSheetsList + "," + LC_FileName
       cDestSheetCol = cDestSheetCol + ",".

OUTPUT STREAM DataStream TO VALUE(LC_FileName).
/* Betty*/
DEFINE BUFFER agt-buffer      FOR AGENTS.
DEFINE BUFFER per-buffer      FOR PERSONS.

DEFINE VARIABLE   lc_agtarea  AS character.
DEFINE VARIABLE   lc_agttype  AS character.
DEFINE VARIABLE   lc_string   AS character.
DEFINE VARIABLE   lc_string1  AS character.
DEFINE VARIABLE   lc_recruted AS character.


DO WITH FRAME Main-Dlg:
   lc_agtarea = "".
   lc_agttype = "". 
   ASSIGN LI_Nbr = 0.
   FOR EACH AGENTS,
       EACH PERSONS where PERSONS.pin = AGENTS.pin 
            no-lock BY AGENTS.agt_area BY AGENTS.agt_type :
        IF lc_agtarea <> AGENTS.agt_area then do:
           FIND FIRST CODES where CODES.Code  = AGENTS.agt_area AND 
                                  CODES.Tbl_Name = "Agent Area" No-error.  
           IF AVAILABLE CODES THEN DO:
            EXPORT STREAM DataStream DELIMITER ","
                CODES.Eng_Full  ""  "" "" "" "".
            lc_agtarea = AGENTS.agt_area.
            LI_Nbr = LI_Nbr + 1.                           
           END.
           FIND FIRST CODES where CODES.Code  = AGENTS.agt_type AND 
                                  CODES.Tbl_Name = "Agent Type" No-error.                             
           IF AVAILABLE CODES THEN DO :
            EXPORT STREAM DataStream DELIMITER ","
                   "" CODES.Eng_Full  "" "" "" "". 
            lc_agttype = AGENTS.agt_type.           
            LI_Nbr = LI_Nbr + 1.                           
            lc_string1 = "".
            lc_recruted = AGENTS.Recruit_Agt.
           END. 
           FIND First AGT-buffer  where agt-buffer.Agt_Code  = lc_recruted . 
            IF AVAILABLE agt-buffer then do :                
              FIND FIRST PER-BUFFER OF AGT-BUFFER.
              IF AVAILABLE per-buffer then do :
                 lc_string1 = per-buffer.Firstname + " " +  per-buffer.family.
              END.  
            END.  
            EXPORT STREAM DataStream DELIMITER ","
                     "" ""
                     AGENTS.Agt_Code
                     lc_string
                     AGENTS.in_Date 
                     lc_string1.
            LI_Nbr = LI_Nbr + 1.        
        END.
        ELSE DO : 
            IF lc_agttype <> AGENTS.agt_type THEN DO : 
            FIND FIRST CODES where CODES.Code  = AGENTS.agt_type AND 
                                   CODES.Tbl_Name = "Agent Type" No-error.
            IF AVAILABLE CODES THEN DO :                         
              EXPORT STREAM DataStream DELIMITER ","
                   "" CODES.Eng_Full "" "" "" "". 
                LI_Nbr = LI_Nbr + 1.                
           
                lc_agttype = AGENTS.agt_type.
                lc_string = "".
                lc_string = PERSONS.Firstname + " " +  PERSONS.family .
            END.    
            lc_recruted = AGENTS.Recruit_Agt.
            lc_string1 = "".
            FIND First AGT-buffer  where agt-buffer.Agt_Code  = lc_recruted .
            IF AVAILABLE agt-buffer then do :
               FIND FIRST PER-BUFFER OF AGT-BUFFER.            
               IF AVAILABLE per-buffer then do :
                 lc_string1 = per-buffer.Firstname + " " +  per-buffer.family.                   .
               END.  
            END.     
            EXPORT STREAM DataStream DELIMITER ","
                        "" ""
                        AGENTS.Agt_Code
                        lc_string
                        AGENTS.in_Date 
                        LC_STRING1.
            END.                  
            ELSE DO :
                 lc_string = "".
                 lc_recruted = AGENTS.Recruit_Agt.
                 lc_string = PERSONS.Firstname + " " +  PERSONS.family .
                 lc_string1 = "".
                 FIND First AGT-buffer  where agt-buffer.Agt_Code  = lc_recruted .                 
                 IF AVAILABLE agt-buffer then do :
                    FIND FIRST PER-BUFFER OF AGT-BUFFER.
                    IF AVAILABLE per-buffer then do : 
                       lc_string1 = per-buffer.Firstname + " " +  per-buffer.family.             
                    END. 
                 END.    
                 EXPORT STREAM DataStream DELIMITER ","
                        "" ""
                        AGENTS.PIN
                        lc_string
                        AGENTS.in_Date 
                        lc_string1.
                 LI_Nbr = LI_Nbr + 1.  
         END.            
        END.
   END.
END.
/*Betty */
OUTPUT STREAM DataStream CLOSE.
ASSIGN cXLSNRec = cXLSNRec + "," + TRIM(STRING(li_nbr,">>>>>>>>9"))
       cOrgXLS  = "acc\excel\Agents.XLS"
       cXLSFile = GC_Dir + "Agents.XLS"
       cXLSCaption = "Printing Agents list"
       iXLSSetupSheet = 3
       iHideSheetsFrom = 2
       lXLSDelFiles = no
       hXLSParentHndl = FRAME Main-Dlg:handle.
       
RUN CreateExcel.

RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


