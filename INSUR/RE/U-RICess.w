&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-CESSION FOR ims.CESSION.
DEFINE BUFFER B-FACESS FOR ims.FACESS.
DEFINE TEMP-TABLE T-CESSION NO-UNDO LIKE ims.CESSION.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
         File: insur\re\RICess-u.w
  Description: edit CESSION Record
  Input Param: RECID
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
{incl\sysvar.i}

/* Parameters Definitions ---                                           */
DEF INPUT PARAMETER LR_RECID   AS RECID  NO-UNDO.
/*
DEF VAR LR_RECID   AS RECID  NO-UNDO.
FIND FIRST CESSION NO-LOCK.
LR_RECID = RECID(CESSION).
*/

/* Local Variable Definitions ---                                       */

DEF VAR LL_Cancel       AS LOG   NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR LC_Work         AS CHAR  NO-UNDO.
DEF VAR LI_Work         AS INT   NO-UNDO.
DEF VAR LD_Date         AS DATE  NO-UNDO.
DEF VAR CRLF            AS CHAR  NO-UNDO.
DEF VAR i               AS INT   NO-UNDO.

DEF VAR cCoversList     AS CHAR  NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME FAC-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES FACESS PERSONS

/* Definitions for BROWSE FAC-BRW                                       */
&Scoped-define FIELDS-IN-QUERY-FAC-BRW FACESS.PIN PERSONS.FirstName ~
FACESS.CSerNo FACESS.CSign FACESS.CededPct FACESS.OrgCededPrem ~
FACESS.CededPrem FACESS.FxdStp FACESS.ComRate FACESS.C_Inception ~
FACESS.C_Expiry FACESS.FCStatus FACESS.StatusDate FACESS.ConfirmRef ~
FACESS.FaxRefer FACESS.DocNo 
&Scoped-define ENABLED-FIELDS-IN-QUERY-FAC-BRW FACESS.PIN FACESS.CSerNo ~
FACESS.CSign FACESS.CededPct FACESS.OrgCededPrem FACESS.CededPrem ~
FACESS.FxdStp FACESS.ComRate FACESS.C_Inception FACESS.C_Expiry ~
FACESS.FCStatus FACESS.StatusDate FACESS.ConfirmRef FACESS.FaxRefer 
&Scoped-define FIELD-PAIRS-IN-QUERY-FAC-BRW~
 ~{&FP1}PIN ~{&FP2}PIN ~{&FP3}~
 ~{&FP1}CSerNo ~{&FP2}CSerNo ~{&FP3}~
 ~{&FP1}CSign ~{&FP2}CSign ~{&FP3}~
 ~{&FP1}CededPct ~{&FP2}CededPct ~{&FP3}~
 ~{&FP1}OrgCededPrem ~{&FP2}OrgCededPrem ~{&FP3}~
 ~{&FP1}CededPrem ~{&FP2}CededPrem ~{&FP3}~
 ~{&FP1}FxdStp ~{&FP2}FxdStp ~{&FP3}~
 ~{&FP1}ComRate ~{&FP2}ComRate ~{&FP3}~
 ~{&FP1}C_Inception ~{&FP2}C_Inception ~{&FP3}~
 ~{&FP1}C_Expiry ~{&FP2}C_Expiry ~{&FP3}~
 ~{&FP1}FCStatus ~{&FP2}FCStatus ~{&FP3}~
 ~{&FP1}StatusDate ~{&FP2}StatusDate ~{&FP3}~
 ~{&FP1}ConfirmRef ~{&FP2}ConfirmRef ~{&FP3}~
 ~{&FP1}FaxRefer ~{&FP2}FaxRefer ~{&FP3}
&Scoped-define ENABLED-TABLES-IN-QUERY-FAC-BRW FACESS
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-FAC-BRW FACESS
&Scoped-define OPEN-QUERY-FAC-BRW OPEN QUERY FAC-BRW FOR EACH FACESS ~
      WHERE FACESS.Pol_SerNo = CESSION.Pol_SerNo SHARE-LOCK, ~
      EACH PERSONS OF FACESS SHARE-LOCK.
&Scoped-define TABLES-IN-QUERY-FAC-BRW FACESS PERSONS
&Scoped-define FIRST-TABLE-IN-QUERY-FAC-BRW FACESS


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-FAC-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS CESSION.Class_Code CESSION.Path_Seq ~
CESSION.CSerNo CESSION.Rec_Sign CESSION.Risk_No CESSION.EndorsNo ~
CESSION.C_Inception CESSION.Created_on CESSION.C_Expiry CESSION.Risk_ID ~
CESSION.UW_Eval CESSION.UW_Ret CESSION.RI_Ret CESSION.CessStatus ~
CESSION.Rec_Type CESSION.Sum_Insured CESSION.SAR_Base CESSION.ManualCession ~
CESSION.CessNotes CESSION.NetPremium CESSION.Sum_at_Risk CESSION.FacPct ~
CESSION.FacSAR CESSION.QsPct CESSION.QsSAR CESSION.SpcFac CESSION.SnSAR[1] ~
CESSION.SpcFacSAR CESSION.SnSAR[2] CESSION.SpcFacNetPrem CESSION.SnSAR[3] ~
CESSION.SpcFacCvrList CESSION.FoSAR[1] CESSION.FoSAR[2] CESSION.FoSAR[3] ~
CESSION.AccumList 
&Scoped-define FIELD-PAIRS~
 ~{&FP1}Class_Code ~{&FP2}Class_Code ~{&FP3}~
 ~{&FP1}Path_Seq ~{&FP2}Path_Seq ~{&FP3}~
 ~{&FP1}CSerNo ~{&FP2}CSerNo ~{&FP3}~
 ~{&FP1}Risk_No ~{&FP2}Risk_No ~{&FP3}~
 ~{&FP1}EndorsNo ~{&FP2}EndorsNo ~{&FP3}~
 ~{&FP1}C_Inception ~{&FP2}C_Inception ~{&FP3}~
 ~{&FP1}Created_on ~{&FP2}Created_on ~{&FP3}~
 ~{&FP1}C_Expiry ~{&FP2}C_Expiry ~{&FP3}~
 ~{&FP1}Risk_ID ~{&FP2}Risk_ID ~{&FP3}~
 ~{&FP1}UW_Ret ~{&FP2}UW_Ret ~{&FP3}~
 ~{&FP1}RI_Ret ~{&FP2}RI_Ret ~{&FP3}~
 ~{&FP1}Sum_Insured ~{&FP2}Sum_Insured ~{&FP3}~
 ~{&FP1}NetPremium ~{&FP2}NetPremium ~{&FP3}~
 ~{&FP1}Sum_at_Risk ~{&FP2}Sum_at_Risk ~{&FP3}~
 ~{&FP1}FacPct ~{&FP2}FacPct ~{&FP3}~
 ~{&FP1}FacSAR ~{&FP2}FacSAR ~{&FP3}~
 ~{&FP1}QsPct ~{&FP2}QsPct ~{&FP3}~
 ~{&FP1}QsSAR ~{&FP2}QsSAR ~{&FP3}~
 ~{&FP1}SnSAR[1] ~{&FP2}SnSAR[1] ~{&FP3}~
 ~{&FP1}SpcFacSAR ~{&FP2}SpcFacSAR ~{&FP3}~
 ~{&FP1}SnSAR[2] ~{&FP2}SnSAR[2] ~{&FP3}~
 ~{&FP1}SpcFacNetPrem ~{&FP2}SpcFacNetPrem ~{&FP3}~
 ~{&FP1}SnSAR[3] ~{&FP2}SnSAR[3] ~{&FP3}~
 ~{&FP1}FoSAR[1] ~{&FP2}FoSAR[1] ~{&FP3}~
 ~{&FP1}FoSAR[2] ~{&FP2}FoSAR[2] ~{&FP3}~
 ~{&FP1}FoSAR[3] ~{&FP2}FoSAR[3] ~{&FP3}~
 ~{&FP1}AccumList ~{&FP2}AccumList ~{&FP3}
