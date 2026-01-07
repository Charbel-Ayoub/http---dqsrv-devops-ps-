&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v9r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Main-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Main-Win 
/*------------------------------------------------------------------------
 File       : DetailsOfVehicle .w
 Description:                                                           */

/* ***************************  Definitions  ************************** */

{incl\sysvar.i}
{incl\GetProg.i}

/* PARAMETERS DEFINITIONS:   */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
    DEF INPUT PARAM PI_ClmSerNo     AS INT  NO-UNDO.
    DEF INPUT PARAM PI_VehNo        AS INT  NO-UNDO.
    DEF INPUT PARAM PC_Type         AS CHAR NO-UNDO.
&ELSE
    DEF VAR PI_ClmSerNo  AS INT   NO-UNDO.
    DEF VAR PI_VehNo     AS INT   NO-UNDO.
    DEF VAR PC_Type      AS CHAR  NO-UNDO.
    ASSIGN PI_ClmSerNo = 323857
           PI_VehNo    = 1
           PC_Type     = "V".
&ENDIF

/**/

/* VARIABLES DEFINITIONS    */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Main-Win

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B_Done RECT-176 
&Scoped-Define DISPLAYED-OBJECTS LI_ClaimantNo LC_Brand LC_Color LC_Chassis ~
LC_Plate Li_Year LC_Engine Li_MarketValue LC_Cur Li_Liability LC_Loc ~
LC_LocDesc LC_Name LC_License Li_Age Li_Pin LC_CieName LC_PolicyNo 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-1 LI_ClaimantNo LC_Brand LC_Color LC_Chassis LC_Plate ~
Li_Year LC_Engine Li_MarketValue LC_Cur Li_Liability LC_Loc LC_LocDesc ~
LC_Name LC_License Li_Age Li_Pin LC_CieName LC_PolicyNo 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_Done 
     IMAGE-UP FILE "icons/close_u":U
     IMAGE-DOWN FILE "icons/close_d":U
     IMAGE-INSENSITIVE FILE "icons/close_h":U
     LABEL "Exit":L 
     SIZE 5.6 BY 1.38
     BGCOLOR 8 .

DEFINE VARIABLE LC_Brand AS CHARACTER FORMAT "X(256)":U 
     LABEL "Brand" 
     VIEW-AS FILL-IN 
     SIZE 33 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Chassis AS CHARACTER FORMAT "X(256)":U 
     LABEL "Chassis" 
     VIEW-AS FILL-IN 
     SIZE 33 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_CieName AS CHARACTER FORMAT "X(60)":U 
     VIEW-AS FILL-IN 
     SIZE 54 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Color AS CHARACTER FORMAT "X(256)":U 
     LABEL "Color" 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Cur AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 7.2 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Engine AS CHARACTER FORMAT "X(256)":U 
     LABEL "Engine" 
     VIEW-AS FILL-IN 
     SIZE 33 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_License AS CHARACTER FORMAT "X(256)":U 
     LABEL "License" 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Loc AS CHARACTER FORMAT "X(5)":U 
     LABEL "Location" 
     VIEW-AS FILL-IN 
     SIZE 13.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_LocDesc AS CHARACTER FORMAT "X(60)":U 
     VIEW-AS FILL-IN 
     SIZE 63.6 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Name AS CHARACTER FORMAT "X(256)":U 
     LABEL "Name" 
     VIEW-AS FILL-IN 
     SIZE 43.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Plate AS CHARACTER FORMAT "X(256)":U 
     LABEL "Plate no" 
     VIEW-AS FILL-IN 
     SIZE 23 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_PolicyNo AS CHARACTER FORMAT "X(15)":U 
     LABEL "Policy No" 
     VIEW-AS FILL-IN 
     SIZE 16.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_Age AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Age" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LI_ClaimantNo AS INTEGER FORMAT ">>9":U INITIAL 0 
     LABEL "Vehicle" 
     VIEW-AS FILL-IN 
     SIZE 5 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 8 NO-UNDO.

