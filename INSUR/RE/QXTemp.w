&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
  File: 
  Description: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
&SCOPED-DEFINE COL-BGCOLOR     14
/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

DEF VAR i      AS INT    NO-UNDO.

DEF TEMP-TABLE QXTEMP NO-UNDO LIKE QXTEMP.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME QX-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES QXTEMP

/* Definitions for BROWSE QX-BRW                                        */
&Scoped-define FIELDS-IN-QUERY-QX-BRW QXTEMP.QxAge QXTEMP.R[1] QXTEMP.R[2] ~
QXTEMP.R[3] QXTEMP.R[4] QXTEMP.R[5] QXTEMP.R[6] QXTEMP.R[7] QXTEMP.R[8] ~
QXTEMP.R[9] QXTEMP.R[10] QXTEMP.R[11] QXTEMP.R[12] QXTEMP.R[13] ~
QXTEMP.R[14] QXTEMP.R[15] QXTEMP.R[16] QXTEMP.R[17] QXTEMP.R[18] ~
QXTEMP.R[19] QXTEMP.R[20] QXTEMP.R[21] QXTEMP.R[22] QXTEMP.R[23] ~
QXTEMP.R[24] QXTEMP.R[25] QXTEMP.R[26] QXTEMP.R[27] QXTEMP.R[28] ~
QXTEMP.R[29] QXTEMP.R[30] QXTEMP.R[31] QXTEMP.R[32] QXTEMP.R[33] ~
QXTEMP.R[34] QXTEMP.R[35] QXTEMP.R[36] QXTEMP.R[37] QXTEMP.R[38] ~
QXTEMP.R[39] QXTEMP.R[40] QXTEMP.R[41] QXTEMP.R[42] QXTEMP.R[43] ~
QXTEMP.R[44] QXTEMP.R[45] QXTEMP.R[46] QXTEMP.R[47] QXTEMP.R[48] ~
QXTEMP.R[49] QXTEMP.R[50] QXTEMP.R[51] QXTEMP.R[52] QXTEMP.R[53] ~
QXTEMP.R[54] QXTEMP.R[55] QXTEMP.R[56] QXTEMP.R[57] QXTEMP.R[58] ~
QXTEMP.R[59] QXTEMP.R[60] QXTEMP.R[61] QXTEMP.R[62] QXTEMP.R[63] ~
QXTEMP.R[64] QXTEMP.R[65] QXTEMP.R[66] QXTEMP.R[67] QXTEMP.R[68] ~
QXTEMP.R[69] QXTEMP.R[70] QXTEMP.R[71] QXTEMP.R[72] QXTEMP.R[73] ~
QXTEMP.R[74] QXTEMP.R[75] QXTEMP.R[76] QXTEMP.R[77] QXTEMP.R[78] ~
QXTEMP.R[79] QXTEMP.R[80] 
&Scoped-define ENABLED-FIELDS-IN-QUERY-QX-BRW QXTEMP.R[1] QXTEMP.R[2] ~
QXTEMP.R[3] QXTEMP.R[4] QXTEMP.R[5] QXTEMP.R[6] QXTEMP.R[7] QXTEMP.R[8] ~
QXTEMP.R[9] QXTEMP.R[10] QXTEMP.R[11] QXTEMP.R[12] QXTEMP.R[13] ~
QXTEMP.R[14] QXTEMP.R[15] QXTEMP.R[16] QXTEMP.R[17] QXTEMP.R[18] ~
QXTEMP.R[19] QXTEMP.R[20] QXTEMP.R[21] QXTEMP.R[22] QXTEMP.R[23] ~
QXTEMP.R[24] QXTEMP.R[25] QXTEMP.R[26] QXTEMP.R[27] QXTEMP.R[28] ~
QXTEMP.R[29] QXTEMP.R[30] QXTEMP.R[31] QXTEMP.R[32] QXTEMP.R[33] ~
QXTEMP.R[34] QXTEMP.R[35] QXTEMP.R[36] QXTEMP.R[37] QXTEMP.R[38] ~
QXTEMP.R[39] QXTEMP.R[40] QXTEMP.R[41] QXTEMP.R[42] QXTEMP.R[43] ~
QXTEMP.R[44] QXTEMP.R[45] QXTEMP.R[46] QXTEMP.R[47] QXTEMP.R[48] ~
QXTEMP.R[49] QXTEMP.R[50] QXTEMP.R[51] QXTEMP.R[52] QXTEMP.R[53] ~
QXTEMP.R[54] QXTEMP.R[55] QXTEMP.R[56] QXTEMP.R[57] QXTEMP.R[58] ~
QXTEMP.R[59] QXTEMP.R[60] QXTEMP.R[61] QXTEMP.R[62] QXTEMP.R[63] ~
QXTEMP.R[64] QXTEMP.R[65] QXTEMP.R[66] QXTEMP.R[67] QXTEMP.R[68] ~
QXTEMP.R[69] QXTEMP.R[70] QXTEMP.R[71] QXTEMP.R[72] QXTEMP.R[73] ~
QXTEMP.R[74] QXTEMP.R[75] QXTEMP.R[76] QXTEMP.R[77] QXTEMP.R[78] ~
QXTEMP.R[79] QXTEMP.R[80] 
&Scoped-define FIELD-PAIRS-IN-QUERY-QX-BRW~
 ~{&FP1}R[1] ~{&FP2}R[1] ~{&FP3}~
 ~{&FP1}R[2] ~{&FP2}R[2] ~{&FP3}~
 ~{&FP1}R[3] ~{&FP2}R[3] ~{&FP3}~
 ~{&FP1}R[4] ~{&FP2}R[4] ~{&FP3}~
 ~{&FP1}R[5] ~{&FP2}R[5] ~{&FP3}~
 ~{&FP1}R[6] ~{&FP2}R[6] ~{&FP3}~
 ~{&FP1}R[7] ~{&FP2}R[7] ~{&FP3}~
 ~{&FP1}R[8] ~{&FP2}R[8] ~{&FP3}~
 ~{&FP1}R[9] ~{&FP2}R[9] ~{&FP3}~
 ~{&FP1}R[10] ~{&FP2}R[10] ~{&FP3}~
 ~{&FP1}R[11] ~{&FP2}R[11] ~{&FP3}~
 ~{&FP1}R[12] ~{&FP2}R[12] ~{&FP3}~
 ~{&FP1}R[13] ~{&FP2}R[13] ~{&FP3}~
 ~{&FP1}R[14] ~{&FP2}R[14] ~{&FP3}~
 ~{&FP1}R[15] ~{&FP2}R[15] ~{&FP3}~
 ~{&FP1}R[16] ~{&FP2}R[16] ~{&FP3}~
 ~{&FP1}R[17] ~{&FP2}R[17] ~{&FP3}~
 ~{&FP1}R[18] ~{&FP2}R[18] ~{&FP3}~
 ~{&FP1}R[19] ~{&FP2}R[19] ~{&FP3}~
 ~{&FP1}R[20] ~{&FP2}R[20] ~{&FP3}~
 ~{&FP1}R[21] ~{&FP2}R[21] ~{&FP3}~
 ~{&FP1}R[22] ~{&FP2}R[22] ~{&FP3}~
 ~{&FP1}R[23] ~{&FP2}R[23] ~{&FP3}~
 ~{&FP1}R[24] ~{&FP2}R[24] ~{&FP3}~
 ~{&FP1}R[25] ~{&FP2}R[25] ~{&FP3}~
 ~{&FP1}R[26] ~{&FP2}R[26] ~{&FP3}~
 ~{&FP1}R[27] ~{&FP2}R[27] ~{&FP3}~
 ~{&FP1}R[28] ~{&FP2}R[28] ~{&FP3}~
 ~{&FP1}R[29] ~{&FP2}R[29] ~{&FP3}~
 ~{&FP1}R[30] ~{&FP2}R[30] ~{&FP3}~
 ~{&FP1}R[31] ~{&FP2}R[31] ~{&FP3}~
 ~{&FP1}R[32] ~{&FP2}R[32] ~{&FP3}~
 ~{&FP1}R[33] ~{&FP2}R[33] ~{&FP3}~
 ~{&FP1}R[34] ~{&FP2}R[34] ~{&FP3}~
 ~{&FP1}R[35] ~{&FP2}R[35] ~{&FP3}~
 ~{&FP1}R[36] ~{&FP2}R[36] ~{&FP3}~
 ~{&FP1}R[37] ~{&FP2}R[37] ~{&FP3}~
 ~{&FP1}R[38] ~{&FP2}R[38] ~{&FP3}~
 ~{&FP1}R[39] ~{&FP2}R[39] ~{&FP3}~
 ~{&FP1}R[40] ~{&FP2}R[40] ~{&FP3}~
 ~{&FP1}R[41] ~{&FP2}R[41] ~{&FP3}~
 ~{&FP1}R[42] ~{&FP2}R[42] ~{&FP3}~
 ~{&FP1}R[43] ~{&FP2}R[43] ~{&FP3}~
 ~{&FP1}R[44] ~{&FP2}R[44] ~{&FP3}~
 ~{&FP1}R[45] ~{&FP2}R[45] ~{&FP3}~
 ~{&FP1}R[46] ~{&FP2}R[46] ~{&FP3}~
 ~{&FP1}R[47] ~{&FP2}R[47] ~{&FP3}~
 ~{&FP1}R[48] ~{&FP2}R[48] ~{&FP3}~
 ~{&FP1}R[49] ~{&FP2}R[49] ~{&FP3}~
 ~{&FP1}R[50] ~{&FP2}R[50] ~{&FP3}~
 ~{&FP1}R[51] ~{&FP2}R[51] ~{&FP3}~
 ~{&FP1}R[52] ~{&FP2}R[52] ~{&FP3}~
 ~{&FP1}R[53] ~{&FP2}R[53] ~{&FP3}~
 ~{&FP1}R[54] ~{&FP2}R[54] ~{&FP3}~
 ~{&FP1}R[55] ~{&FP2}R[55] ~{&FP3}~
 ~{&FP1}R[56] ~{&FP2}R[56] ~{&FP3}~
 ~{&FP1}R[57] ~{&FP2}R[57] ~{&FP3}~
 ~{&FP1}R[58] ~{&FP2}R[58] ~{&FP3}~
 ~{&FP1}R[59] ~{&FP2}R[59] ~{&FP3}~
 ~{&FP1}R[60] ~{&FP2}R[60] ~{&FP3}~
 ~{&FP1}R[61] ~{&FP2}R[61] ~{&FP3}~
 ~{&FP1}R[62] ~{&FP2}R[62] ~{&FP3}~
 ~{&FP1}R[63] ~{&FP2}R[63] ~{&FP3}~
 ~{&FP1}R[64] ~{&FP2}R[64] ~{&FP3}~
 ~{&FP1}R[65] ~{&FP2}R[65] ~{&FP3}~
 ~{&FP1}R[66] ~{&FP2}R[66] ~{&FP3}~
 ~{&FP1}R[67] ~{&FP2}R[67] ~{&FP3}~
 ~{&FP1}R[68] ~{&FP2}R[68] ~{&FP3}~
 ~{&FP1}R[69] ~{&FP2}R[69] ~{&FP3}~
 ~{&FP1}R[70] ~{&FP2}R[70] ~{&FP3}~
 ~{&FP1}R[71] ~{&FP2}R[71] ~{&FP3}~
 ~{&FP1}R[72] ~{&FP2}R[72] ~{&FP3}~
 ~{&FP1}R[73] ~{&FP2}R[73] ~{&FP3}~
 ~{&FP1}R[74] ~{&FP2}R[74] ~{&FP3}~
 ~{&FP1}R[75] ~{&FP2}R[75] ~{&FP3}~
 ~{&FP1}R[76] ~{&FP2}R[76] ~{&FP3}~
 ~{&FP1}R[77] ~{&FP2}R[77] ~{&FP3}~
 ~{&FP1}R[78] ~{&FP2}R[78] ~{&FP3}~
 ~{&FP1}R[79] ~{&FP2}R[79] ~{&FP3}~
 ~{&FP1}R[80] ~{&FP2}R[80] ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-QX-BRW QXTEMP
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-QX-BRW QXTEMP
&Scoped-define OPEN-QUERY-QX-BRW OPEN QUERY QX-BRW FOR EACH QXTEMP NO-LOCK.
&Scoped-define TABLES-IN-QUERY-QX-BRW QXTEMP
&Scoped-define FIRST-TABLE-IN-QUERY-QX-BRW QXTEMP


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-QX-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS QX-BRW Btn_OK Btn_Cancel 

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