&Scoped-define ENABLED-TABLES CESSION
&Scoped-define FIRST-ENABLED-TABLE CESSION
&Scoped-Define ENABLED-OBJECTS RECT-29 FAC-BRW Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-FIELDS CESSION.Product CESSION.Policy_No ~
POLCOM.PolicyName CESSION.Pol_SerNo POLCOM.Und_Yr CESSION.Class_Code ~
CESSION.Path_Seq CESSION.CSerNo CESSION.Cur_Code CURRENCY.Cur_Short ~
POLCOM.Policy_Seq CESSION.Rec_Sign CESSION.Risk_No CESSION.EndorsNo ~
CESSION.C_Inception CESSION.Created_on CESSION.C_Expiry CESSION.Risk_ID ~
CESSION.UW_Eval CESSION.UW_Ret CESSION.RI_Ret CESSION.CessStatus ~
CESSION.Rec_Type CESSION.Sum_Insured CESSION.SAR_Base CURRENCY.Cur_Desc ~
CESSION.ManualCession CESSION.CessNotes CESSION.NetPremium ~
CESSION.Sum_at_Risk CESSION.FacPct CESSION.FacSAR CESSION.QsPct ~
CESSION.QsSAR CESSION.SpcFac CESSION.SnSAR[1] CESSION.SpcFacSAR ~
CESSION.SnSAR[2] CESSION.SpcFacNetPrem CESSION.SnSAR[3] ~
CESSION.SpcFacCvrList CESSION.FoSAR[1] CESSION.FoSAR[2] CESSION.FoSAR[3] ~
CESSION.AccumList 
&Scoped-Define DISPLAYED-OBJECTS LC_RIPath LC_RiskNo LC_RiskID 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 CESSION.Path_Seq CESSION.Risk_No CESSION.EndorsNo ~
CESSION.C_Inception CESSION.C_Expiry CESSION.Risk_ID CESSION.UW_Eval ~
CESSION.RI_Ret CESSION.Rec_Type 
&Scoped-define List-3 CESSION.Product CESSION.Policy_No CESSION.Pol_SerNo ~
CESSION.Class_Code CESSION.CSerNo CESSION.Cur_Code CESSION.Rec_Sign ~
CESSION.C_Inception CESSION.Created_on CESSION.C_Expiry CESSION.UW_Ret ~
CESSION.RI_Ret CESSION.CessStatus CESSION.Sum_Insured CESSION.SAR_Base ~
CESSION.CessNotes CESSION.NetPremium CESSION.Sum_at_Risk 
&Scoped-define List-6 CESSION.FacPct CESSION.FacSAR CESSION.QsPct ~
CESSION.QsSAR CESSION.SnSAR[1] CESSION.SnSAR[2] CESSION.SnSAR[3] ~
CESSION.FoSAR[1] CESSION.FoSAR[2] CESSION.FoSAR[3] CESSION.AccumList 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Menu Definitions                                                     */
DEFINE MENU POPUP-MENU-FAC-BRW 
       MENU-ITEM m_Edit_CoversList LABEL "Edit CoversList"
       MENU-ITEM m_Edit_Cession_Notes LABEL "Edit Cession Notes".


/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel 
     LABEL "Cancel" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_Copy 
     LABEL "Create New Record" 
     SIZE 25.4 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_CopyFac 
     LABEL "Create New Facultative Record" 
     SIZE 34.8 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_DeleteFac 
     LABEL "Delete Facultative Record" 
     SIZE 29.4 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK 
     LABEL "Save" 
     SIZE 14 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE LC_RIPath AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 56 BY 1
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_RiskID AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 54 BY 1
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_RiskNo AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 54 BY 1
     BGCOLOR 1 FGCOLOR 14  NO-UNDO.

DEFINE RECTANGLE RECT-28
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 147.8 BY 11.38.