DEFINE VARIABLE Li_Liability AS INTEGER FORMAT ">>9%":U INITIAL 0 
     LABEL "Liability" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Li_MarketValue AS INTEGER FORMAT ">>>,>>>,>>9":U INITIAL 0 
     LABEL "Market Value" 
     VIEW-AS FILL-IN 
     SIZE 15.8 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Li_Pin AS INTEGER FORMAT ">>>>>>>>":U INITIAL 0 
     LABEL "Pin" 
     VIEW-AS FILL-IN 
     SIZE 13 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE Li_Year AS INTEGER FORMAT ">>>9":U INITIAL 0 
     LABEL "Year" 
     VIEW-AS FILL-IN 
     SIZE 7 BY 1
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-166
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 111.2 BY 1.62.

DEFINE RECTANGLE RECT-170
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 111.2 BY 6.48.

DEFINE RECTANGLE RECT-171
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 111.2 BY 2.24.

DEFINE RECTANGLE RECT-176
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 111.2 BY 1.57.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Main-Win
     B_Done AT ROW 1.33 COL 104.6 HELP
          "Exit this Process"
     LI_ClaimantNo AT ROW 2.95 COL 11.8 COLON-ALIGNED
     LC_Brand AT ROW 4.1 COL 11.8 COLON-ALIGNED
     LC_Color AT ROW 4.1 COL 66.4 COLON-ALIGNED
     LC_Chassis AT ROW 5.19 COL 11.8 COLON-ALIGNED
     LC_Plate AT ROW 5.19 COL 58.4
     Li_Year AT ROW 5.19 COL 101.4 COLON-ALIGNED
     LC_Engine AT ROW 6.29 COL 11.8 COLON-ALIGNED
     Li_MarketValue AT ROW 6.29 COL 66.6 COLON-ALIGNED
     LC_Cur AT ROW 6.29 COL 82.2 COLON-ALIGNED NO-LABEL
     Li_Liability AT ROW 6.29 COL 101.4 COLON-ALIGNED
     LC_Loc AT ROW 7.38 COL 11.8 COLON-ALIGNED
     LC_LocDesc AT ROW 7.38 COL 25.8 COLON-ALIGNED NO-LABEL
     LC_Name AT ROW 9.38 COL 11.8 COLON-ALIGNED
     LC_License AT ROW 9.38 COL 66.4 COLON-ALIGNED
     Li_Age AT ROW 9.38 COL 101.4 COLON-ALIGNED
     Li_Pin AT ROW 11.52 COL 11.8 COLON-ALIGNED
     LC_CieName AT ROW 11.52 COL 25.2 COLON-ALIGNED NO-LABEL
     LC_PolicyNo AT ROW 11.52 COL 91.6 COLON-ALIGNED
     RECT-166 AT ROW 1.19 COL 1.6
     RECT-171 AT ROW 9.1 COL 1.6
     RECT-170 AT ROW 2.71 COL 1.6
     RECT-176 AT ROW 11.24 COL 1.6
     " Driver" VIEW-AS TEXT
          SIZE 7.6 BY .67 AT ROW 8.43 COL 2.2
          BGCOLOR 0 FGCOLOR 15 FONT 4
     "VEHICLE DETAILS" VIEW-AS TEXT
          SIZE 28.8 BY 1.19 AT ROW 1.43 COL 42
          FGCOLOR 1 FONT 23
     " Insurance Company" VIEW-AS TEXT
          SIZE 22.4 BY .67 AT ROW 10.57 COL 2.2
          BGCOLOR 0 FGCOLOR 15 FONT 4
     SPACE(88.59) SKIP(1.70)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Display all vehicle details".


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Main-Win
                                                                        */
ASSIGN 
       FRAME Main-Win:SCROLLABLE       = FALSE
       FRAME Main-Win:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN LC_Brand IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Chassis IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_CieName IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Color IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Cur IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Engine IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_License IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Loc IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_LocDesc IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Name IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LC_Plate IN FRAME Main-Win
   NO-ENABLE ALIGN-L 1                                                  */
/* SETTINGS FOR FILL-IN LC_PolicyNo IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Li_Age IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN LI_ClaimantNo IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Li_Liability IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Li_MarketValue IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Li_Pin IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR FILL-IN Li_Year IN FRAME Main-Win
   NO-ENABLE 1                                                          */