DEFINE BUTTON Btn_OK 
     LABEL "OK" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY QX-BRW FOR 
      QXTEMP SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE QX-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS QX-BRW MAIN-FRAME _STRUCTURED
  QUERY QX-BRW DISPLAY
      QXTEMP.QxAge
      QXTEMP.R[1]
      QXTEMP.R[2]
      QXTEMP.R[3]
      QXTEMP.R[4]
      QXTEMP.R[5]
      QXTEMP.R[6]
      QXTEMP.R[7]
      QXTEMP.R[8]
      QXTEMP.R[9]
      QXTEMP.R[10]
      QXTEMP.R[11]
      QXTEMP.R[12]
      QXTEMP.R[13]
      QXTEMP.R[14]
      QXTEMP.R[15]
      QXTEMP.R[16]
      QXTEMP.R[17]
      QXTEMP.R[18]
      QXTEMP.R[19]
      QXTEMP.R[20]
      QXTEMP.R[21]
      QXTEMP.R[22]
      QXTEMP.R[23]
      QXTEMP.R[24]
      QXTEMP.R[25]
      QXTEMP.R[26]
      QXTEMP.R[27]
      QXTEMP.R[28]
      QXTEMP.R[29]
      QXTEMP.R[30]
      QXTEMP.R[31]
      QXTEMP.R[32]
      QXTEMP.R[33]
      QXTEMP.R[34]
      QXTEMP.R[35]
      QXTEMP.R[36]
      QXTEMP.R[37]
      QXTEMP.R[38]
      QXTEMP.R[39]
      QXTEMP.R[40]
      QXTEMP.R[41]
      QXTEMP.R[42]
      QXTEMP.R[43]
      QXTEMP.R[44]
      QXTEMP.R[45]
      QXTEMP.R[46]
      QXTEMP.R[47]
      QXTEMP.R[48]
      QXTEMP.R[49]
      QXTEMP.R[50]
      QXTEMP.R[51]
      QXTEMP.R[52]
      QXTEMP.R[53]
      QXTEMP.R[54]
      QXTEMP.R[55]
      QXTEMP.R[56]
      QXTEMP.R[57]
      QXTEMP.R[58]
      QXTEMP.R[59]
      QXTEMP.R[60]
      QXTEMP.R[61]
      QXTEMP.R[62]
      QXTEMP.R[63]
      QXTEMP.R[64]
      QXTEMP.R[65]
      QXTEMP.R[66]
      QXTEMP.R[67]
      QXTEMP.R[68]
      QXTEMP.R[69]
      QXTEMP.R[70]
      QXTEMP.R[71]
      QXTEMP.R[72]
      QXTEMP.R[73]
      QXTEMP.R[74]
      QXTEMP.R[75]
      QXTEMP.R[76]
      QXTEMP.R[77]
      QXTEMP.R[78]
      QXTEMP.R[79]
      QXTEMP.R[80]
  ENABLE
      QXTEMP.R[1]
      QXTEMP.R[2]
      QXTEMP.R[3]
      QXTEMP.R[4]
      QXTEMP.R[5]
      QXTEMP.R[6]
      QXTEMP.R[7]
      QXTEMP.R[8]
      QXTEMP.R[9]
      QXTEMP.R[10]
      QXTEMP.R[11]
      QXTEMP.R[12]
      QXTEMP.R[13]
      QXTEMP.R[14]
      QXTEMP.R[15]
      QXTEMP.R[16]
      QXTEMP.R[17]
      QXTEMP.R[18]
      QXTEMP.R[19]
      QXTEMP.R[20]
      QXTEMP.R[21]
      QXTEMP.R[22]
      QXTEMP.R[23]
      QXTEMP.R[24]
      QXTEMP.R[25]
      QXTEMP.R[26]
      QXTEMP.R[27]
      QXTEMP.R[28]
      QXTEMP.R[29]
      QXTEMP.R[30]
      QXTEMP.R[31]
      QXTEMP.R[32]
      QXTEMP.R[33]
      QXTEMP.R[34]
      QXTEMP.R[35]
      QXTEMP.R[36]
      QXTEMP.R[37]
      QXTEMP.R[38]
      QXTEMP.R[39]
      QXTEMP.R[40]
      QXTEMP.R[41]
      QXTEMP.R[42]
      QXTEMP.R[43]
      QXTEMP.R[44]
      QXTEMP.R[45]
      QXTEMP.R[46]
      QXTEMP.R[47]
      QXTEMP.R[48]
      QXTEMP.R[49]
      QXTEMP.R[50]
      QXTEMP.R[51]
      QXTEMP.R[52]
      QXTEMP.R[53]
      QXTEMP.R[54]
      QXTEMP.R[55]
      QXTEMP.R[56]
      QXTEMP.R[57]
      QXTEMP.R[58]
      QXTEMP.R[59]
      QXTEMP.R[60]
      QXTEMP.R[61]
      QXTEMP.R[62]
      QXTEMP.R[63]
      QXTEMP.R[64]
      QXTEMP.R[65]
      QXTEMP.R[66]
      QXTEMP.R[67]
      QXTEMP.R[68]
      QXTEMP.R[69]
      QXTEMP.R[70]
      QXTEMP.R[71]
      QXTEMP.R[72]
      QXTEMP.R[73]
      QXTEMP.R[74]
      QXTEMP.R[75]
      QXTEMP.R[76]
      QXTEMP.R[77]
      QXTEMP.R[78]
      QXTEMP.R[79]
      QXTEMP.R[80]
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 117 BY 18.91
         BGCOLOR 15 FGCOLOR 1 FONT 8.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     QX-BRW AT ROW 2.43 COL 2
     Btn_OK AT ROW 18.86 COL 119.8
     Btn_Cancel AT ROW 20.19 COL 119.8
     SPACE(0.99) SKIP(0.23)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Age Related Table"
         CANCEL-BUTTON Btn_Cancel.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB QX-BRW 1 MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE
       FRAME MAIN-FRAME:HIDDEN           = TRUE.