DEFINE RECTANGLE RECT-29
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 61.6 BY 5.52.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY FAC-BRW FOR 
      FACESS, 
      PERSONS SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE FAC-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS FAC-BRW Dialog-Frame _STRUCTURED
  QUERY FAC-BRW SHARE-LOCK NO-WAIT DISPLAY
      FACESS.PIN COLUMN-LABEL "R/I Carrier"
      PERSONS.FirstName COLUMN-LABEL "R/I Name" FORMAT "X(25)"
      FACESS.CSerNo COLUMN-LABEL "Cession s/s"
      FACESS.CSign
      FACESS.CededPct
      FACESS.OrgCededPrem COLUMN-LABEL "Org.Cession Prem"
      FACESS.CededPrem COLUMN-LABEL "Ceded Premium"
      FACESS.FxdStp
      FACESS.ComRate COLUMN-LABEL "Com. %" FORMAT ">9.99"
      FACESS.C_Inception COLUMN-LABEL "Inception date"
      FACESS.C_Expiry COLUMN-LABEL "Expiry   date"
      FACESS.FCStatus COLUMN-LABEL "St"
      FACESS.StatusDate COLUMN-LABEL "Creation date"
      FACESS.ConfirmRef
      FACESS.FaxRefer
      FACESS.DocNo COLUMN-LABEL "A/c Document"
  ENABLE
      FACESS.PIN
      FACESS.CSerNo
      FACESS.CSign
      FACESS.CededPct
      FACESS.OrgCededPrem
      FACESS.CededPrem
      FACESS.FxdStp
      FACESS.ComRate
      FACESS.C_Inception
      FACESS.C_Expiry
      FACESS.FCStatus
      FACESS.StatusDate
      FACESS.ConfirmRef
      FACESS.FaxRefer
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 147.8 BY 6.52
         BGCOLOR 15 FGCOLOR 1 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     CESSION.Product AT ROW 1 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Policy No"
          VIEW-AS FILL-IN 
          SIZE 8.6 BY 1
          BGCOLOR 1 FGCOLOR 14 
     CESSION.Policy_No AT ROW 1 COL 18.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 13.4 BY 1
          BGCOLOR 15 FGCOLOR 12 
     POLCOM.PolicyName AT ROW 1 COL 32.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 78 BY 1
          BGCOLOR 1 FGCOLOR 15 
     CESSION.Pol_SerNo AT ROW 1 COL 115.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "s/n"
          VIEW-AS FILL-IN 
          SIZE 17.4 BY 1 TOOLTIP "Policy s/n"
          BGCOLOR 15 FGCOLOR 12 
     POLCOM.Und_Yr AT ROW 1 COL 139.6 COLON-ALIGNED
          LABEL "U/Yr"
          VIEW-AS FILL-IN 
          SIZE 8.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.Class_Code AT ROW 2.05 COL 9.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "R/I Path"
          VIEW-AS FILL-IN 
          SIZE 8.6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.Path_Seq AT ROW 2.05 COL 18.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 7.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_RIPath AT ROW 2.05 COL 26.6 COLON-ALIGNED NO-LABEL
     CESSION.CSerNo AT ROW 2.05 COL 93.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Cess.s/n"
          VIEW-AS FILL-IN NATIVE 
          SIZE 17.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.Cur_Code AT ROW 2.05 COL 115.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 4.6 BY 1
          BGCOLOR 1 FGCOLOR 15 
     CURRENCY.Cur_Short AT ROW 2.05 COL 121 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 12 BY 1
          BGCOLOR 14 FGCOLOR 1 
     POLCOM.Policy_Seq AT ROW 2.05 COL 139.6 COLON-ALIGNED
          LABEL "Seq"
          VIEW-AS FILL-IN 
          SIZE 8.2 BY 1
          BGCOLOR 1 FGCOLOR 15 
     CESSION.Rec_Sign AT ROW 3.1 COL 1.8 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Premium", "0":U,
"Amendment", "1":U,
"Reimbursement", "2":U,
"Cancellation", "3":U,
"Cash Loss", "6":U,
"Claim Payment", "7":U,
"Claim Recovery", "8":U
          SIZE 19 BY 6.43 TOOLTIP "Cession Sign"
          FGCOLOR 12 
     CESSION.Risk_No AT ROW 3.1 COL 28.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_RiskNo AT ROW 3.1 COL 37.2 COLON-ALIGNED NO-LABEL
     CESSION.EndorsNo AT ROW 3.1 COL 103.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.C_Inception AT ROW 3.1 COL 130.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.Created_on AT ROW 4.1 COL 103.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Created on"
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.C_Expiry AT ROW 4.1 COL 130.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 17 BY 1
          BGCOLOR 15 FGCOLOR 1 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     CESSION.Risk_ID AT ROW 4.14 COL 28.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_RiskID AT ROW 4.14 COL 37.2 COLON-ALIGNED NO-LABEL
     CESSION.UW_Eval AT ROW 5.43 COL 22.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Very bad", 1,
"Bad", 2,
"Acceptable", 3,
"Good", 4,
"Very Good", 5
          SIZE 15.4 BY 4.1 TOOLTIP "u/w Risk Evaluation"
          FGCOLOR 3 
     CESSION.UW_Ret AT ROW 5.43 COL 50.2 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">>9%"
          VIEW-AS FILL-IN NATIVE 
          SIZE 10.6 BY 1 TOOLTIP "u/w Retention of Q/S"
          BGCOLOR 15 FGCOLOR 1 
     CESSION.RI_Ret AT ROW 5.43 COL 81.4 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT ">>9%"
          VIEW-AS FILL-IN NATIVE 
          SIZE 9.8 BY 1 TOOLTIP "R/I unit Retention of Q/S"
          BGCOLOR 15 FGCOLOR 1 
     CESSION.CessStatus AT ROW 5.43 COL 105.6 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Pending", "0":U,
"Needs Facultative", "1":U,
"Waiting for R/I", "2":U,
"Rejected", "8":U,
"Proceed", "9":U
          SIZE 22 BY 3.95 TOOLTIP "Cession Status"
          FGCOLOR 4 
     CESSION.Rec_Type AT ROW 5.43 COL 133.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Pending", "0":U,
"Issued", "1":U,
"Cancelled", "8":U,
"Rejected", "9":U
          SIZE 16.6 BY 3.76 TOOLTIP "Record type"
          FGCOLOR 9 
     CESSION.Sum_Insured AT ROW 6.57 COL 50.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 26.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.SAR_Base AT ROW 6.57 COL 79.2 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "Sum Insured", "1":U,
"Max.Prob.Loss", "2":U,
"Greatest Risk", "3":U
          SIZE 18.4 BY 2.86
          FGCOLOR 1 
     CURRENCY.Cur_Desc AT ROW 9.48 COL 117.4 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 24 BY 1
          BGCOLOR 14 FGCOLOR 1 
     CESSION.ManualCession AT ROW 9.67 COL 3.4
          VIEW-AS TOGGLE-BOX
          SIZE 25.8 BY .81
          FGCOLOR 0 FONT 23
     CESSION.CessNotes AT ROW 10.52 COL 2.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 62.2 BY 3.24
          BGCOLOR 15 FGCOLOR 1 
     CESSION.NetPremium AT ROW 10.57 COL 77.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 26.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.Sum_at_Risk AT ROW 10.57 COL 117.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 24 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.FacPct AT ROW 11.95 COL 104.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Facultative" FORMAT ">>9.99%"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.FacSAR AT ROW 11.95 COL 117.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 24 BY 1
          BGCOLOR 15 FGCOLOR 1 