/* SETTINGS FOR RECTANGLE RECT-166 IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-170 IN FRAME Main-Win
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-171 IN FRAME Main-Win
   NO-ENABLE                                                            */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Main-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Win Main-Win
ON END-ERROR OF FRAME Main-Win /* Display all vehicle details */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Win Main-Win
ON GO OF FRAME Main-Win /* Display all vehicle details */
DO:
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Main-Win Main-Win
ON WINDOW-CLOSE OF FRAME Main-Win /* Display all vehicle details */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done Main-Win
ON CHOOSE OF B_Done IN FRAME Main-Win /* Exit */
DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Main-Win 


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
  RUN SetFrame.
  WAIT-FOR CHOOSE OF b_Done.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Main-Win  _DEFAULT-DISABLE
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
  HIDE FRAME Main-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Main-Win  _DEFAULT-ENABLE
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
  DISPLAY LI_ClaimantNo LC_Brand LC_Color LC_Chassis LC_Plate Li_Year LC_Engine 
          Li_MarketValue LC_Cur Li_Liability LC_Loc LC_LocDesc LC_Name 
          LC_License Li_Age Li_Pin LC_CieName LC_PolicyNo 
      WITH FRAME Main-Win.
  ENABLE B_Done RECT-176 
      WITH FRAME Main-Win.
  VIEW FRAME Main-Win.
  {&OPEN-BROWSERS-IN-QUERY-Main-Win}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame Main-Win 
PROCEDURE SetFrame :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME Main-Win:
    
    FIND ClmDetails WHERE ClmDetails.ClaimSerNo   = PI_ClmSerNo
                      AND ClmDetails.ClaimantType = PC_Type
                      AND ClmDetails.ClaimantNo   = PI_VehNo NO-LOCK NO-ERROR.
    IF NOT AVAIL ClmDetails THEN DO:
        MESSAGE "No Claimant Details is available"
            VIEW-AS ALERT-BOX ERROR.
        RETURN "Error".
    END.
              
    FIND Claims WHERE Claims.ClaimSerNo = PI_ClmSerNo NO-LOCK NO-ERROR.
    IF NOT AVAIL Claims THEN RETURN "Error".
                        
    FIND Polcom WHERE Polcom.Pol_SerNo = Claims.Pol_SerNo NO-LOCK NO-ERROR. /*To get the policy's currency*/
    IF NOT AVAIL Polcom THEN RETURN "Error".
                                  
    FIND Currency WHERE Currency.Cur_Code = Polcom.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAIL Currency THEN RETURN "Error".
                                            
    ASSIGN  LI_ClaimantNo  = ClmDetails.ClaimantNo
            LC_Brand       = ClmDetails.Brand
            LC_Color       = ClmDetails.VehColor
            LC_Plate       = ClmDetails.PlateNo
            LC_Chassis     = ClmDetails.ChassisNo 
            Li_Year        = ClmDetails.Year 
            LC_Engine      = ClmDetails.EngineNo 
            Li_MarketValue = ClmDetails.MarketValue
            Li_Liability   = ClmDetails.Liability
            LC_Name        = ClmDetails.DriverName
            LC_License     = ClmDetails.DriverLicense
            Li_Age         = ClmDetails.DriverAge
            LC_Cur         = Currency.Cur_Short /*Currency of Market Value*/
            Li_Pin         = ClmDetails.WhereInsured
            LC_PolicyNo    = ClmDetails.FPolicyNo
            LC_Loc         = ClmDetails.TLLocation.

    FIND Persons WHERE Persons.Pin = Li_Pin NO-LOCK NO-ERROR.
    IF AVAIL Persons THEN 
        ASSIGN LC_CieName = {Incl\FullName.i}.
    
    FIND Codes WHERE Codes.Tbl_Name = "TLLocation" 
                 AND Codes.CODE      = LC_Loc NO-LOCK NO-ERROR.
    IF AVAIL Codes THEN ASSIGN LC_LocDesc = Codes.Eng_Full.
    
    DISP {&List-1}.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