ASSIGN 
       QX-BRW:NUM-LOCKED-COLUMNS IN FRAME MAIN-FRAME = 1.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE QX-BRW
/* Query rebuild information for BROWSE QX-BRW
     _TblList          = "ims.QXTEMP"
     _FldNameList[1]   = ims.QXTEMP.QxAge
     _FldNameList[2]   > ims.QXTEMP.R[1]
"R[1]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[3]   > ims.QXTEMP.R[2]
"R[2]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[4]   > ims.QXTEMP.R[3]
"R[3]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[5]   > ims.QXTEMP.R[4]
"R[4]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[6]   > ims.QXTEMP.R[5]
"R[5]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[7]   > ims.QXTEMP.R[6]
"R[6]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[8]   > ims.QXTEMP.R[7]
"R[7]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[9]   > ims.QXTEMP.R[8]
"R[8]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[10]   > ims.QXTEMP.R[9]
"R[9]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[11]   > ims.QXTEMP.R[10]
"R[10]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[12]   > ims.QXTEMP.R[11]
"R[11]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[13]   > ims.QXTEMP.R[12]
"R[12]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[14]   > ims.QXTEMP.R[13]
"R[13]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[15]   > ims.QXTEMP.R[14]
"R[14]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[16]   > ims.QXTEMP.R[15]
"R[15]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[17]   > ims.QXTEMP.R[16]
"R[16]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[18]   > ims.QXTEMP.R[17]
"R[17]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[19]   > ims.QXTEMP.R[18]
"R[18]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[20]   > ims.QXTEMP.R[19]
"R[19]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[21]   > ims.QXTEMP.R[20]
"R[20]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[22]   > ims.QXTEMP.R[21]
"R[21]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[23]   > ims.QXTEMP.R[22]
"R[22]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[24]   > ims.QXTEMP.R[23]
"R[23]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[25]   > ims.QXTEMP.R[24]
"R[24]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[26]   > ims.QXTEMP.R[25]
"R[25]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[27]   > ims.QXTEMP.R[26]
"R[26]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[28]   > ims.QXTEMP.R[27]
"R[27]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[29]   > ims.QXTEMP.R[28]
"R[28]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[30]   > ims.QXTEMP.R[29]
"R[29]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[31]   > ims.QXTEMP.R[30]
"R[30]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[32]   > ims.QXTEMP.R[31]
"R[31]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[33]   > ims.QXTEMP.R[32]
"R[32]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[34]   > ims.QXTEMP.R[33]
"R[33]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[35]   > ims.QXTEMP.R[34]
"R[34]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[36]   > ims.QXTEMP.R[35]
"R[35]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[37]   > ims.QXTEMP.R[36]
"R[36]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[38]   > ims.QXTEMP.R[37]
"R[37]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[39]   > ims.QXTEMP.R[38]
"R[38]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[40]   > ims.QXTEMP.R[39]
"R[39]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[41]   > ims.QXTEMP.R[40]
"R[40]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[42]   > ims.QXTEMP.R[41]
"R[41]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[43]   > ims.QXTEMP.R[42]
"R[42]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[44]   > ims.QXTEMP.R[43]
"R[43]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[45]   > ims.QXTEMP.R[44]
"R[44]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[46]   > ims.QXTEMP.R[45]
"R[45]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[47]   > ims.QXTEMP.R[46]
"R[46]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[48]   > ims.QXTEMP.R[47]
"R[47]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[49]   > ims.QXTEMP.R[48]
"R[48]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[50]   > ims.QXTEMP.R[49]
"R[49]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[51]   > ims.QXTEMP.R[50]
"R[50]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[52]   > ims.QXTEMP.R[51]
"R[51]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[53]   > ims.QXTEMP.R[52]
"R[52]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[54]   > ims.QXTEMP.R[53]
"R[53]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[55]   > ims.QXTEMP.R[54]
"R[54]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[56]   > ims.QXTEMP.R[55]
"R[55]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[57]   > ims.QXTEMP.R[56]
"R[56]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[58]   > ims.QXTEMP.R[57]
"R[57]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[59]   > ims.QXTEMP.R[58]
"R[58]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[60]   > ims.QXTEMP.R[59]
"R[59]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[61]   > ims.QXTEMP.R[60]
"R[60]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[62]   > ims.QXTEMP.R[61]
"R[61]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[63]   > ims.QXTEMP.R[62]
"R[62]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[64]   > ims.QXTEMP.R[63]
"R[63]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[65]   > ims.QXTEMP.R[64]
"R[64]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[66]   > ims.QXTEMP.R[65]
"R[65]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[67]   > ims.QXTEMP.R[66]
"R[66]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[68]   > ims.QXTEMP.R[67]
"R[67]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[69]   > ims.QXTEMP.R[68]
"R[68]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[70]   > ims.QXTEMP.R[69]
"R[69]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[71]   > ims.QXTEMP.R[70]
"R[70]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[72]   > ims.QXTEMP.R[71]
"R[71]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[73]   > ims.QXTEMP.R[72]
"R[72]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[74]   > ims.QXTEMP.R[73]
"R[73]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[75]   > ims.QXTEMP.R[74]
"R[74]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[76]   > ims.QXTEMP.R[75]
"R[75]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[77]   > ims.QXTEMP.R[76]
"R[76]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[78]   > ims.QXTEMP.R[77]
"R[77]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[79]   > ims.QXTEMP.R[78]
"R[78]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[80]   > ims.QXTEMP.R[79]
"R[79]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[81]   > ims.QXTEMP.R[80]
"R[80]" ? ? "decimal" ? ? ? ? ? ? yes ?
     _Query            is OPENED
*/  /* BROWSE QX-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON WINDOW-CLOSE OF FRAME MAIN-FRAME /* Age Related Table */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME QX-BRW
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
   DO i = 20 TO 70:
      CREATE QXTEMP.
      ASSIGN QXTEMP.QxAge  = i
             QXTEMP.R      = 0.
   END.
   RUN SetFrame.
   RUN enable_UI.
   WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME _DEFAULT-DISABLE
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


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME _DEFAULT-ENABLE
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
  ENABLE QX-BRW Btn_OK Btn_Cancel 
      WITH FRAME MAIN-FRAME.
  VIEW FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-FRAME 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   ASSIGN QXTEMP.R[1]:COLUMN-BGCOLOR  IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[3]:COLUMN-BGCOLOR  IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[5]:COLUMN-BGCOLOR  IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[7]:COLUMN-BGCOLOR  IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[9]:COLUMN-BGCOLOR  IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[11]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[13]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[15]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[17]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[19]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[21]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[23]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[25]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[27]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[29]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[31]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[33]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[35]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[37]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[39]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[41]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[43]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[45]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[47]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[49]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[51]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[53]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[55]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[57]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[59]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[61]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[63]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[65]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[67]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[69]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[71]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[73]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[75]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[77]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}
          QXTEMP.R[79]:COLUMN-BGCOLOR IN BROWSE QX-BRW = {&COL-BGCOLOR}.

   ASSIGN QXTEMP.R[1]:LABEL           IN BROWSE QX-BRW = "  1   year "
          QXTEMP.R[2]:LABEL           IN BROWSE QX-BRW = "  2  years"
          QXTEMP.R[3]:LABEL           IN BROWSE QX-BRW = "  3  years"
          QXTEMP.R[4]:LABEL           IN BROWSE QX-BRW = "  4  years"
          QXTEMP.R[5]:LABEL           IN BROWSE QX-BRW = "  5  years"
          QXTEMP.R[6]:LABEL           IN BROWSE QX-BRW = "  6  years"
          QXTEMP.R[7]:LABEL           IN BROWSE QX-BRW = "  7  years"
          QXTEMP.R[8]:LABEL           IN BROWSE QX-BRW = "  8  years"
          QXTEMP.R[9]:LABEL           IN BROWSE QX-BRW = "  9  years"
          QXTEMP.R[10]:LABEL          IN BROWSE QX-BRW = " 10 years"
          QXTEMP.R[11]:LABEL          IN BROWSE QX-BRW = " 11 years"
          QXTEMP.R[12]:LABEL          IN BROWSE QX-BRW = " 12 years"
          QXTEMP.R[13]:LABEL          IN BROWSE QX-BRW = " 13 years"
          QXTEMP.R[14]:LABEL          IN BROWSE QX-BRW = " 14 years"
          QXTEMP.R[15]:LABEL          IN BROWSE QX-BRW = " 15 years"
          QXTEMP.R[16]:LABEL          IN BROWSE QX-BRW = " 16 years"
          QXTEMP.R[17]:LABEL          IN BROWSE QX-BRW = " 17 years"
          QXTEMP.R[18]:LABEL          IN BROWSE QX-BRW = " 18 years"
          QXTEMP.R[19]:LABEL          IN BROWSE QX-BRW = " 19 years"
          QXTEMP.R[20]:LABEL          IN BROWSE QX-BRW = " 20 years".

   ASSIGN QXTEMP.R[21]:LABEL          IN BROWSE QX-BRW = " 21 years"
          QXTEMP.R[22]:LABEL          IN BROWSE QX-BRW = " 22 years"
          QXTEMP.R[23]:LABEL          IN BROWSE QX-BRW = " 23 years"
          QXTEMP.R[24]:LABEL          IN BROWSE QX-BRW = " 24 years"
          QXTEMP.R[25]:LABEL          IN BROWSE QX-BRW = " 25 years"
          QXTEMP.R[26]:LABEL          IN BROWSE QX-BRW = " 26 years"
          QXTEMP.R[27]:LABEL          IN BROWSE QX-BRW = " 27 years"
          QXTEMP.R[28]:LABEL          IN BROWSE QX-BRW = " 28 years"
          QXTEMP.R[29]:LABEL          IN BROWSE QX-BRW = " 29 years"
          QXTEMP.R[30]:LABEL          IN BROWSE QX-BRW = " 30 years"
          QXTEMP.R[31]:LABEL          IN BROWSE QX-BRW = " 31 years"
          QXTEMP.R[32]:LABEL          IN BROWSE QX-BRW = " 32 years"
          QXTEMP.R[33]:LABEL          IN BROWSE QX-BRW = " 33 years"
          QXTEMP.R[34]:LABEL          IN BROWSE QX-BRW = " 34 years"
          QXTEMP.R[35]:LABEL          IN BROWSE QX-BRW = " 35 years"
          QXTEMP.R[36]:LABEL          IN BROWSE QX-BRW = " 36 years"
          QXTEMP.R[37]:LABEL          IN BROWSE QX-BRW = " 37 years"
          QXTEMP.R[38]:LABEL          IN BROWSE QX-BRW = " 38 years"
          QXTEMP.R[39]:LABEL          IN BROWSE QX-BRW = " 39 years".

   ASSIGN QXTEMP.R[40]:LABEL          IN BROWSE QX-BRW = " 40 years"
          QXTEMP.R[41]:LABEL          IN BROWSE QX-BRW = " 41 years"
          QXTEMP.R[42]:LABEL          IN BROWSE QX-BRW = " 42 years"
          QXTEMP.R[43]:LABEL          IN BROWSE QX-BRW = " 43 years"
          QXTEMP.R[44]:LABEL          IN BROWSE QX-BRW = " 44 years"
          QXTEMP.R[45]:LABEL          IN BROWSE QX-BRW = " 45 years"
          QXTEMP.R[46]:LABEL          IN BROWSE QX-BRW = " 46 years"
          QXTEMP.R[47]:LABEL          IN BROWSE QX-BRW = " 47 years"
          QXTEMP.R[48]:LABEL          IN BROWSE QX-BRW = " 48 years"
          QXTEMP.R[49]:LABEL          IN BROWSE QX-BRW = " 49 years"
          QXTEMP.R[50]:LABEL          IN BROWSE QX-BRW = " 50 years"
          QXTEMP.R[51]:LABEL          IN BROWSE QX-BRW = " 51 years"
          QXTEMP.R[52]:LABEL          IN BROWSE QX-BRW = " 52 years"
          QXTEMP.R[53]:LABEL          IN BROWSE QX-BRW = " 53 years"
          QXTEMP.R[54]:LABEL          IN BROWSE QX-BRW = " 54 years"
          QXTEMP.R[55]:LABEL          IN BROWSE QX-BRW = " 55 years"
          QXTEMP.R[56]:LABEL          IN BROWSE QX-BRW = " 56 years"
          QXTEMP.R[57]:LABEL          IN BROWSE QX-BRW = " 57 years"
          QXTEMP.R[58]:LABEL          IN BROWSE QX-BRW = " 58 years"
          QXTEMP.R[59]:LABEL          IN BROWSE QX-BRW = " 59 years".

   ASSIGN QXTEMP.R[60]:LABEL          IN BROWSE QX-BRW = " 60 years"
          QXTEMP.R[61]:LABEL          IN BROWSE QX-BRW = " 61 years"
          QXTEMP.R[62]:LABEL          IN BROWSE QX-BRW = " 62 years"
          QXTEMP.R[63]:LABEL          IN BROWSE QX-BRW = " 63 years"
          QXTEMP.R[64]:LABEL          IN BROWSE QX-BRW = " 64 years"
          QXTEMP.R[65]:LABEL          IN BROWSE QX-BRW = " 65 years"
          QXTEMP.R[66]:LABEL          IN BROWSE QX-BRW = " 66 years"
          QXTEMP.R[67]:LABEL          IN BROWSE QX-BRW = " 67 years"
          QXTEMP.R[68]:LABEL          IN BROWSE QX-BRW = " 68 years"
          QXTEMP.R[69]:LABEL          IN BROWSE QX-BRW = " 69 years"
          QXTEMP.R[70]:LABEL          IN BROWSE QX-BRW = " 70 years"
          QXTEMP.R[71]:LABEL          IN BROWSE QX-BRW = " 71 years"
          QXTEMP.R[72]:LABEL          IN BROWSE QX-BRW = " 72 years"
          QXTEMP.R[73]:LABEL          IN BROWSE QX-BRW = " 73 years"
          QXTEMP.R[74]:LABEL          IN BROWSE QX-BRW = " 74 years"
          QXTEMP.R[75]:LABEL          IN BROWSE QX-BRW = " 75 years"
          QXTEMP.R[76]:LABEL          IN BROWSE QX-BRW = " 76 years"
          QXTEMP.R[77]:LABEL          IN BROWSE QX-BRW = " 77 years"
          QXTEMP.R[78]:LABEL          IN BROWSE QX-BRW = " 78 years"
          QXTEMP.R[79]:LABEL          IN BROWSE QX-BRW = " 79 years"
          QXTEMP.R[80]:LABEL          IN BROWSE QX-BRW = " 80 years".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