.
/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME Dialog-Frame
     CESSION.QsPct AT ROW 13.33 COL 104.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Quota/Share" FORMAT ">>9.99%"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.QsSAR AT ROW 13.33 COL 117.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN NATIVE 
          SIZE 24 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.SpcFac AT ROW 13.95 COL 4.8
          LABEL "Special Facultative Cession"
          VIEW-AS TOGGLE-BOX
          SIZE 40.6 BY .81
          FGCOLOR 12 FONT 23
     CESSION.SnSAR[1] AT ROW 14.62 COL 117.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Surplus 1"
          VIEW-AS FILL-IN NATIVE 
          SIZE 24 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.SpcFacSAR AT ROW 14.86 COL 16.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Sum at Risk"
          VIEW-AS FILL-IN NATIVE 
          SIZE 26.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.SnSAR[2] AT ROW 15.67 COL 117.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Surplus 2"
          VIEW-AS FILL-IN NATIVE 
          SIZE 24 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.SpcFacNetPrem AT ROW 15.91 COL 16.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Net Premium"
          VIEW-AS FILL-IN NATIVE 
          SIZE 26.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.SnSAR[3] AT ROW 16.71 COL 117.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Surplus 3"
          VIEW-AS FILL-IN NATIVE 
          SIZE 24 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.SpcFacCvrList AT ROW 17.05 COL 5.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 58 BY 2.57 TOOLTIP "Facultative Covers List"
          BGCOLOR 15 FGCOLOR 1 
     CESSION.FoSAR[1] AT ROW 18 COL 117.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Facob 1"
          VIEW-AS FILL-IN NATIVE 
          SIZE 24 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.FoSAR[2] AT ROW 19 COL 117.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Facob 2"
          VIEW-AS FILL-IN NATIVE 
          SIZE 24 BY 1
          BGCOLOR 15 FGCOLOR 1 
     Btn_Copy AT ROW 20 COL 80
     CESSION.FoSAR[3] AT ROW 20.05 COL 117.4 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Facob 3"
          VIEW-AS FILL-IN NATIVE 
          SIZE 24 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CESSION.AccumList AT ROW 20.14 COL 14.6 COLON-ALIGNED DEBLANK  AUTO-RETURN  FORMAT "X(100)"
          VIEW-AS FILL-IN NATIVE 
          SIZE 61.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     FAC-BRW AT ROW 21.43 COL 1.8
     Btn_CopyFac AT ROW 28.1 COL 2
     Btn_DeleteFac AT ROW 28.1 COL 37.6
     Btn_OK AT ROW 28.14 COL 119.4
     Btn_Cancel AT ROW 28.14 COL 135.8
     RECT-28 AT ROW 10 COL 1.6
     RECT-29 AT ROW 14.38 COL 3
     SPACE(85.79) SKIP(9.47)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Edit R/I Cession Record".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Allow: Basic,Browse,DB-Fields,Query
   Temp-Tables and Buffers:
      TABLE: B-CESSION B "?" ? ims CESSION
      TABLE: B-FACESS B "?" ? ims FACESS
      TABLE: T-CESSION T "?" NO-UNDO ims CESSION
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS


/* ***************  Runtime Attributes and UIB Settings  ************** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB FAC-BRW AccumList Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN CESSION.AccumList IN FRAME Dialog-Frame
   6 EXP-FORMAT                                                         */
/* SETTINGS FOR BUTTON Btn_Copy IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Btn_Copy:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON Btn_CopyFac IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Btn_CopyFac:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR BUTTON Btn_DeleteFac IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
ASSIGN 
       Btn_DeleteFac:HIDDEN IN FRAME Dialog-Frame           = TRUE.

/* SETTINGS FOR EDITOR CESSION.CessNotes IN FRAME Dialog-Frame
   3                                                                    */
/* SETTINGS FOR RADIO-SET CESSION.CessStatus IN FRAME Dialog-Frame
   3                                                                    */
/* SETTINGS FOR FILL-IN CESSION.Class_Code IN FRAME Dialog-Frame
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CESSION.Created_on IN FRAME Dialog-Frame
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CESSION.CSerNo IN FRAME Dialog-Frame
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CESSION.Cur_Code IN FRAME Dialog-Frame
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Desc IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CURRENCY.Cur_Short IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CESSION.C_Expiry IN FRAME Dialog-Frame
   2 3                                                                  */
/* SETTINGS FOR FILL-IN CESSION.C_Inception IN FRAME Dialog-Frame
   2 3                                                                  */
/* SETTINGS FOR FILL-IN CESSION.EndorsNo IN FRAME Dialog-Frame
   2                                                                    */
ASSIGN 
       FAC-BRW:POPUP-MENU IN FRAME Dialog-Frame         = MENU POPUP-MENU-FAC-BRW:HANDLE
       FAC-BRW:NUM-LOCKED-COLUMNS IN FRAME Dialog-Frame = 2.

/* SETTINGS FOR FILL-IN CESSION.FacPct IN FRAME Dialog-Frame
   6 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN CESSION.FacSAR IN FRAME Dialog-Frame
   6                                                                    */
/* SETTINGS FOR FILL-IN CESSION.FoSAR[1] IN FRAME Dialog-Frame
   6 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CESSION.FoSAR[2] IN FRAME Dialog-Frame
   6 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CESSION.FoSAR[3] IN FRAME Dialog-Frame
   6 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN LC_RIPath IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RiskID IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_RiskNo IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CESSION.NetPremium IN FRAME Dialog-Frame
   3                                                                    */
/* SETTINGS FOR FILL-IN CESSION.Path_Seq IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.PolicyName IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN CESSION.Policy_No IN FRAME Dialog-Frame
   NO-ENABLE 3                                                          */
/* SETTINGS FOR FILL-IN POLCOM.Policy_Seq IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FILL-IN CESSION.Pol_SerNo IN FRAME Dialog-Frame
   NO-ENABLE 3 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN CESSION.Product IN FRAME Dialog-Frame
   NO-ENABLE 3 EXP-LABEL                                                */
/* SETTINGS FOR FILL-IN CESSION.QsPct IN FRAME Dialog-Frame
   6 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN CESSION.QsSAR IN FRAME Dialog-Frame
   6                                                                    */
/* SETTINGS FOR RECTANGLE RECT-28 IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR RADIO-SET CESSION.Rec_Sign IN FRAME Dialog-Frame
   3                                                                    */
/* SETTINGS FOR RADIO-SET CESSION.Rec_Type IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN CESSION.Risk_ID IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN CESSION.Risk_No IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN CESSION.RI_Ret IN FRAME Dialog-Frame
   2 3 EXP-FORMAT                                                       */
/* SETTINGS FOR RADIO-SET CESSION.SAR_Base IN FRAME Dialog-Frame
   3                                                                    */
/* SETTINGS FOR FILL-IN CESSION.SnSAR[1] IN FRAME Dialog-Frame
   6 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CESSION.SnSAR[2] IN FRAME Dialog-Frame
   6 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN CESSION.SnSAR[3] IN FRAME Dialog-Frame
   6 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX CESSION.SpcFac IN FRAME Dialog-Frame
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN CESSION.SpcFacNetPrem IN FRAME Dialog-Frame
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN CESSION.SpcFacSAR IN FRAME Dialog-Frame
   EXP-LABEL                                                            */
/* SETTINGS FOR FILL-IN CESSION.Sum_at_Risk IN FRAME Dialog-Frame
   3                                                                    */
/* SETTINGS FOR FILL-IN CESSION.Sum_Insured IN FRAME Dialog-Frame
   3                                                                    */
/* SETTINGS FOR FILL-IN POLCOM.Und_Yr IN FRAME Dialog-Frame
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR RADIO-SET CESSION.UW_Eval IN FRAME Dialog-Frame
   2                                                                    */
/* SETTINGS FOR FILL-IN CESSION.UW_Ret IN FRAME Dialog-Frame
   3 EXP-FORMAT                                                         */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX Dialog-Frame
/* Query rebuild information for DIALOG-BOX Dialog-Frame
     _Options          = "SHARE-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX Dialog-Frame */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE FAC-BRW
/* Query rebuild information for BROWSE FAC-BRW
     _TblList          = "ims.FACESS,ims.PERSONS OF ims.FACESS"
     _Options          = "SHARE-LOCK"
     _Where[1]         = "ims.FACESS.Pol_SerNo = CESSION.Pol_SerNo"
     _FldNameList[1]   > ims.FACESS.PIN
"FACESS.PIN" "R/I Carrier" ? "integer" ? ? ? ? ? ? yes ?
     _FldNameList[2]   > ims.PERSONS.FirstName
"PERSONS.FirstName" "R/I Name" "X(25)" "character" ? ? ? ? ? ? no ?
     _FldNameList[3]   > ims.FACESS.CSerNo
"FACESS.CSerNo" "Cession s/s" ? "integer" ? ? ? ? ? ? yes ?
     _FldNameList[4]   > ims.FACESS.CSign
"FACESS.CSign" ? ? "integer" ? ? ? ? ? ? yes ?
     _FldNameList[5]   > ims.FACESS.CededPct
"FACESS.CededPct" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[6]   > ims.FACESS.OrgCededPrem
"FACESS.OrgCededPrem" "Org.Cession Prem" ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[7]   > ims.FACESS.CededPrem
"FACESS.CededPrem" "Ceded Premium" ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[8]   > ims.FACESS.FxdStp
"FACESS.FxdStp" ? ? "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[9]   > ims.FACESS.ComRate
"FACESS.ComRate" "Com. %" ">9.99" "decimal" ? ? ? ? ? ? yes ?
     _FldNameList[10]   > ims.FACESS.C_Inception
"FACESS.C_Inception" "Inception date" ? "date" ? ? ? ? ? ? yes ?
     _FldNameList[11]   > ims.FACESS.C_Expiry
"FACESS.C_Expiry" "Expiry   date" ? "date" ? ? ? ? ? ? yes ?
     _FldNameList[12]   > ims.FACESS.FCStatus
"FACESS.FCStatus" "St" ? "character" ? ? ? ? ? ? yes ?
     _FldNameList[13]   > ims.FACESS.StatusDate
"FACESS.StatusDate" "Creation date" ? "date" ? ? ? ? ? ? yes ?
     _FldNameList[14]   > ims.FACESS.ConfirmRef
"FACESS.ConfirmRef" ? ? "character" ? ? ? ? ? ? yes ?
     _FldNameList[15]   > ims.FACESS.FaxRefer
"FACESS.FaxRefer" ? ? "character" ? ? ? ? ? ? yes ?
     _FldNameList[16]   > ims.FACESS.DocNo
"FACESS.DocNo" "A/c Document" ? "character" ? ? ? ? ? ? no ?
     _Query            is OPENED
*/  /* BROWSE FAC-BRW */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON END-ERROR OF FRAME Dialog-Frame /* Edit R/I Cession Record */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Edit R/I Cession Record */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel Dialog-Frame
ON CHOOSE OF Btn_Cancel IN FRAME Dialog-Frame /* Cancel */
DO:
   LL_Cancel = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Copy
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Copy Dialog-Frame
ON CHOOSE OF Btn_Copy IN FRAME Dialog-Frame /* Create New Record */
DO:
   LL_Work = no.
   MESSAGE "Create a Copy of  the  Original Cession?" SKIP(1)
           "The new Cession s/n will be 999,999,999" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN CopyRecord.
   IF RETURN-VALUE = "" THEN DO:
      MESSAGE "New Record was Created!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
   LL_Cancel = yes.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_CopyFac
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_CopyFac Dialog-Frame
ON CHOOSE OF Btn_CopyFac IN FRAME Dialog-Frame /* Create New Facultative Record */
DO:
   LL_Work = no.
   MESSAGE "Create a Copy of  the  Selected Facultative Cession?" SKIP(1)
           "The new Cession s/n will be 999,999,999" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN CopyFacRecord.
   IF RETURN-VALUE = "" THEN DO:
      MESSAGE "New Record was Created!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_DeleteFac
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_DeleteFac Dialog-Frame
ON CHOOSE OF Btn_DeleteFac IN FRAME Dialog-Frame /* Delete Facultative Record */
DO:
   LL_Work = no.
   MESSAGE "Delete Seleted Facultative Cession?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   RUN DeleteFacRecord.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* Save */
DO:
   ASSIGN {&LIST-2} NO-ERROR.
   IF GL_Develop THEN DO:
      ASSIGN {&LIST-3} {&LIST-6} NO-ERROR.
   END.
   IF ERROR-STATUS:ERROR THEN DO:
      LI_Work = ERROR-STATUS:NUM-MESSAGES.
      DO i = 1 TO LI_Work:
         MESSAGE "Error#" i SKIP(1)
                 ERROR-STATUS:GET-NUMBER(i) SKIP
                 ERROR-STATUS:GET-MESSAGE(i) SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
      END.
      RETURN NO-APPLY.                 
   END.
   RUN ControlCession.
   IF RETURN-VALUE = "ERROR" THEN RETURN NO-APPLY.
   LL_Cancel = no.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.CessNotes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.CessNotes Dialog-Frame
ON LEAVE OF CESSION.CessNotes IN FRAME Dialog-Frame /* Notes */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.Class_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.Class_Code Dialog-Frame
ON LEAVE OF CESSION.Class_Code IN FRAME Dialog-Frame /* R/I Path */
DO:
   ASSIGN {&SELF-NAME}.
   FIND CLOFBUS WHERE CLOFBUS.Class_Code = CESSION.Class_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CLOFBUS THEN
      ASSIGN LC_RIPath = "*** Error - Class Not Found ***".
   ELSE
      ASSIGN LC_RIPath = CLOFBUS.Class_Desc.
   DISPLAY LC_RIPath WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.FacPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.FacPct Dialog-Frame
ON LEAVE OF CESSION.FacPct IN FRAME Dialog-Frame /* Facultative */
DO:
   ASSIGN CESSION.FacPct
          CESSION.FacSAR = ROUND(CESSION.Sum_at_Risk * CESSION.FacPct / 100, 0).
   DISPLAY CESSION.FacSAR WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.FacSAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.FacSAR Dialog-Frame
ON LEAVE OF CESSION.FacSAR IN FRAME Dialog-Frame /* Facult. S/Ins. */
DO:
   ASSIGN CESSION.FacSAR
          CESSION.FacPct = ROUND(CESSION.FacSAR * 100 / CESSION.Sum_at_Risk, 2).
   DISPLAY CESSION.FacPct WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.ManualCession
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.ManualCession Dialog-Frame
ON VALUE-CHANGED OF CESSION.ManualCession IN FRAME Dialog-Frame /* Manual Cession */
DO:
   IF NOT GL_Develop THEN DO:
      {incl\NoChgTB.i}
   END.
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Edit_Cession_Notes
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Edit_Cession_Notes Dialog-Frame
ON CHOOSE OF MENU-ITEM m_Edit_Cession_Notes /* Edit Cession Notes */
DO:
   IF AVAILABLE FACESS THEN DO:
      cCoversList = FACESS.CessNotes.
      RUN util\InpEdit.w ("Editing Facultative Cession Notes",
                           "Endit Facultative Cession Notes and Press Next",
                           INPUT-OUTPUT cCoversList,
                           INPUT-OUTPUT LL_Work).
      IF NOT LL_Work AND
         cCoversList <> FACESS.CessNotes THEN DO:
         FIND CURRENT FACESS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAILABLE FACESS THEN DO:
            FACESS.CessNotes = cCoversList.
            FIND CURRENT FACESS NO-LOCK NO-ERROR.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME m_Edit_CoversList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL m_Edit_CoversList Dialog-Frame
ON CHOOSE OF MENU-ITEM m_Edit_CoversList /* Edit CoversList */
DO:
   IF AVAILABLE FACESS THEN DO:
      IF NOT CESSION.SpcFac THEN DO:
         MESSAGE "This is Not a Special Facultative Cession!" SKIP(1)
            VIEW-AS ALERT-BOX INFORMATION.
         RETURN NO-APPLY.
      END.
      cCoversList = FACESS.CoversList.
      RUN util\InpEdit.w ("Editing Facultative Covers List",
                           "Structure (SMA|CVR|SUM|XOL) where:" + chr(10) +
                           " - SMA  is a CSL of SMA_Nos Covered under Cession" + chr(10) +
                           " - CVR  is a List of Reinsured Covers (*=All)" + chr(10) +
                           " - SUM  is a List of // Reinsured Covers Sum Insureds" + chr(10) +
                           " - XOL  is an Excess of Loss Amount",
                           INPUT-OUTPUT cCoversList,
                           INPUT-OUTPUT LL_Work).
      IF NOT LL_Work AND
         cCoversList <> FACESS.CoversList THEN DO:
         FIND CURRENT FACESS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF AVAILABLE FACESS THEN DO:
            FACESS.CoversList = cCoversList.
            FIND CURRENT FACESS NO-LOCK NO-ERROR.
         END.
      END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.NetPremium
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.NetPremium Dialog-Frame
ON LEAVE OF CESSION.NetPremium IN FRAME Dialog-Frame /* Net Premium */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.Path_Seq
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.Path_Seq Dialog-Frame
ON LEAVE OF CESSION.Path_Seq IN FRAME Dialog-Frame /* Path Seq. */
DO:
   ASSIGN {&SELF-NAME}.
   FIND RIPATH WHERE RIPATH.Class_Code = CESSION.Class_Code 
                 AND RIPATH.Path_Seq   = CESSION.Path_Seq NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RIPATH THEN
      ASSIGN LC_RIPath = "*** Error - R/I Path Not Found ***".
   ELSE
      ASSIGN LC_RIPath = RIPATH.RIPathName.
   DISPLAY LC_RIPath WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.QsPct
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.QsPct Dialog-Frame
ON LEAVE OF CESSION.QsPct IN FRAME Dialog-Frame /* Quota/Share */
DO:
   ASSIGN CESSION.QsPct
          CESSION.QsSAR = ROUND(CESSION.Sum_at_Risk * CESSION.QsPct / 100, 0).
   DISPLAY CESSION.QsSAR WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.QsSAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.QsSAR Dialog-Frame
ON LEAVE OF CESSION.QsSAR IN FRAME Dialog-Frame /* Q/Share */
DO:
   ASSIGN CESSION.QsSAR
          CESSION.QsPct = ROUND(CESSION.QsSAR * 100 / CESSION.Sum_at_Risk, 2).
   DISPLAY CESSION.QsPct WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.Risk_ID
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.Risk_ID Dialog-Frame
ON LEAVE OF CESSION.Risk_ID IN FRAME Dialog-Frame /* Risk ID */
DO:
   ASSIGN {&SELF-NAME}.
   FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = CESSION.Class_Code
                   AND RIPTHRSK.Path_Seq   = CESSION.Path_Seq
                   AND RIPTHRSK.Risk_ID    = CESSION.Risk_ID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RIPTHRSK THEN
      ASSIGN LC_RiskID = "*** Not Found ***".
   ELSE
      ASSIGN LC_RiskID = RIPTHRSK.Descr.
   DISPLAY LC_RiskID WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.Risk_No
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.Risk_No Dialog-Frame
ON LEAVE OF CESSION.Risk_No IN FRAME Dialog-Frame /* Risk no */
DO:
   ASSIGN {&SELF-NAME}.
   FIND COBRISK WHERE COBRISK.Class_Code = CESSION.Class_Code 
                  AND COBRISK.Risk_No    = CESSION.Risk_No  NO-LOCK NO-ERROR.
   IF NOT AVAILABLE COBRISK THEN
      ASSIGN LC_RiskNo = "*** Error - Not Found ***".
   ELSE
      ASSIGN LC_RiskNo = COBRISK.Risk_Name.
   DISPLAY LC_RiskNo WITH FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.RI_Ret
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.RI_Ret Dialog-Frame
ON LEAVE OF CESSION.RI_Ret IN FRAME Dialog-Frame /* R/I Retention */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.SAR_Base
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.SAR_Base Dialog-Frame
ON VALUE-CHANGED OF CESSION.SAR_Base IN FRAME Dialog-Frame /* Based on */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} = "1" THEN DO WITH FRAME Dialog-Frame:
      ASSIGN CESSION.Sum_at_Risk = CESSION.Sum_Insured.
      DISPLAY CESSION.Sum_at_Risk.
      DISABLE CESSION.Sum_at_Risk.
   END.
   ELSE DO WITH FRAME Dialog-Frame:
      ENABLE CESSION.Sum_at_Risk.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.SpcFac
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.SpcFac Dialog-Frame
ON VALUE-CHANGED OF CESSION.SpcFac IN FRAME Dialog-Frame /* Special Facultative Cession */
DO:
   ASSIGN {&SELF-NAME}.
   IF {&SELF-NAME} THEN DO WITH FRAME Dialog-Frame:
      DISPLAY CESSION.SpcFacCvrList CESSION.SpcFacNetPrem CESSION.SpcFacSAR.
      ENABLE  CESSION.SpcFacCvrList CESSION.SpcFacNetPrem CESSION.SpcFacSAR.
   END.
   ELSE DO WITH FRAME Dialog-Frame:
      DISABLE CESSION.SpcFacCvrList CESSION.SpcFacNetPrem CESSION.SpcFacSAR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.SpcFacCvrList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.SpcFacCvrList Dialog-Frame
ON LEAVE OF CESSION.SpcFacCvrList IN FRAME Dialog-Frame /* S/Fac.Covers */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.SpcFacNetPrem
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.SpcFacNetPrem Dialog-Frame
ON LEAVE OF CESSION.SpcFacNetPrem IN FRAME Dialog-Frame /* Net Premium */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.SpcFacSAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.SpcFacSAR Dialog-Frame
ON LEAVE OF CESSION.SpcFacSAR IN FRAME Dialog-Frame /* Sum at Risk */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.Sum_at_Risk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.Sum_at_Risk Dialog-Frame
ON LEAVE OF CESSION.Sum_at_Risk IN FRAME Dialog-Frame /* Sum at Risk */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.Sum_Insured
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.Sum_Insured Dialog-Frame
ON LEAVE OF CESSION.Sum_Insured IN FRAME Dialog-Frame /* Sum Insured */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CESSION.UW_Ret
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CESSION.UW_Ret Dialog-Frame
ON LEAVE OF CESSION.UW_Ret IN FRAME Dialog-Frame /* Retention */
DO:
   ASSIGN {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME FAC-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */
IF NOT GL_DEVELOP THEN RETURN "ERROR".

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

   FIND CESSION WHERE RECID(CESSION) = LR_RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
     IF NOT AVAILABLE CESSION THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   FIND POLCOM WHERE POLCOM.Pol_SerNo = CESSION.Pol_SerNo NO-LOCK NO-ERROR.
     IF NOT AVAILABLE POLCOM THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   FIND CURRENCY OF POLCOM NO-LOCK NO-ERROR.
     IF NOT AVAILABLE CURRENCY THEN UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   CREATE T-CESSION.
   BUFFER-COPY   CESSION
            TO T-CESSION.
   ASSIGN LL_Cancel = yes
          CRLF = chr(13) + chr(10).
   RUN enable_UI.
   RUN SetFrame.
   WAIT-FOR CHOOSE OF Btn_OK
         OR CHOOSE OF Btn_Cancel
         OR CHOOSE OF Btn_Copy.
   IF LL_Cancel THEN DO:
      BUFFER-COPY T-CESSION
               TO   CESSION.
   END.
   FIND CESSION WHERE RECID(CESSION) = LR_RECID NO-LOCK NO-ERROR.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ControlCession Dialog-Frame 
PROCEDURE ControlCession :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR LL_Error   AS LOG  NO-UNDO.
DEF VAR LC_Error   AS CHAR NO-UNDO.
DEF VAR LD_TSAR    AS DEC  NO-UNDO.

DO WITH FRAME Dialog-Frame:
   ASSIGN LC_Error = "" LL_Error = no.
   FIND CLOFBUS WHERE CLOFBUS.Class_Code = CESSION.Class_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CLOFBUS THEN DO:
      ASSIGN LC_Error = LC_Error + CRLF + "Invalid Class of Business".
   END.
   ELSE DO:
      FIND COBRISK WHERE COBRISK.Class_Code = CESSION.Class_Code 
                     AND COBRISK.Risk_No    = CESSION.Risk_No  NO-LOCK NO-ERROR.
      IF NOT AVAILABLE COBRISK THEN DO:
         ASSIGN LC_Error = LC_Error + CRLF + "Invalid CoB Risk No".
      END.
      FIND RIPATH WHERE RIPATH.Class_Code = CESSION.Class_Code 
                    AND RIPATH.Path_Seq   = CESSION.Path_Seq NO-LOCK NO-ERROR.
      IF NOT AVAILABLE RIPATH THEN DO:
         ASSIGN LC_Error = LC_Error + CRLF + "Invalid R/I Path".
      END.
      ELSE DO:
         IF RIPATH.Und_Year <> POLCOM.Und_Yr THEN DO:
            IF NOT GL_Develop THEN
               ASSIGN LC_Error = LC_Error + CRLF + "U/Year Differs between R/I Path & Policy".
         END.
         FIND RIPTHRSK WHERE RIPTHRSK.Class_Code = CESSION.Class_Code
                         AND RIPTHRSK.Path_Seq   = CESSION.Path_Seq
                         AND RIPTHRSK.Risk_ID    = CESSION.Risk_ID NO-LOCK NO-ERROR.
         IF NOT AVAILABLE RIPTHRSK THEN DO:
            ASSIGN LC_Error = LC_Error + CRLF + "Invalid R/I Risk ID".
         END.
      END.
   END.
   IF CESSION.Sum_at_Risk <= 0 THEN DO:
      ASSIGN LC_Error = LC_Error + CRLF + "Invalid Sum at Risk!".
   END.
   IF CESSION.Sum_Insured <= 0 THEN DO:
      ASSIGN LC_Error = LC_Error + CRLF + "Invalid Sum Insured!".
   END.
   IF CESSION.Sum_Insured < CESSION.Sum_at_Risk THEN DO:
      ASSIGN LC_Error = LC_Error + CRLF + "Sum Insured < Sum at Risk!".
   END.
   ASSIGN LD_TSAR = CESSION.FacSAR   + CESSION.QsSAR    + 
                    CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] +
                    CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3].
   IF LD_TSAR <> CESSION.Sum_at_Risk THEN DO:
      ASSIGN LC_Error = LC_Error + CRLF + "Invalid SAR Distribution".
   END.
   IF LC_Error <> "" THEN DO:
      LL_Error = yes.
      MESSAGE "Error(s) were Found - Cession Cannot be Saved!" SKIP(1)
              LC_Error SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
   END.
END.
IF LL_Error THEN RETURN "ERROR".
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyFacRecord Dialog-Frame 
PROCEDURE CopyFacRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FAC-COPY-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO FAC-COPY-BLOCK, RETURN "ERROR"
   ON ENDKEY UNDO FAC-COPY-BLOCK, RETURN "ERROR"
   ON STOP   UNDO FAC-COPY-BLOCK, RETURN "ERROR"
   ON QUIT   UNDO FAC-COPY-BLOCK, RETURN "ERROR"
   WITH FRAME Dialog-Frame:
   CREATE B-FACESS.
   BUFFER-COPY   FACESS
            TO B-FACESS
        ASSIGN B-FACESS.CSerNo = 999999999.
   RUN OpenFacQuery.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CopyRecord Dialog-Frame 
PROCEDURE CopyRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
COPY-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO COPY-BLOCK, RETURN "ERROR"
   ON ENDKEY UNDO COPY-BLOCK, RETURN "ERROR"
   ON STOP   UNDO COPY-BLOCK, RETURN "ERROR"
   ON QUIT   UNDO COPY-BLOCK, RETURN "ERROR"
   WITH FRAME Dialog-Frame:
   CREATE B-CESSION.
   BUFFER-COPY   CESSION
            TO B-CESSION
        ASSIGN B-CESSION.CSerNo = 999999999.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DeleteFacRecord Dialog-Frame 
PROCEDURE DeleteFacRecord :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
FAC-DELETE-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO FAC-DELETE-BLOCK, RETURN "ERROR"
   ON ENDKEY UNDO FAC-DELETE-BLOCK, RETURN "ERROR"
   ON STOP   UNDO FAC-DELETE-BLOCK, RETURN "ERROR"
   ON QUIT   UNDO FAC-DELETE-BLOCK, RETURN "ERROR"
   WITH FRAME Dialog-Frame:
   DELETE FACESS.
   RUN OpenFacQuery.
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
  DISPLAY LC_RIPath LC_RiskNo LC_RiskID 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE CESSION THEN 
    DISPLAY CESSION.Product CESSION.Policy_No CESSION.Pol_SerNo CESSION.Class_Code 
          CESSION.Path_Seq CESSION.CSerNo CESSION.Cur_Code CESSION.Rec_Sign 
          CESSION.Risk_No CESSION.EndorsNo CESSION.C_Inception 
          CESSION.Created_on CESSION.C_Expiry CESSION.Risk_ID CESSION.UW_Eval 
          CESSION.UW_Ret CESSION.RI_Ret CESSION.CessStatus CESSION.Rec_Type 
          CESSION.Sum_Insured CESSION.SAR_Base CESSION.ManualCession 
          CESSION.CessNotes CESSION.NetPremium CESSION.Sum_at_Risk 
          CESSION.FacPct CESSION.FacSAR CESSION.QsPct CESSION.QsSAR 
          CESSION.SpcFac CESSION.SnSAR[1] CESSION.SpcFacSAR CESSION.SnSAR[2] 
          CESSION.SpcFacNetPrem CESSION.SnSAR[3] CESSION.SpcFacCvrList 
          CESSION.FoSAR[1] CESSION.FoSAR[2] CESSION.FoSAR[3] CESSION.AccumList 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE CURRENCY THEN 
    DISPLAY CURRENCY.Cur_Short CURRENCY.Cur_Desc 
      WITH FRAME Dialog-Frame.
  IF AVAILABLE POLCOM THEN 
    DISPLAY POLCOM.PolicyName POLCOM.Und_Yr POLCOM.Policy_Seq 
      WITH FRAME Dialog-Frame.
  ENABLE CESSION.Class_Code CESSION.Path_Seq CESSION.CSerNo CESSION.Rec_Sign 
         CESSION.Risk_No CESSION.EndorsNo CESSION.C_Inception 
         CESSION.Created_on CESSION.C_Expiry CESSION.Risk_ID CESSION.UW_Eval 
         CESSION.UW_Ret CESSION.RI_Ret CESSION.CessStatus CESSION.Rec_Type 
         CESSION.Sum_Insured CESSION.SAR_Base CESSION.ManualCession 
         CESSION.CessNotes CESSION.NetPremium CESSION.Sum_at_Risk 
         CESSION.FacPct CESSION.FacSAR CESSION.QsPct CESSION.QsSAR 
         CESSION.SpcFac RECT-29 CESSION.SnSAR[1] CESSION.SpcFacSAR 
         CESSION.SnSAR[2] CESSION.SpcFacNetPrem CESSION.SnSAR[3] 
         CESSION.SpcFacCvrList CESSION.FoSAR[1] CESSION.FoSAR[2] 
         CESSION.FoSAR[3] CESSION.AccumList FAC-BRW Btn_OK Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OpenFacQuery Dialog-Frame 
PROCEDURE OpenFacQuery :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   OPEN QUERY FAC-BRW
          FOR EACH FACESS WHERE FACESS.Pol_SerNo = CESSION.Pol_SerNo SHARE-LOCK,
              EACH PERSONS OF FACESS SHARE-LOCK.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Dialog-Frame 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME Dialog-Frame:
   IF NOT GL_Develop THEN DO:
      DISABLE CESSION.Class_Code  CESSION.Path_Seq      CESSION.CSerNo 
              CESSION.Rec_Sign    CESSION.CessStatus    CESSION.Created_on
              CESSION.SAR_Base    CESSION.UW_Ret        CESSION.RI_Ret 
              CESSION.Sum_at_Risk CESSION.Sum_Insured   
              CESSION.SpcFac      CESSION.SpcFacCvrList CESSION.SpcFacNetPrem 
                                  CESSION.SpcFacSAR. 
      HIDE    CESSION.AccumList.
      ASSIGN LL_Work = CESSION.Rec_Type:DISABLE("Proposal")
             LL_Work = CESSION.Rec_Type:DISABLE("Rejected").
      IF NOT CESSION.ManualCession THEN DO:
         DISABLE {&LIST-6} Btn_OK CESSION.CessNotes.
      END.
   END.
   ELSE DO:
      ENABLE CESSION.Policy_No CESSION.Pol_SerNo.
      DISPLAY Btn_Copy.
      ENABLE  Btn_Copy.
   END.
   IF NOT CESSION.SpcFac THEN DO:
      DISABLE CESSION.SpcFacCvrList CESSION.SpcFacNetPrem CESSION.SpcFacSAR.
   END.
   /* IF CESSION.SAR_Base = "1" THEN DO:
      DISABLE CESSION.Sum_Insured.
   END. */
   CASE CESSION.Rec_Sign:
        WHEN "6" THEN CESSION.NetPremium:LABEL = "Cash Loss".
        WHEN "7" THEN CESSION.NetPremium:LABEL = "Claim Amount".
        WHEN "8" THEN CESSION.NetPremium:LABEL = "Recovery Amount".
        OTHERWISE     CESSION.NetPremium:LABEL = "Net Premium".
   END CASE.
   IF CESSION.Rec_Sign > "3" THEN DO:
      HIDE CESSION.AccumList CESSION.C_Expiry CESSION.C_Inception CESSION.EndorsNo CESSION.RI_Ret 
           CESSION.SAR_Base CESSION.UW_Eval CESSION.UW_Ret.
      /* DISABLE CESSION.Risk_ID CESSION.Risk_No. */
   END.
   IF CESSION.FacPct > 0 THEN DO:
      VIEW Btn_CopyFac Btn_DeleteFac IN FRAME Dialog-Frame.
      ENABLE Btn_CopyFac Btn_DeleteFac WITH FRAME Dialog-Frame.
   END.
   ELSE DO:
      HIDE Btn_CopyFac Btn_DeleteFac IN FRAME Dialog-Frame.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


