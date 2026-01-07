&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME MAIN-WIN

/* Temp-Table and Buffer definitions                                    */
DEFINE BUFFER B-PERSONS FOR PERSONS.
DEFINE TEMP-TABLE T-PERSONS LIKE PERSONS.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-WIN 
/* ===========================================================================
         FILE:  root\PersonDE.w
      PURPOSE:  Person Data Entry
       AUTHOR:  Nabil J. Salloum
      CREATED:  October 11, 1995
============================================================================= */

RUN lib\OneWin.p ("Person Record").
IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

CREATE WIDGET-POOL.

/* ========================== Definitions ============================= */

/* DQ-CHANGE:  Define MAIN  Table, Key, WHERE clause, Order etc...
                      CHILD Table, Key, WHERE clause, Order etc...      */

&SCOPED-DEFINE MODULE           PERSONS
/*&SCOPED-DEFINE SUB-MODULE       */

&SCOPED-DEFINE MAIN-TABLE       PERSONS
&SCOPED-DEFINE MAIN-KEY         PERSONS.PIN
&SCOPED-DEFINE PRE-RUN          SetFrame
&SCOPED-DEFINE OWN-WINDOW       WIN-HANDLE

&SCOPED-DEFINE MAIN-VALIDATE    root\PERSONS.VLD
&SCOPED-DEFINE CAPS-LIST        PERSONS.BA_Code, PERSONS.Blood
&SCOPED-DEFINE RETURN-LIST      CB_Education, CB_Entity, CB_Language, CB_Marital, CB_Morality, CB_IDType 
&SCOPED-DEFINE MAIN-DISPLAY     LC_Address In_Date Status_Date ~
 LC_Nationality LC_First_Title LC_Father_Title LC_Family_Title LC_Short_Title PERSONS.PIN ~
 PERSONS.Arab_Name LC_Status LC_Temporary 

{incl\TM-InitX.i}                /* Define/Initialize Template Variables */

/* PARAMETERS DEFINITIONS:                                              */

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF SHARED VAR LL_CanEdit    AS LOG     NO-UNDO.
 DEF SHARED VAR L_Holder      AS LOG     NO-UNDO.
 DEF SHARED VAR L_Insured     AS LOG     NO-UNDO.
 DEF SHARED VAR L_Account     AS LOG     NO-UNDO.
 DEF SHARED VAR L_Relation    AS LOG     NO-UNDO.
 DEF SHARED VAR L_BlackList   AS LOG     NO-UNDO.

 DEF PARAMETER BUFFER PERSONS FOR PERSONS.
 DEF INPUT  PARAMETER P_Action   AS CHAR NO-UNDO.
 DEF INPUT  PARAMETER WIN-HANDLE AS WIDGET-HANDLE NO-UNDO.
 DEF OUTPUT PARAMETER PL_Cancel  AS LOG  NO-UNDO.
&ELSE
 DEF VAR LL_CanEdit   AS LOG  INIT yes    NO-UNDO.
 DEF VAR L_Holder     AS LOG  INIT yes    NO-UNDO.
 DEF VAR L_Insured    AS LOG  INIT yes    NO-UNDO.
 DEF VAR L_Account    AS LOG  INIT yes    NO-UNDO.
 DEF VAR L_Relation   AS LOG  INIT yes    NO-UNDO.
 DEF VAR ENTITY-RECID AS RECID            NO-UNDO.
 DEF VAR P_Action     AS CHAR INIT "Edit" NO-UNDO.
 DEF VAR PL_Cancel    AS LOG              NO-UNDO.
 FIND PERSONS WHERE PERSONS.PIN = 2018 NO-ERROR.
 IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
 ASSIGN ENTITY-RECID = RECID(PERSONS).
&ENDIF

DEFINE BUFFER BUF-ADDRESS FOR ADDRESS.

/* APPLICATION LOCAL VARIABLES:     DQ-CHANGE                           */
DEFINE VARIABLE C_Maiden AS CHARACTER  NO-UNDO.
Def var ADR-RECID        as RECID         no-undo.
Def var LC_GenderPage    as char no-undo.
DEF VAR LC_OldName       AS CHAR NO-UNDO.
DEF VAR LC_NewName       AS CHAR NO-UNDO.
DEF VAR LL_EditID        AS LOG  NO-UNDO.
DEF VAR LL_1stTime       AS LOG  INIT yes NO-UNDO.
DEF VAR LC_OldAction     AS CHAR NO-UNDO.
DEF VAR LL_Save          AS LOG  NO-UNDO.
DEF VAR LC_Action        AS CHAR NO-UNDO.
DEF VAR LC_OrgName       AS CHAR NO-UNDO.
DEF VAR LC_NameNew       AS CHAR NO-UNDO.

DEF VAR lc_arbname      AS CHAR NO-UNDO.
DEF VAR LC_arbfstname   AS CHAR NO-UNDO.
DEF VAR LC_arbfth       AS CHAR NO-UNDO.
DEF VAR LC_arbfml       AS CHAR NO-UNDO.


DEF VAR cIDType AS CHAR NO-UNDO.

DEF VAR cDeployedIn AS CHAR NO-UNDO.
DEF VAR LL_HCP AS LOG NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-FIELDS PERSONS.Per_Title PERSONS.FirstName ~
PERSONS.Maiden PERSONS.Arb_FirstName PERSONS.Arb_Father PERSONS.BirthPlace ~
PERSONS.Nationality PERSONS.Nationality2 PERSONS.Blood PERSONS.BA_Code ~
PERSONS.Mobile PERSONS.Email 
&Scoped-define ENABLED-TABLES PERSONS
&Scoped-define FIRST-ENABLED-TABLE PERSONS
&Scoped-Define ENABLED-OBJECTS B_Address LC_ArbFamily LC_Maiden_Arab ~
CB_Marital CB_IDType CB_Education CB_Language LC_Address CB_Morality B_Done ~
B_Cancel B_HELP B_AddInfo 
&Scoped-Define DISPLAYED-FIELDS PERSONS.PIN PERSONS.Status_Date ~
PERSONS.Per_Title PERSONS.FirstName PERSONS.Father PERSONS.Family ~
PERSONS.Maiden PERSONS.Arb_FirstName PERSONS.Arb_Father PERSONS.Arab_Name ~
PERSONS.In_Date PERSONS.DOB_Day PERSONS.DOB_Month PERSONS.DOB_Year ~
PERSONS.BirthPlace PERSONS.ID_Card PERSONS.Nationality PERSONS.Nationality2 ~
PERSONS.Blood PERSONS.BA_Code PERSONS.Prof_Code PERSONS.Mobile ~
PERSONS.Col_Adr PERSONS.Email 
&Scoped-define DISPLAYED-TABLES PERSONS
&Scoped-define FIRST-DISPLAYED-TABLE PERSONS
&Scoped-Define DISPLAYED-OBJECTS LC_Temporary CB_Entity LC_Status ~
LC_Short_Title LC_First_Title LC_Father_Title LC_Family_Title LC_ArbFamily ~
LC_Maiden_Arab LL_ConvertToArabic CB_Marital CB_IDType LC_Nationality ~
LC_Nationality2 CB_Education CB_Language LC_Activity LC_Address ~
LC_Profession CB_Morality 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */
&Scoped-define List-2 CB_Entity PERSONS.Per_Title PERSONS.FirstName ~
PERSONS.Father PERSONS.Family PERSONS.Maiden PERSONS.Arb_FirstName ~
PERSONS.Arb_Father PERSONS.DOB_Day PERSONS.DOB_Month PERSONS.DOB_Year ~
PERSONS.BirthPlace PERSONS.ID_Card PERSONS.Nationality PERSONS.Nationality2 ~
CB_Language PERSONS.BA_Code PERSONS.Prof_Code PERSONS.Mobile PERSONS.Email ~
CB_Morality 
&Scoped-define List-3 PERDATA.NbrChild PERDATA.AgesList PERDATA.MarriedOn ~
PERDATA.SpouseName PERDATA.Prof_Code PERDATA.BankPIN PERDATA.AnnIncome ~
PERDATA.BankCurrent PERDATA.BankLoan PERDATA.BankSaving PERDATA.FreqTravel ~
PERDATA.Hobbies PERDATA.BusTravel PERDATA.LeisureTravel PERDATA.TravelFreq 

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR MAIN-WIN AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B_AddInfo  NO-FOCUS
     LABEL "More &Information...":L 
     SIZE 21.8 BY 1.14
     FONT 4.

DEFINE BUTTON B_Address  NO-FOCUS
     LABEL "&Addresses...":L 
     SIZE 16.6 BY 1.14
     FONT 4.

DEFINE BUTTON B_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 12.6 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_Done AUTO-GO DEFAULT 
     LABEL "Ok":L 
     SIZE 12.6 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON B_HELP 
     IMAGE-UP FILE "icons/help_u":U
     IMAGE-DOWN FILE "icons/help_d":U
     IMAGE-INSENSITIVE FILE "icons/help_h":U
     LABEL "Help":L 
     SIZE 5.6 BY 1.24.

DEFINE VARIABLE CB_Education AS CHARACTER FORMAT "X(14)":U 
     LABEL "&Education" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "Complementary" 
     DROP-DOWN-LIST
     SIZE 24 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Entity AS CHARACTER FORMAT "X(10)":U 
     LABEL "Entity" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 23.6 BY 1
     FGCOLOR 4  NO-UNDO.

DEFINE VARIABLE CB_IDType AS CHARACTER FORMAT "X(40)":U 
     LABEL "ID Type" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Unknown ID" 
     DROP-DOWN-LIST
     SIZE 20.4 BY 1
     BGCOLOR 14 FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Language AS CHARACTER FORMAT "X(8)":U 
     LABEL "&Language" 
     VIEW-AS COMBO-BOX INNER-LINES 3
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 26.8 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Marital AS CHARACTER FORMAT "X(10)":U 
     LABEL "&Marital" 
     VIEW-AS COMBO-BOX INNER-LINES 6
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 26.8 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE CB_Morality AS CHARACTER FORMAT "X(9)":U 
     LABEL "Mo&rality" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Item 1" 
     DROP-DOWN-LIST
     SIZE 25.2 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE LC_Address AS CHARACTER 
     VIEW-AS EDITOR
     SIZE 57.2 BY 4.62 TOOLTIP "Contact (Collection) Address"
     BGCOLOR 15 FGCOLOR 4 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Activity AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 41 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_ArbFamily AS CHARACTER FORMAT "X(30)" 
     VIEW-AS FILL-IN 
     SIZE 27.8 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4.

DEFINE VARIABLE LC_Family_Title AS CHARACTER FORMAT "X(10)":U 
     VIEW-AS FILL-IN 
     SIZE 18.4 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Father_Title AS CHARACTER FORMAT "X(10)":U 
     VIEW-AS FILL-IN 
     SIZE 18.4 BY 1 NO-UNDO.

DEFINE VARIABLE LC_First_Title AS CHARACTER FORMAT "X(14)":U 
     VIEW-AS FILL-IN 
     SIZE 18.4 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Maiden_Arab AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 29.4 BY 1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Nationality AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 35.8 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Nationality2 AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 39 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Profession AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 41 BY 1
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_Short_Title AS CHARACTER FORMAT "X(12)":U 
     VIEW-AS FILL-IN 
     SIZE 18.4 BY 1 NO-UNDO.

DEFINE VARIABLE LC_Status AS CHARACTER FORMAT "X(12)":U 
     LABEL "Status" 
     VIEW-AS FILL-IN NATIVE 
     SIZE 20.8 BY 1
     BGCOLOR 7 FGCOLOR 14  NO-UNDO.

DEFINE VARIABLE LC_Temporary AS CHARACTER FORMAT "X(11)":U 
     VIEW-AS FILL-IN 
     SIZE 15.2 BY 1
     FGCOLOR 12  NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 124.2 BY 1.57.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 123 BY .19
     BGCOLOR 1 FGCOLOR 1 .

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 123 BY .19
     BGCOLOR 1 FGCOLOR 1 .

DEFINE RECTANGLE RECT-7
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 123 BY .19
     BGCOLOR 1 FGCOLOR 1 .

DEFINE RECTANGLE RECT-8
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 123 BY .19
     BGCOLOR 1 FGCOLOR 1 .

DEFINE RECTANGLE RECT-9
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 66 BY .19
     BGCOLOR 1 FGCOLOR 1 .

DEFINE VARIABLE LL_ConvertToArabic AS LOGICAL INITIAL no 
     LABEL "Convert to Arabic" 
     VIEW-AS TOGGLE-BOX
     SIZE 20.6 BY .81
     FGCOLOR 9 FONT 4 NO-UNDO.

DEFINE BUTTON B_Cancel-More 
     LABEL "Cancel":L 
     SIZE 15.4 BY 1.14
     FONT 4.

DEFINE BUTTON B_OK-More 
     LABEL "OK":L 
     SIZE 15.4 BY 1.14
     FONT 4.

DEFINE VARIABLE LC_BankRef AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 63.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_FullMore AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 93.8 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE VARIABLE LC_SpouseProf AS CHARACTER FORMAT "X(40)":U 
     VIEW-AS FILL-IN NATIVE 
     SIZE 63.2 BY 1.05
     BGCOLOR 7 FGCOLOR 14 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 123 BY .19
     BGCOLOR 1 FGCOLOR 1 .

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 123 BY .19
     BGCOLOR 1 FGCOLOR 1 .

DEFINE RECTANGLE RECT-14
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 123 BY .19
     BGCOLOR 1 FGCOLOR 1 .

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 1 GRAPHIC-EDGE  
     SIZE 123 BY .19
     BGCOLOR 1 FGCOLOR 1 .

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 25 BY 3.24.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 26.8 BY 4.38.

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 94.8 BY 4.38.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MORE-FRAME
     PERSONS.PIN AT ROW 1.24 COL 13.4 COLON-ALIGNED FORMAT "->>>>>>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 13 BY 1.05
          BGCOLOR 7 FGCOLOR 14 
     LC_FullMore AT ROW 1.24 COL 27.4 COLON-ALIGNED NO-LABEL
     PERDATA.NbrChild AT ROW 2.91 COL 44.6 COLON-ALIGNED AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 5.6 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PERDATA.AgesList AT ROW 4.1 COL 44.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 76.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PERDATA.MarriedOn AT ROW 5.24 COL 44.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 14 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     PERDATA.SpouseName AT ROW 6.38 COL 44.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 76.4 BY 1.05
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PERDATA.Prof_Code AT ROW 7.57 COL 44.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Spouse's Profession" FORMAT ">>>>>9"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_SpouseProf AT ROW 7.57 COL 58 COLON-ALIGNED NO-LABEL
     PERDATA.BankPIN AT ROW 9.48 COL 44.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Main Banker PIN"
          VIEW-AS FILL-IN 
          SIZE 13 BY 1.05
          BGCOLOR 15 FGCOLOR 1 
     LC_BankRef AT ROW 9.48 COL 58 COLON-ALIGNED NO-LABEL
     PERDATA.AnnIncome AT ROW 10.14 COL 3.4 NO-LABEL
          VIEW-AS RADIO-SET VERTICAL
          RADIO-BUTTONS 
                    "<$12000", "1":U,
"$12000 - $25000", "2":U,
">$25000", "3":U
          SIZE 21.6 BY 2.38
          FGCOLOR 1 FONT 4
     PERDATA.BankCurrent AT ROW 10.67 COL 60.2
          VIEW-AS TOGGLE-BOX
          SIZE 17.4 BY .62
          FGCOLOR 1 FONT 4
     PERDATA.BankLoan AT ROW 11.38 COL 60.2
          VIEW-AS TOGGLE-BOX
          SIZE 14.2 BY .62
          FGCOLOR 1 FONT 4
     PERDATA.BankSaving AT ROW 12.14 COL 60.2
          VIEW-AS TOGGLE-BOX
          SIZE 16 BY .62
          FGCOLOR 1 FONT 4
     PERDATA.FreqTravel AT ROW 14.14 COL 3.4
          VIEW-AS TOGGLE-BOX
          SIZE 21.4 BY .62
          FGCOLOR 1 FONT 4
     PERDATA.Hobbies AT ROW 14.19 COL 31.6 NO-LABEL
          VIEW-AS EDITOR SCROLLBAR-VERTICAL
          SIZE 91.6 BY 3.67
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PERDATA.BusTravel AT ROW 14.86 COL 3.4
          VIEW-AS TOGGLE-BOX
          SIZE 15.6 BY .62
          FGCOLOR 1 FONT 4
     PERDATA.LeisureTravel AT ROW 15.62 COL 3.4
          VIEW-AS TOGGLE-BOX
          SIZE 12.8 BY .62
          FGCOLOR 1 FONT 4
     PERDATA.TravelFreq AT ROW 16.81 COL 19.8 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Frequency/Year"
          VIEW-AS FILL-IN 
          SIZE 5.4 BY 1.05
          FGCOLOR 1 
     B_OK-More AT ROW 18.81 COL 1.6 HELP
          "Save and Exit"
     B_Cancel-More AT ROW 18.81 COL 21.8
     PERDATA.LastUpdate AT ROW 18.57 COL 83.2 COLON-ALIGNED
           VIEW-AS TEXT 
          SIZE 14 BY .62
          FGCOLOR 0 
     PERDATA.User_No AT ROW 18.57 COL 111.6 COLON-ALIGNED
          LABEL "by User"
           VIEW-AS TEXT 
          SIZE 9.6 BY .62
          FGCOLOR 0 
     RECT-17 AT ROW 9.67 COL 1.8
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1.05
         SIZE 124.6 BY 20.24
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MORE-FRAME
     RECT-12 AT ROW 2.43 COL 1.6
     RECT-19 AT ROW 13.71 COL 29.8
     RECT-18 AT ROW 13.71 COL 1.8
     RECT-13 AT ROW 8.91 COL 1.6
     RECT-14 AT ROW 13.1 COL 1.6
     RECT-15 AT ROW 18.29 COL 1.6
     " Hobbies" VIEW-AS TEXT
          SIZE 9.4 BY .62 AT ROW 13.38 COL 31.2
          FONT 4
     " Travel" VIEW-AS TEXT
          SIZE 8 BY .62 AT ROW 13.38 COL 2.8
          FONT 4
     " Annual Income" VIEW-AS TEXT
          SIZE 15.8 BY .62 AT ROW 9.33 COL 2.8
          FONT 4
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1.05
         SIZE 124.6 BY 20.24
         FONT 8
         TITLE "Person's Additional Information":L.

DEFINE FRAME MAIN-FRAME
     B_Address AT ROW 20.33 COL 51.2 HELP
          "Zoom to Client Addresses"
     PERSONS.PIN AT ROW 1.19 COL 5.4 COLON-ALIGNED
          LABEL "PIN" FORMAT "->>>>>>>9"
          VIEW-AS FILL-IN NATIVE 
          SIZE 12.8 BY 1
          BGCOLOR 7 FGCOLOR 14 
     LC_Temporary AT ROW 1.19 COL 19.4 COLON-ALIGNED NO-LABEL
     CB_Entity AT ROW 1.19 COL 42.6 COLON-ALIGNED HELP
          "Select Entity type"
     LC_Status AT ROW 1.19 COL 83.2 COLON-ALIGNED
     PERSONS.Status_Date AT ROW 1.19 COL 108 COLON-ALIGNED AUTO-RETURN 
          LABEL "at"
          VIEW-AS FILL-IN NATIVE 
          SIZE 15.6 BY 1
          BGCOLOR 7 FGCOLOR 14 
     LC_Short_Title AT ROW 2.62 COL 94 COLON-ALIGNED NO-LABEL
     LC_First_Title AT ROW 2.67 COL 14.2 COLON-ALIGNED NO-LABEL
     LC_Father_Title AT ROW 2.67 COL 42.6 COLON-ALIGNED NO-LABEL
     LC_Family_Title AT ROW 2.67 COL 65.4 COLON-ALIGNED NO-LABEL
     PERSONS.Per_Title AT ROW 3.71 COL 3.2 NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 11.8 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PERSONS.FirstName AT ROW 3.71 COL 14.2 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 27.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PERSONS.Father AT ROW 3.71 COL 42.6 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PERSONS.Family AT ROW 3.71 COL 65.4 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 27.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PERSONS.Maiden AT ROW 3.71 COL 94 COLON-ALIGNED NO-LABEL DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 29.4 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PERSONS.Arb_FirstName AT ROW 4.76 COL 14.2 COLON-ALIGNED
          LABEL "in Arabic"
          VIEW-AS FILL-IN 
          SIZE 27.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PERSONS.Arb_Father AT ROW 4.76 COL 42.6 COLON-ALIGNED NO-LABEL
          VIEW-AS FILL-IN 
          SIZE 21.8 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     LC_ArbFamily AT ROW 4.76 COL 65.4 COLON-ALIGNED NO-LABEL
     LC_Maiden_Arab AT ROW 4.76 COL 94 COLON-ALIGNED NO-LABEL
     PERSONS.Arab_Name AT ROW 5.81 COL 8 DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 65.6 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PERSONS.In_Date AT ROW 5.81 COL 109.4 COLON-ALIGNED
          VIEW-AS FILL-IN NATIVE 
          SIZE 14 BY 1
          BGCOLOR 7 FGCOLOR 14 
     LL_ConvertToArabic AT ROW 5.95 COL 82.2
     PERSONS.DOB_Day AT ROW 7.33 COL 14.2 COLON-ALIGNED AUTO-RETURN 
          LABEL "Birthdate" FORMAT "99/"
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PERSONS.DOB_Month AT ROW 7.33 COL 20.6 COLON-ALIGNED NO-LABEL AUTO-RETURN  FORMAT "99/"
          VIEW-AS FILL-IN 
          SIZE 6 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PERSONS.DOB_Year AT ROW 7.33 COL 27 COLON-ALIGNED NO-LABEL AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 7.4 BY 1
          BGCOLOR 15 FGCOLOR 1 
     PERSONS.BirthPlace AT ROW 7.33 COL 51.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Place of Birth"
          VIEW-AS FILL-IN 
          SIZE 32.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 126.6 BY 20.86
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     CB_Marital AT ROW 7.33 COL 96.8 COLON-ALIGNED HELP
          "Marital Status"
     CB_IDType AT ROW 8.38 COL 14.2 COLON-ALIGNED HELP
          "Enter ID Type"
     PERSONS.ID_Card AT ROW 8.38 COL 51.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Register no" FORMAT "X(30)"
          VIEW-AS FILL-IN 
          SIZE 32.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PERSONS.Nationality AT ROW 9.48 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Nationality"
          VIEW-AS FILL-IN 
          SIZE 7.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_Nationality AT ROW 9.48 COL 22.2 COLON-ALIGNED NO-LABEL
     PERSONS.Nationality2 AT ROW 9.48 COL 76.6 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&2nd Nationality"
          VIEW-AS FILL-IN 
          SIZE 7.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_Nationality2 AT ROW 9.48 COL 84.6 COLON-ALIGNED NO-LABEL
     PERSONS.Blood AT ROW 10.57 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Blood &Type"
          VIEW-AS FILL-IN 
          SIZE 7.2 BY 1
          BGCOLOR 15 FGCOLOR 1 
     CB_Education AT ROW 10.57 COL 51.6 COLON-ALIGNED HELP
          "Select Education Level"
     CB_Language AT ROW 10.57 COL 96.8 COLON-ALIGNED HELP
          "Select Corresponding Language"
     PERSONS.BA_Code AT ROW 13.33 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "Acti&vity"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_Activity AT ROW 13.33 COL 24.6 COLON-ALIGNED NO-LABEL
     LC_Address AT ROW 13.33 COL 68.4 HELP
          "Collection Address" NO-LABEL
     PERSONS.Prof_Code AT ROW 14.38 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "&Profession" FORMAT ">>>>>9"
          VIEW-AS FILL-IN 
          SIZE 10 BY 1
          BGCOLOR 15 FGCOLOR 1 
     LC_Profession AT ROW 14.38 COL 24.6 COLON-ALIGNED NO-LABEL
     PERSONS.Mobile AT ROW 15.81 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          LABEL "M&obile"
          VIEW-AS FILL-IN 
          SIZE 25.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     PERSONS.Col_Adr AT ROW 15.81 COL 59.8 COLON-ALIGNED AUTO-RETURN 
          LABEL " Contact Address" FORMAT "99"
          VIEW-AS FILL-IN NATIVE 
          SIZE 5.6 BY 1
          BGCOLOR 7 FGCOLOR 14 
     PERSONS.Email AT ROW 16.91 COL 14.2 COLON-ALIGNED DEBLANK  AUTO-RETURN 
          VIEW-AS FILL-IN 
          SIZE 51.2 BY 1
          BGCOLOR 15 FGCOLOR 1 FONT 4
     CB_Morality AT ROW 18.38 COL 14.2 COLON-ALIGNED HELP
          "Client Morality"
     B_Done AT ROW 20.33 COL 3.4 HELP
          "Done"
     B_Cancel AT ROW 20.33 COL 16.6 HELP
          "Abort Update & Exit"
     B_HELP AT ROW 20.33 COL 119.4 HELP
          "Help"
     B_AddInfo AT ROW 20.33 COL 68.8 HELP
          "Additional Client Information"
     RECT-1 AT ROW 20.14 COL 2.2
     RECT-11 AT ROW 18.05 COL 1.8
     RECT-9 AT ROW 15.48 COL 1.8
     RECT-7 AT ROW 7 COL 1.2
     RECT-6 AT ROW 2.33 COL 1.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 126.6 BY 20.86
         FONT 8.

/* DEFINE FRAME statement is approaching 4K Bytes.  Breaking it up   */
DEFINE FRAME MAIN-FRAME
     RECT-8 AT ROW 19.76 COL 1
     "Title" VIEW-AS TEXT
          SIZE 5.8 BY .71 AT ROW 2.95 COL 3.2
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 126.6 BY 20.86
         FONT 8.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: WINDOW
   Temp-Tables and Buffers:
      TABLE: B-PERSONS B "?" ? ims PERSONS
      TABLE: T-PERSONS T "?" ? ims PERSONS
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW MAIN-WIN ASSIGN
         HIDDEN             = YES
         TITLE              = "Person Record"
         COLUMN             = 6.2
         ROW                = 6.76
         HEIGHT             = 20.86
         WIDTH              = 126.6
         MAX-HEIGHT         = 25.29
         MAX-WIDTH          = 160
         VIRTUAL-HEIGHT     = 25.29
         VIRTUAL-WIDTH      = 160
         RESIZE             = no
         SCROLL-BARS        = yes
         STATUS-AREA        = yes
         BGCOLOR            = 8
         FGCOLOR            = ?
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR FRAME MAIN-FRAME
                                                                        */
ASSIGN 
       FRAME MAIN-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN PERSONS.Arab_Name IN FRAME MAIN-FRAME
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR FILL-IN PERSONS.Arb_Father IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PERSONS.Arb_FirstName IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PERSONS.BA_Code IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PERSONS.BA_Code:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-TBL:Activity".

/* SETTINGS FOR FILL-IN PERSONS.BirthPlace IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PERSONS.Blood IN FRAME MAIN-FRAME
   EXP-LABEL                                                            */
ASSIGN 
       B_HELP:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "PERSONS-FORM".

ASSIGN 
       CB_Education:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Primary,Complementary,Secondary,Academic,Higher,Unknown|P,C,S,A,H,".

/* SETTINGS FOR COMBO-BOX CB_Entity IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
ASSIGN 
       CB_Entity:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Male,Female,Bank,Insurance,Other Co.,Holding,Joint|M,F,B,I,O,G,J".

ASSIGN 
       CB_IDType:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Unknown ID,Citizenship,Work Permit,Passport,Others|,1,2,3,9".

/* SETTINGS FOR COMBO-BOX CB_Language IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_Language:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "English,French,Arabic|0,1,2".

ASSIGN 
       CB_Marital:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Single,Married,Divorced,Widow(er),Separated,Unknown|1,2,3,4,5,9".

/* SETTINGS FOR COMBO-BOX CB_Morality IN FRAME MAIN-FRAME
   2                                                                    */
ASSIGN 
       CB_Morality:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Normal,VIP,Good,Bad,Very Bad|0,1,2,8,9".

/* SETTINGS FOR FILL-IN PERSONS.Col_Adr IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN PERSONS.DOB_Day IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
/* SETTINGS FOR FILL-IN PERSONS.DOB_Month IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-FORMAT                                               */
/* SETTINGS FOR FILL-IN PERSONS.DOB_Year IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN PERSONS.Email IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PERSONS.Family IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN PERSONS.Father IN FRAME MAIN-FRAME
   NO-ENABLE 2                                                          */
/* SETTINGS FOR FILL-IN PERSONS.FirstName IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PERSONS.ID_Card IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
ASSIGN 
       PERSONS.ID_Card:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-TBL:_COUNTRIES".

/* SETTINGS FOR FILL-IN PERSONS.In_Date IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Activity IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Address:READ-ONLY IN FRAME MAIN-FRAME        = TRUE.

/* SETTINGS FOR FILL-IN LC_Family_Title IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Father_Title IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_First_Title IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Nationality IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Nationality2 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Profession IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Short_Title IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Status IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
ASSIGN 
       LC_Status:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "Normal,Double,Black-Listed,Deceased|0,7,8,9".

/* SETTINGS FOR FILL-IN LC_Temporary IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX LL_ConvertToArabic IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PERSONS.Maiden IN FRAME MAIN-FRAME
   2                                                                    */
/* SETTINGS FOR FILL-IN PERSONS.Mobile IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PERSONS.Nationality IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PERSONS.Nationality:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-TBL:_COUNTRIES".

/* SETTINGS FOR FILL-IN PERSONS.Nationality2 IN FRAME MAIN-FRAME
   2 EXP-LABEL                                                          */
ASSIGN 
       PERSONS.Nationality2:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-TBL:_COUNTRIES".

/* SETTINGS FOR FILL-IN PERSONS.Per_Title IN FRAME MAIN-FRAME
   ALIGN-L 2                                                            */
ASSIGN 
       PERSONS.Per_Title:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-TBL:Title".

/* SETTINGS FOR FILL-IN PERSONS.PIN IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL EXP-FORMAT                                       */
/* SETTINGS FOR FILL-IN PERSONS.Prof_Code IN FRAME MAIN-FRAME
   NO-ENABLE 2 EXP-LABEL EXP-FORMAT                                     */
ASSIGN 
       PERSONS.Prof_Code:PRIVATE-DATA IN FRAME MAIN-FRAME     = 
                "HELP-RUN".

/* SETTINGS FOR RECTANGLE RECT-1 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-11 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-6 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-7 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-8 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-9 IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PERSONS.Status_Date IN FRAME MAIN-FRAME
   NO-ENABLE EXP-LABEL                                                  */
/* SETTINGS FOR FRAME MORE-FRAME
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME MORE-FRAME:HIDDEN           = TRUE
       FRAME MORE-FRAME:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN PERDATA.AgesList IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR RADIO-SET PERDATA.AnnIncome IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX PERDATA.BankCurrent IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX PERDATA.BankLoan IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN PERDATA.BankPIN IN FRAME MORE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR TOGGLE-BOX PERDATA.BankSaving IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX PERDATA.BusTravel IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR TOGGLE-BOX PERDATA.FreqTravel IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR EDITOR PERDATA.Hobbies IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN PERDATA.LastUpdate IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_BankRef IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_FullMore IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_SpouseProf IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR TOGGLE-BOX PERDATA.LeisureTravel IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN PERDATA.MarriedOn IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN PERDATA.NbrChild IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN PERSONS.PIN IN FRAME MORE-FRAME
   NO-ENABLE EXP-FORMAT                                                 */
/* SETTINGS FOR FILL-IN PERDATA.Prof_Code IN FRAME MORE-FRAME
   3 EXP-LABEL EXP-FORMAT                                               */
/* SETTINGS FOR RECTANGLE RECT-12 IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-17 IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-18 IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-19 IN FRAME MORE-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN PERDATA.SpouseName IN FRAME MORE-FRAME
   3                                                                    */
/* SETTINGS FOR FILL-IN PERDATA.TravelFreq IN FRAME MORE-FRAME
   3 EXP-LABEL                                                          */
/* SETTINGS FOR FILL-IN PERDATA.User_No IN FRAME MORE-FRAME
   NO-ENABLE EXP-LABEL                                                  */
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

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME MORE-FRAME
/* Query rebuild information for FRAME MORE-FRAME
     _Options          = "NO-LOCK KEEP-EMPTY"
     _Query            is NOT OPENED
*/  /* FRAME MORE-FRAME */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-WIN
ON HELP OF FRAME MAIN-FRAME
DO:
  RUN help\AppHelp.p (B_Help:PRIVATE-DATA).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME MORE-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MORE-FRAME MAIN-WIN
ON END-ERROR OF FRAME MORE-FRAME /* Person's Additional Information */
DO:
   APPLY "CHOOSE" TO B_OK-More.
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MORE-FRAME
&Scoped-define SELF-NAME PERDATA.AgesList
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERDATA.AgesList MAIN-WIN
ON LEAVE OF PERDATA.AgesList IN FRAME MORE-FRAME /* Ages List */
DO:
   IF PERDATA.AgesList:SCREEN-VALUE <> "" AND 
      (NUM-ENTRIES(PERDATA.AgesList:SCREEN-VALUE) <> 
       INTEGER(PERDATA.NbrChild:SCREEN-VALUE)) THEN 
      MESSAGE "Nbr. of Children does not match Nbr. of Ages" SKIP(1)
              "Please enter a Comma-Seperated List of" PERDATA.NbrChild:SCREEN-VALUE "Ages!" SKIP(1) 
              "This is Just a Warning." SKIP(1)
         VIEW-AS ALERT-BOX WARNING
           IN WINDOW MAIN-WIN.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PERSONS.Arab_Name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Arab_Name MAIN-WIN
ON LEAVE OF PERSONS.Arab_Name IN FRAME MAIN-FRAME /* Arabic */
DO:
   Assign {&SELF-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.Arb_Father
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Arb_Father MAIN-WIN
ON LEAVE OF PERSONS.Arb_Father IN FRAME MAIN-FRAME /* Father (Arabic) */
DO:
   ASSIGN {&SELF-NAME} 
          PERSONS.Arab_Name:SCREEN-VALUE = "".
   IF persons.maiden = "" THEN
        ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName + " " + PERSONS.Arb_Father + " " + LC_ArbFamily.
   ELSE DO:
       IF persons.gender = "F" THEN
         ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName + " " + LC_Maiden_Arab + " " + LC_ArbFamily.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.Arb_FirstName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Arb_FirstName MAIN-WIN
ON LEAVE OF PERSONS.Arb_FirstName IN FRAME MAIN-FRAME /* in Arabic */
DO:
   ASSIGN {&SELF-NAME}
          PERSONS.Arab_Name:SCREEN-VALUE = "".
   IF LOOKUP (PERSONS.GENDER,"M,F") > 0 THEN DO:
    IF persons.maiden = "" THEN 
      ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName + " " + PERSONS.Arb_Father + " " + LC_ArbFamily.
    ELSE ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName + " " + LC_Maiden_Arab + " " + LC_ArbFamily.
   END.
   ELSE DO:
      ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName. 
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MORE-FRAME
&Scoped-define SELF-NAME PERDATA.BankPIN
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERDATA.BankPIN MAIN-WIN
ON HELP OF PERDATA.BankPIN IN FRAME MORE-FRAME /* Main Banker PIN */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_BankRef
  &SCOPED-DEFINE DISPLAY-MSG       yes
  &SCOPED-DEFINE DEF-FILTER        "B"
  {incl\PINHelp.i}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERDATA.BankPIN MAIN-WIN
ON LEAVE OF PERDATA.BankPIN IN FRAME MORE-FRAME /* Main Banker PIN */
DO:
   IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = 0
   THEN ASSIGN LC_BankRef:SCREEN-VALUE = ""
               PERDATA.BankCurrent:SCREEN-VALUE = "no"
               PERDATA.BankLoan:SCREEN-VALUE    = "no"
               PERDATA.BankSaving:SCREEN-VALUE  = "no"
               PERDATA.BankCurrent:SENSITIVE    = no
               PERDATA.BankLoan:SENSITIVE       = no
               PERDATA.BankSaving:SENSITIVE     = no
               PERDATA.BankCurrent              = no
               PERDATA.BankLoan                 = no
               PERDATA.BankSaving               = no.
   ELSE DO:
     FIND MAIN-BUFFER WHERE MAIN-BUFFER.PIN = PERDATA.BankPIN NO-LOCK NO-ERROR.
     IF AVAILABLE MAIN-BUFFER THEN DO:
        LC_BankRef:SCREEN-VALUE = MAIN-BUFFER.Maiden.
        IF MAIN-BUFFER.Gender <> "B" THEN 
           {incl\MsgRNA.i "PR6002"}
        ASSIGN PERDATA.BankCurrent:SENSITIVE    = yes
               PERDATA.BankLoan:SENSITIVE       = yes
               PERDATA.BankSaving:SENSITIVE     = yes.
     END.
     ELSE DO:
        LC_BankRef:SCREEN-VALUE = "*** Error ***".
        APPLY "HELP" TO SELF.
        RETURN NO-APPLY.
     END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PERSONS.BA_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.BA_Code MAIN-WIN
ON HELP OF PERSONS.BA_Code IN FRAME MAIN-FRAME /* Activity */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Activity
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.BA_Code MAIN-WIN
ON LEAVE OF PERSONS.BA_Code IN FRAME MAIN-FRAME /* Activity */
DO:
  &SCOPED-DEFINE TABLE-NAME        "Activity"
  &SCOPED-DEFINE DESC-FIELD        LC_Activity
  &SCOPED-DEFINE DISPLAY-MSG       yes
  {incl\CodeLeav.i}
  IF {&SELF-NAME}:SCREEN-VALUE = "6500" OR
     {&SELF-NAME}:SCREEN-VALUE = "6600" THEN
     {incl\MsgRNA.i "IN1001"}
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.Blood
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Blood MAIN-WIN
ON LEAVE OF PERSONS.Blood IN FRAME MAIN-FRAME /* Blood Type */
DO:
  ASSIGN {&SELF-NAME}.
  IF LOOKUP({&SELF-NAME}, "A+,A-,B+,B-,O+,O-,AB+,AB-,,") = 0 THEN DO:
     MESSAGE "Invalid Blood Type!" SKIP(1)
             "Valid Values are: A+ A- B+ B- O+ O- AB+ AB-" SKIP
             "Plus of Course, the Empty Value for Unknown." SKIP(1)
        VIEW-AS ALERT-BOX ERROR
          IN WINDOW MAIN-WIN.
     RETURN NO-APPLY.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_AddInfo
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_AddInfo MAIN-WIN
ON CHOOSE OF B_AddInfo IN FRAME MAIN-FRAME /* More Information... */
DO:
   ASSIGN LC_OldAction = LC_Action.
   IF LC_Action = "Edit" OR LC_Action = "Add" THEN DO:
      ASSIGN {&LIST-2}
             {incl\GetCombo.i Persons.Marital   CB_Marital}
             LC_FullMore = {incl\FullName.i}.
      RUN Edit-MoreInfo.
   END.
   ELSE RUN View-MoreInfo.
   LC_Action = LC_OldAction.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Address
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Address MAIN-WIN
ON CHOOSE OF B_Address IN FRAME MAIN-FRAME /* Addresses... */
DO:
   DEF VAR LH_CALLED   AS HANDLE         NO-UNDO.
   ASSIGN FRAME MAIN-FRAME:SENSITIVE = no
          FRAME MAIN-FRAME:VISIBLE   = no.

   IF LC_ACTION = "Add" OR LC_Action = "Edit" THEN
      ASSIGN {&LIST-2}.
      
   RUN root\address.w(ADR-RECID, MAIN-WIN, yes).
   ASSIGN FRAME MAIN-FRAME:VISIBLE   = yes
          FRAME MAIN-FRAME:SENSITIVE = yes
          LL_HELP                    = no.
   RUN Read_Address.
   ASSIGN PERSONS.Col_Adr:SCREEN-VALUE = STRING(PERSONS.Col_Adr,"99")
          LC_Address:SCREEN-VALUE      = LC_Address.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel MAIN-WIN
ON CHOOSE OF B_Cancel IN FRAME MAIN-FRAME /* Cancel */
DO:
  ASSIGN PL_Cancel = yes.
   IF LC_Action = "Edit" THEN DO:
      ASSIGN  lc_arbname    = ""
              LC_arbfstname = ""
              LC_arbfth     = ""
              LC_arbfml     = ""
              PERSONS.Arab_Name      = lc_arbname     
              PERSONS.Arb_FirstName  = LC_arbfstname
              PERSONS.Arb_Father     = LC_arbfth    
              PERSONS.Arb_Family     = LC_arbfml    .  



       BUFFER-COPY T-PERSONS
               TO PERSONS.
  END.
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MORE-FRAME
&Scoped-define SELF-NAME B_Cancel-More
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Cancel-More MAIN-WIN
ON CHOOSE OF B_Cancel-More IN FRAME MORE-FRAME /* Cancel */
DO:
  ASSIGN LL_Save = no.
  APPLY "CHOOSE" TO B_OK-More.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME B_Done
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON CHOOSE OF B_Done IN FRAME MAIN-FRAME /* Ok */
DO:
   IF LC_Action <> "View" THEN DO WITH FRAME MAIN-FRAME:
     {root\PERSONS.VLD}
     RUN AFTER-EDIT.      /* Build Word_Index */
     RUN Find_Entity.
     IF RETURN-VALUE = "ERROR" THEN DO:
        IF LC_Action = "Add" THEN DO:
           MESSAGE "Entity Not Created" SKIP(1)
              VIEW-AS ALERT-BOX WARNING.
           RETURN NO-APPLY.
        END.
     END.
     ELSE DO:
        ASSIGN PL_Cancel = no.
        IF LC_Action = "Add" THEN DO:
           RUN AFTER-ADD.
           IF RETURN-VALUE = "ERROR" THEN
              ASSIGN PL_Cancel = yes.
        END.
     END.
     IF LC_Action = "Edit" AND
        LC_NewName <> LC_OldName THEN DO:
        LC_Work = "Name of PIN: " + TRIM(STRING(PERSONS.PIN,">>>>>>>>9")) +
                  " was Changed from: [" + LC_OrgName + "]  to: [" + LC_NameNew + "]".
        RUN DBSysLog IN DQ-LIB1 ("CFM","NameChange",20,LC_Work).
     END.
  END.
  APPLY "CLOSE" TO THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_Done MAIN-WIN
ON ENTRY OF B_Done IN FRAME MAIN-FRAME /* Ok */
DO:
   /* IF LC_Action = "View" THEN RUN SetView. */
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B_HELP
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_HELP MAIN-WIN
ON CHOOSE OF B_HELP IN FRAME MAIN-FRAME /* Help */
DO:
   {incl\OnHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MORE-FRAME
&Scoped-define SELF-NAME B_OK-More
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B_OK-More MAIN-WIN
ON CHOOSE OF B_OK-More IN FRAME MORE-FRAME /* OK */
DO:
   IF LL_Save THEN DO:
      ASSIGN {&LIST-3}
             PERDATA.NbrChild = NUM-ENTRIES(PERDATA.AgesList).
      FIND PERDATA WHERE PERDATA.PIN = PERSONS.PIN NO-LOCK NO-ERROR.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME CB_Entity
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Entity MAIN-WIN
ON ENTRY OF CB_Entity IN FRAME MAIN-FRAME /* Entity */
DO:
   ASSIGN CB_Entity:INNER-LINES = 7.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Entity MAIN-WIN
ON VALUE-CHANGED OF CB_Entity IN FRAME MAIN-FRAME /* Entity */
DO:
  DEF VAR LC_Code AS CHAR NO-UNDO.
  {incl\GetCombo.i LC_Code CB_Entity}.
  IF LC_Action = "Edit" AND 
     PERSONS.Gender <> LC_Code THEN DO:
     IF NOT GL_Develop AND
        (L_Relation OR L_Account OR L_Holder OR L_Insured) THEN DO:
        IF PERSONS.Gender = "O" AND
           INDEX("IB", LC_Code) > 0 THEN DO:
        END.
        ELSE DO:
          IF (INDEX("MF", PERSONS.Gender ) > 0 AND
               INDEX("MF", LC_Code        ) = 0)     OR
              (INDEX("MF", PERSONS.Gender ) = 0 AND
               INDEX("MF", LC_Code        ) > 0)     OR
              (INDEX("IBJ", PERSONS.Gender) > 0)     OR
              (INDEX("IBJ", LC_Code       ) > 0) THEN DO:
              RUN AppMsg IN DQ-LIB1 ("GN0311", "E", OUTPUT LC_WORK).
              {incl\SetCombo.i PERSONS.Gender CB_Entity}.
              DISPLAY CB_Entity
                 WITH FRAME MAIN-FRAME.
              RETURN NO-APPLY.
           END.
        END.
     END.
     ASSIGN PERSONS.Gender = LC_Code. 
  END.
  ELSE DO:
     LC_GenderPage = LC_Code.
     IF LC_Action = "Add" THEN
        ASSIGN PERSONS.Gender = LC_Code.
  END.  
  ASSIGN CB_Entity
         LC_GenderPage  = PERSONS.Gender.
  RUN Set_Page.
  IF lc_action = "edit" then RUN clr_fld.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_IDType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_IDType MAIN-WIN
ON VALUE-CHANGED OF CB_IDType IN FRAME MAIN-FRAME /* ID Type */
DO:
   {incl\GetCombo.i cIDType   CB_IDType}.
   IF cIDType = "" THEN DO:
      ASSIGN PERSONS.ID_Card:SCREEN-VALUE = ""
             PERSONS.ID_Card:SENSITIVE = no
             PERSONS.ID_Card:LABEL = "ID#"
             PERSONS.ID_Card:TOOLTIP = "".
   END.
   ELSE DO:
      CASE cIDType:
           WHEN "1" THEN ASSIGN PERSONS.ID_Card:HELP = "Enter Citizenship# (HAFIZA#)"
                                PERSONS.ID_Card:FORMAT = "X(12)"
                                PERSONS.ID_Card:LABEL = "Citizenship"
                                PERSONS.ID_Card:TOOLTIP = "Citizenship or HAFIZA#".
           WHEN "2" THEN ASSIGN PERSONS.ID_Card:HELP = "Enter Work Permit# (IQAMA#)"
                                PERSONS.ID_Card:FORMAT = "X(30)"
                                PERSONS.ID_Card:LABEL = "Work Permit"
                                PERSONS.ID_Card:TOOLTIP = "Work Permit or IQAMA#".
           WHEN "3" THEN ASSIGN PERSONS.ID_Card:HELP = "Enter Passport# as: CCC-39879287398 where CCC is the Issuing Country Code"
                                PERSONS.ID_Card:FORMAT = "X(28)"
                                PERSONS.ID_Card:LABEL = "Passport no"
                                PERSONS.ID_Card:TOOLTIP = "Passport#".
           WHEN "9" THEN ASSIGN PERSONS.ID_Card:HELP = "Enter Other IDs, as: X(30)"
                                PERSONS.ID_Card:FORMAT = "X(30)"
                                PERSONS.ID_Card:LABEL = "Other ID#"
                                PERSONS.ID_Card:TOOLTIP = "Other ID#".
      END CASE.
      ASSIGN PERSONS.ID_Card:SENSITIVE = yes.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME CB_Marital
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL CB_Marital MAIN-WIN
ON VALUE-CHANGED OF CB_Marital IN FRAME MAIN-FRAME /* Marital */
DO:
   IF INDEX("MF", PERSONS.Gender) > 0 THEN DO:
      IF CB_Marital:SCREEN-VALUE = "single" AND persons.Maiden <> ""  THEN
          MESSAGE "This person is Single! Please check the Maiden value."
          VIEW-AS ALERT-BOX .
   END.
     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.DOB_Day
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.DOB_Day MAIN-WIN
ON LEAVE OF PERSONS.DOB_Day IN FRAME MAIN-FRAME /* Birthdate */
DO:
   Assign {&SELF-NAME}.
   IF {&SELF-NAME} > 31 THEN
      {incl\MsgRNA.i "GN9401"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.DOB_Month
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.DOB_Month MAIN-WIN
ON LEAVE OF PERSONS.DOB_Month IN FRAME MAIN-FRAME /* Month */
DO:
   Assign {&SELF-NAME}
          LI_WORK = IF PERSONS.DOB_Day > 0 THEN 1 ELSE 0.
   IF {&SELF-NAME} < LI_WORK OR {&SELF-NAME} > 12 THEN 
      {incl\MsgRNA.i "GN9402"}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.DOB_Year
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.DOB_Year MAIN-WIN
ON LEAVE OF PERSONS.DOB_Year IN FRAME MAIN-FRAME /* Year */
DO:
   DEF VAR LD_Date AS DATE NO-UNDO.
   Assign {&SELF-NAME}.
   IF {&SELF-NAME} > 0 THEN DO:
      IF {&SELF-NAME} < 100 THEN DO:
         {&SELF-NAME} = {&SELF-NAME} + 1900.
         DISPLAY {&SELF-NAME} 
            WITH FRAME MAIN-FRAME.
      END.
   END.
   ELSE DO:
      IF PERSONS.DOB_Month > 0 OR PERSONS.DOB_Day > 0 THEN
         {incl\MsgRNA.i "GN9403"}
   END.
   IF PERSONS.DOB_Day > 0 AND
      PERSONS.DOB_Month > 0 AND
      PERSONS.DOB_Year > 0 THEN DO:
      LD_DATE = DATE(PERSONS.DOB_Month, PERSONS.DOB_Day, PERSONS.DOB_Year).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.Family
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Family MAIN-WIN
ON LEAVE OF PERSONS.Family IN FRAME MAIN-FRAME /* Family */
DO:
    DEF VAR LC_OLFAMILY AS CHAR NO-UNDO.
    DO WITH FRAME MAIN-FRAME:
        ASSIGN LC_OLFAMILY = {&SELF-NAME}
               PERSONS.FirstName
               PERSONS.Father
               PERSONS.Family
               LC_ArbFamily.
        RUN lib\Proper.p (INPUT-OUTPUT {&SELF-NAME}).
        DISPLAY {&SELF-NAME}.
        IF LL_ConvertToArabic AND
           ({&SELF-NAME} <> "" AND LC_ArbFAMILY:SCREEN-VALUE = "" )  THEN DO:
            RUN CHK_ANAME({&SELF-NAME},yes,"VIEW",input-output LC_ArbFamily).
            IF RETURN-VALUE <> "" THEN RETURN "ERROR".
            ASSIGN LC_ArbFamily:SCREEN-VALUE      = LC_ArbFamily 
                   PERSONS.Arab_Name:SCREEN-VALUE = "".
                   /*PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + 
                                                    PERSONS.Arb_Father:SCREEN-VALUE + " " + LC_ArbFamily .*/
           IF persons.maiden = "" THEN
              ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + PERSONS.Arb_Father:SCREEN-VALUE + " " + LC_ArbFamily:SCREEN-VALUE.
           ELSE DO:
              IF persons.gender = "F" THEN
                 ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + LC_Maiden_Arab:SCREEN-VALUE + " " + LC_ArbFamily:SCREEN-VALUE.
           END.
        END.
                                                   
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.Father
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Father MAIN-WIN
ON LEAVE OF PERSONS.Father IN FRAME MAIN-FRAME /* Father */
DO:
    DEF VAR LC_OLFATHER AS CHAR NO-UNDO.
    DO WITH FRAME MAIN-FRAME:  
        Assign LC_OLFATHER = {&SELF-NAME}
               {&SELF-NAME}.
        RUN lib\Proper.p (INPUT-OUTPUT {&SELF-NAME}).
        DISPLAY {&SELF-NAME}.
        IF LL_ConvertToArabic AND
           ({&SELF-NAME} <> "" AND PERSONS.Arb_FATHER:SCREEN-VALUE = "" ) THEN DO:
            RUN CHK_ANAME({&SELF-NAME},yes,"VIEW",input-output PERSONS.Arb_FATHER).
            IF RETURN-VALUE <> "" THEN RETURN "ERROR".
            ASSIGN PERSONS.Arb_Father:SCREEN-VALUE = PERSONS.Arb_FATHER
                   PERSONS.Arab_Name:SCREEN-VALUE = "".
                   /*PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + 
                                                    PERSONS.Arb_Father:SCREEN-VALUE + " " + 
                                                    LC_ArbFamily.*/
            
            IF persons.maiden = "" THEN 
               ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + PERSONS.Arb_Father:SCREEN-VALUE + " " + LC_ArbFamily:SCREEN-VALUE.
            ELSE DO:
                IF persons.gender = "F" THEN ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + LC_Maiden_Arab:SCREEN-VALUE + " " + LC_ArbFamily:SCREEN-VALUE.
            END.
 
        END.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.FirstName
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.FirstName MAIN-WIN
ON LEAVE OF PERSONS.FirstName IN FRAME MAIN-FRAME /* First Name */
DO:
    DEF VAR LC_OLFNAME  AS CHAR NO-UNDO.
        
    DO WITH FRAME MAIN-FRAME: 
        ASSIGN LC_OLFNAME = {&SELF-NAME}
               {&SELF-NAME}.
        {incl\NotEmpty.i}
        RUN lib\Proper.p (INPUT-OUTPUT {&SELF-NAME}).
        DISPLAY {&SELF-NAME}. 
        IF LL_ConvertToArabic AND
           ({&SELF-NAME} <> "" AND PERSONS.Arb_FirstName:SCREEN-VALUE = "" )  THEN DO:
            RUN CHK_ANAME({&SELF-NAME},yes,"VIEW",input-output PERSONS.Arb_FirstName).
            IF RETURN-VALUE <> "" THEN RETURN "ERROR".
            ASSIGN PERSONS.Arb_FirstName:SCREEN-VALUE = PERSONS.Arb_FirstName
                   PERSONS.Arab_Name:SCREEN-VALUE = "".
           /* IF LOOKUP(PERSONS.GENDER,"M,F") > 0 THEN ASSIGN  PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + 
                                                                                              PERSONS.Arb_Father:SCREEN-VALUE + " " + 
                                                                                              LC_ArbFamily.
            ELSE ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE.*/
            IF LOOKUP (PERSONS.GENDER,"M,F") > 0 THEN DO:
              IF persons.maiden = "" THEN 
                 ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + PERSONS.Arb_Father:SCREEN-VALUE + " " + LC_ArbFamily:SCREEN-VALUE.
              ELSE ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + LC_Maiden_Arab:SCREEN-VALUE + " " + LC_ArbFamily:SCREEN-VALUE.
            END.
            ELSE DO:
               ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE. 
            END.
        END.
    END. 
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.ID_Card
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.ID_Card MAIN-WIN
ON HELP OF PERSONS.ID_Card IN FRAME MAIN-FRAME /* Register no */
DO:
   

DEF VAR cWork AS CHAR NO-UNDO.
   IF cIDType <> "3" THEN RETURN NO-APPLY.
   cWork = PERSONS.ID_Card:SCREEN-VALUE.
   {incl\CodeHelp.i}
   IF cWork <> "" THEN DO:
      IF NUM-ENTRIES(cWork, "-") > 1 THEN
         PERSONS.ID_Card:SCREEN-VALUE = PERSONS.ID_Card:SCREEN-VALUE + "-" +
                                        ENTRY(2,cWork,"-").
      ELSE
         PERSONS.ID_Card:SCREEN-VALUE = PERSONS.ID_Card:SCREEN-VALUE + "-" + cWork.
   END.
   ELSE DO:
      PERSONS.ID_Card:SCREEN-VALUE = PERSONS.ID_Card:SCREEN-VALUE + "-".
   END.
   APPLY "END" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.ID_Card MAIN-WIN
ON LEAVE OF PERSONS.ID_Card IN FRAME MAIN-FRAME /* Register no */
DO:
  IF {&SELF-NAME}:SCREEN-VALUE <> "" THEN DO:
      ASSIGN LC_Work = {&SELF-NAME}:SCREEN-VALUE.
      RUN ValidateID.
      IF RETURN-VALUE <> "" THEN DO:
         IF RETURN-VALUE = "ERROR" THEN DO:
            MESSAGE "Invalid Value[" LC_Work "] for:" CB_IDType:SCREEN-VALUE SKIP(1)
                    "Please use the following Format:" {&SELF-NAME}:FORMAT SKIP(1)
                    "Try again to" {&SELF-NAME}:HELP SKIP(1)
               VIEW-AS ALERT-BOX ERROR.
         END.
         RETURN NO-APPLY.
      END.
   END.
   ELSE DO:
      ASSIGN CB_IDType = "Unknown ID"
             CB_IDType:SCREEN-VALUE = "Unknown ID".
      APPLY "VALUE-CHANGED" TO CB_IDType.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Address
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Address MAIN-WIN
ON RETURN OF LC_Address IN FRAME MAIN-FRAME
DO:
   APPLY "TAB" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Address MAIN-WIN
ON RIGHT-MOUSE-CLICK OF LC_Address IN FRAME MAIN-FRAME
DO:
   IF GL_Develop THEN DO:
      MESSAGE PERSONS.Word_index SKIP(1)
        
 VIEW-AS ALERT-BOX INFORMATION
        TITLE "Word Index...".
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_ArbFamily
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_ArbFamily MAIN-WIN
ON LEAVE OF LC_ArbFamily IN FRAME MAIN-FRAME
DO:
    ASSIGN LC_ArbFamily
           PERSONS.Arab_Name:SCREEN-VALUE = ""
           PERSONS.Arb_Family = LC_ArbFamily + "|" + LC_Maiden_Arab.
    IF persons.maiden = "" THEN
        ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName + " " + PERSONS.Arb_Father + " " + LC_ArbFamily.
    ELSE DO:
        IF persons.gender = "F" THEN
           ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName + " " + LC_Maiden_Arab + " " + LC_ArbFamily.
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Maiden_Arab
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Maiden_Arab MAIN-WIN
ON LEAVE OF LC_Maiden_Arab IN FRAME MAIN-FRAME
DO:
    ASSIGN LC_Maiden_Arab
           PERSONS.Arab_Name:SCREEN-VALUE = ""
           PERSONS.Arb_Family = LC_ArbFamily + "|" + LC_Maiden_Arab.
    IF persons.maiden = "" THEN
        ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName + " " + PERSONS.Arb_Father + " " + LC_ArbFamily.
    ELSE DO: 
         IF persons.gender = "F" THEN
           ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName + " " + LC_Maiden_Arab + " " + LC_ArbFamily.
    END.
     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LL_ConvertToArabic
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LL_ConvertToArabic MAIN-WIN
ON VALUE-CHANGED OF LL_ConvertToArabic IN FRAME MAIN-FRAME /* Convert to Arabic */
DO:
   {incl\NoChgTB.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.Maiden
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Maiden MAIN-WIN
ON LEAVE OF PERSONS.Maiden IN FRAME MAIN-FRAME /* Maiden */
DO:
  /* ASSIGN {&SELF-NAME}.
   RUN lib\Proper.p (INPUT-OUTPUT {&SELF-NAME}).
   DISPLAY {&SELF-NAME}
      WITH FRAME MAIN-FRAME.
*/

    DEF VAR LC_OLMaiden AS CHAR NO-UNDO.
    DO WITH FRAME MAIN-FRAME:
        ASSIGN LC_OLMaiden = {&SELF-NAME}
               {&SELF-NAME}
               PERSONS.FirstName
               PERSONS.Father
               PERSONS.Family
               LC_Maiden_Arab.
        RUN lib\Proper.p (INPUT-OUTPUT {&SELF-NAME}).
        DISPLAY {&SELF-NAME}.
        IF LL_ConvertToArabic AND
           ({&SELF-NAME} <> "" AND LC_Maiden_Arab:SCREEN-VALUE = "" )  THEN DO:
            RUN CHK_ANAME({&SELF-NAME},yes,"VIEW",input-output LC_Maiden_Arab).
            IF RETURN-VALUE <> "" THEN RETURN "ERROR".
            ASSIGN LC_Maiden_Arab:SCREEN-VALUE      = LC_Maiden_Arab
                   PERSONS.Arab_Name:SCREEN-VALUE = "".
                  /* PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + 
                                                    PERSONS.Arb_Father:SCREEN-VALUE + " " + LC_ArbFamily .*/
            IF persons.maiden = "" THEN
               ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + PERSONS.Arb_Father:SCREEN-VALUE + " " + LC_ArbFamily:SCREEN-VALUE.
            ELSE DO:
               IF persons.gender = "F" THEN
                  ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName:SCREEN-VALUE + " " + LC_Maiden_Arab:SCREEN-VALUE + " " + LC_ArbFamily:SCREEN-VALUE.
            END.
        END.
                                                   
    END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MORE-FRAME
&Scoped-define SELF-NAME PERDATA.MarriedOn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERDATA.MarriedOn MAIN-WIN
ON LEAVE OF PERDATA.MarriedOn IN FRAME MORE-FRAME /* Married on */
DO:
   IF {&SELF-NAME}:SCREEN-VALUE = ?  OR
      {&SELF-NAME}:SCREEN-VALUE = "" OR
      {&SELF-NAME}:SCREEN-VALUE = "  /  /" THEN
      ASSIGN PERDATA.Prof_Code:SCREEN-VALUE  = "0"
             LC_SpouseProf:SCREEN-VALUE      = ""
             PERDATA.SpouseName:SCREEN-VALUE = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PERSONS.Nationality
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Nationality MAIN-WIN
ON HELP OF PERSONS.Nationality IN FRAME MAIN-FRAME /* Nationality */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Nationality
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Nationality MAIN-WIN
ON LEAVE OF PERSONS.Nationality IN FRAME MAIN-FRAME /* Nationality */
DO:
  &SCOPED-DEFINE TABLE-NAME        "_COUNTRIES"
  &SCOPED-DEFINE DESC-FIELD        LC_Nationality
  &SCOPED-DEFINE DISPLAY-MSG        yes
  IF {&SELF-NAME}:SCREEN-VALUE  = "" THEN DO:
     {&DESC-FIELD}:SCREEN-VALUE = "".
  END.
  ELSE DO:
     IF PERSONS.Nationality2:SCREEN-VALUE = PERSONS.Nationality:SCREEN-VALUE AND
     PERSONS.Nationality2:SCREEN-VALUE <> "" THEN DO:
        MESSAGE "Nationality 1 and 2 must be Different!"
           VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
     {incl\CodeLeav.i}
  END.
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME PERSONS.Nationality2
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Nationality2 MAIN-WIN
ON HELP OF PERSONS.Nationality2 IN FRAME MAIN-FRAME /* 2nd Nationality */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Nationality2
  {incl\CodeHelp.i}
  &UNDEFINE DESC-FIELD
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Nationality2 MAIN-WIN
ON LEAVE OF PERSONS.Nationality2 IN FRAME MAIN-FRAME /* 2nd Nationality */
DO:
  &SCOPED-DEFINE TABLE-NAME        "_COUNTRIES"
  &SCOPED-DEFINE DESC-FIELD        LC_Nationality2
  &SCOPED-DEFINE DISPLAY-MSG        yes
  IF {&SELF-NAME}:SCREEN-VALUE  = "" THEN DO:
     {&DESC-FIELD}:SCREEN-VALUE = "".
  END.
  ELSE DO:
     IF PERSONS.Nationality2:SCREEN-VALUE = PERSONS.Nationality:SCREEN-VALUE AND
     PERSONS.Nationality2:SCREEN-VALUE <> "" THEN DO:
        MESSAGE "Both Nationalities are Identical," SKIP
                "Such Assertion is Not Necessary!" SKIP(1)
                "(Nationalities 1 & 2 must be Different)"
           VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
     END.
     {incl\CodeLeav.i}
  END.
  &UNDEFINE TABLE-NAME
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MORE-FRAME
&Scoped-define SELF-NAME PERDATA.NbrChild
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERDATA.NbrChild MAIN-WIN
ON LEAVE OF PERDATA.NbrChild IN FRAME MORE-FRAME /* #Children */
DO:
   IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = 0 THEN
      ASSIGN PERDATA.AgesList:SCREEN-VALUE = "".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PERSONS.Per_Title
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Per_Title MAIN-WIN
ON HELP OF PERSONS.Per_Title IN FRAME MAIN-FRAME /* Title */
DO:
  {incl\CodeHelp.i}
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Per_Title MAIN-WIN
ON LEAVE OF PERSONS.Per_Title IN FRAME MAIN-FRAME /* Title */
DO:
  &SCOPED-DEFINE TABLE-NAME        "Title"
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl\CodfLeav.i}
  RUN CheckTitle.
  IF RETURN-VALUE <> "" THEN RETURN NO-APPLY.
  &UNDEFINE TABLE-NAME
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MORE-FRAME
&Scoped-define SELF-NAME PERDATA.Prof_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERDATA.Prof_Code MAIN-WIN
ON HELP OF PERDATA.Prof_Code IN FRAME MORE-FRAME /* Spouse's Profession */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_SpouseProf
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl/fldhelp.i "help\Profess.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERDATA.Prof_Code MAIN-WIN
ON LEAVE OF PERDATA.Prof_Code IN FRAME MORE-FRAME /* Spouse's Profession */
DO:
   IF INTEGER({&SELF-NAME}:SCREEN-VALUE) = 0 THEN
      ASSIGN LC_SpouseProf:SCREEN-VALUE = "Unknown".
   ELSE DO:
     RUN lib\GetProf.p (INTEGER({&SELF-NAME}:SCREEN-VALUE), yes, 
                        OUTPUT LC_SpouseProf).
     IF RETURN-VALUE = "ERROR" THEN DO:
        APPLY "HELP" TO SELF.
        RETURN NO-APPLY.
     END.
     ASSIGN LC_SpouseProf:SCREEN-VALUE = ENTRY(1,LC_SpouseProf).
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define SELF-NAME PERSONS.Prof_Code
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Prof_Code MAIN-WIN
ON HELP OF PERSONS.Prof_Code IN FRAME MAIN-FRAME /* Profession */
DO:
  &SCOPED-DEFINE DESC-FIELD        LC_Profession
  &SCOPED-DEFINE DISPLAY-MSG        yes
  {incl/fldhelp.i "help\Profess.w(True, INPUT-OUTPUT LC_RETURN)"}
  &UNDEFINE DESC-FIELD
  &UNDEFINE DISPLAY-MSG
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PERSONS.Prof_Code MAIN-WIN
ON LEAVE OF PERSONS.Prof_Code IN FRAME MAIN-FRAME /* Profession */
DO:
  Assign {&SELF-NAME}.
  {incl\IfHelpGo.i}
  IF {&SELF-NAME} > 0 THEN DO:
     FIND PROFESSION WHERE PROFESSION.Prof_Code = {&SELF-NAME} NO-LOCK NO-ERROR.
     IF AVAILABLE PROFESSION THEN DO:
        Assign LC_Profession:SCREEN-VALUE = PROFESSION.Prof_Desc.
     END.
     ELSE DO:
        APPLY "HELP" TO {&SELF-NAME}.
        RETURN NO-APPLY.
     END.
  END.
  ELSE Assign LC_Profession:SCREEN-VALUE = "Unknown".
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-WIN 


/* *****************************  Main Block  ***************************** */
{incl\TM-MainX.i}

{incl\TM-IPLbX.i}

&IF DEFINED(UIB_is_Running) NE 0 &THEN
 MESSAGE (IF PL_Cancel THEN "Cancelled" ELSE "Done").
&ENDIF

PROCEDURE FindWindowA EXTERNAL "USER32.DLL":
    DEFINE INPUT  PARAMETER intClassName AS LONG.
    DEFINE INPUT  PARAMETER intCaption   AS CHARACTER.
    DEFINE RETURN PARAMETER intHandle    AS LONG.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE After-Add MAIN-WIN 
PROCEDURE After-Add :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR NEW-NO       LIKE PERSONS.PIN    NO-UNDO.
DEF VAR OLD-NO       LIKE PERSONS.PIN    NO-UNDO.
DEF VAR LL_OK        AS LOG INIT False   NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN OLD-NO = - GI_UserNo.
   DO ON ENDKEY UNDO, LEAVE
      ON ERROR  UNDO, LEAVE:
      IF GC_CoDir = "SNA" THEN DO:
         FIND LAST MAIN-BUFFER WHERE MAIN-BUFFER.PIN < 910012 NO-LOCK NO-ERROR.
         IF INTEGER(SUBSTR(STRING(MAIN-BUFFER.PIN,"99999999"),1,7)) = 91000 THEN DO:
            FIND LAST MAIN-BUFFER NO-LOCK NO-ERROR.
         END.
         NEW-NO = INTEGER(SUBSTR(STRING(MAIN-BUFFER.PIN,"99999999"),1,7)) + 1.
      END.
      ELSE DO:
         FIND LAST MAIN-BUFFER NO-LOCK NO-ERROR.
         IF NOT AVAILABLE MAIN-BUFFER THEN
            NEW-NO = 1.
         ELSE DO:
            IF MAIN-BUFFER.PIN = OLD-NO THEN
               NEW-NO = 1.
            ELSE
               NEW-NO = INTEGER(SUBSTR(STRING(MAIN-BUFFER.PIN,"99999999"),1,7)) + 1.
         END.
      END.
      RUN lib\CkPIN.p(INPUT-OUTPUT NEW-NO).
      ASSIGN  PERSONS.PIN         = NEW-NO
              PERSONS.In_Date     = TODAY
              PERSONS.Status_Date = TODAY
              PERSONS.Arb_Family  = LC_ArbFamily + "|" + LC_Maiden_Arab
              LL_OK               = yes.
      DISPLAY PERSONS.PIN
              PERSONS.In_Date
              PERSONS.Status_Date.
             
      /* Update Add.Information's PIN */
      FIND PERDATA WHERE PERDATA.PIN = OLD-NO EXCLUSIVE-LOCK NO-ERROR.
      IF AVAILABLE PERDATA THEN DO:
         ASSIGN PERDATA.PIN = NEW-NO.
      END.

      /* Update ADDRESS's PIN */
      FOR EACH BUF-ADDRESS WHERE BUF-ADDRESS.PIN = OLD-NO:
          FIND ADDRESS WHERE RECID(ADDRESS) = RECID(BUF-ADDRESS) 
                       EXCLUSIVE-LOCK NO-ERROR.
          IF AVAILABLE ADDRESS THEN ADDRESS.PIN = NEW-NO.
      END.
   END.
END.   

IF LL_OK 
   THEN RETURN "".
   ELSE RETURN "ERROR".
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE After-Edit MAIN-WIN 
PROCEDURE After-Edit :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_Names  AS CHAR NO-UNDO.
DEF VAR LC_Words  AS CHAR NO-UNDO.
DEF VAR LC_AccExe AS CHAR NO-UNDO.
DEF VAR LC_WORK1  AS CHAR NO-UNDO.
DEF VAR LC_IDCard AS CHAR NO-UNDO.
DEF VAR i         AS INT  NO-UNDO.
DO WITH FRAME MAIN-FRAME:   

    LC_AccExe = TRIM(ENTRY(1,substr(Persons.word_index,index(word_index,"$AX")))) NO-ERROR.
   IF INDEX("MF", PERSONS.Gender) > 0 THEN DO:
      IF LL_ConvertToArabic THEN DO:
       IF PERSONS.Arb_FirstName <> "" THEN DO:
         run lib\get_arname.p(PERSONS.FirstName ,YES,"UPDATE",input-output PERSONS.Arb_FirstName).
         IF RETURN-VALUE <> "" THEN RETURN "ERROR".
       END.  
       IF PERSONS.Arb_FATHER <> "" THEN DO:
         run lib\get_arname.p(PERSONS.Father ,YES,"UPDATE",input-output PERSONS.Arb_Father).
         IF RETURN-VALUE <> "" THEN RETURN "ERROR".
       END.
       IF LC_ArbFamily <> "" THEN DO:
         run lib\get_arname.p(PERSONS.Family ,YES,"UPDATE",INPUT-OUTPUT LC_ArbFamily).
         IF RETURN-VALUE <> "" THEN RETURN "ERROR".
       END.  
       IF LC_Maiden_Arab <> "" THEN DO:
         run lib\get_arname.p(PERSONS.Maiden ,YES,"UPDATE",INPUT-OUTPUT LC_Maiden_Arab).
         IF RETURN-VALUE <> "" THEN RETURN "ERROR".
       END.
      END.
      IF persons.maiden = "" THEN 
          ASSIGN PERSONS.Arab_Name = PERSONS.Arb_FirstName + " " + PERSONS.Arb_Father + " " + LC_ArbFamily.
      ELSE ASSIGN PERSONS.Arab_Name = PERSONS.Arb_FirstName + " " + LC_Maiden_Arab + " " + LC_ArbFamily.
      ASSIGN LC_Words = "".
      RUN lib\AdjToken.p (PERSONS.FirstName, INPUT-OUTPUT LC_WORK).
      DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
         ASSIGN LC_Words = LC_Words + " %1" + ENTRY(i, LC_WORK," ").
      END.
      IF TRIM(PERSONS.Father) = "" THEN
         ASSIGN LC_Words = LC_Words + " %2_".
      ELSE DO:
         RUN lib\AdjToken.p (PERSONS.Father, INPUT-OUTPUT LC_WORK).
         DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
            ASSIGN LC_Words = LC_Words + " %2" + ENTRY(i, LC_WORK," ").
         END.
      END.
      RUN lib\AdjToken.p (PERSONS.Family, INPUT-OUTPUT LC_WORK).
      DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
         ASSIGN LC_Words = LC_Words + " %3" + ENTRY(i, LC_WORK," ").
      END.
      IF TRIM(PERSONS.Maiden) <> "" THEN DO:
         RUN lib\AdjToken.p (PERSONS.Maiden, INPUT-OUTPUT LC_WORK).
         DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
            ASSIGN LC_Words = LC_Words + " %3" + ENTRY(i, LC_WORK," ").
         END.
      END. 
                           
      IF TRIM(PERSONS.ID_Card) <> "" THEN DO:
         RUN lib\AdjIDCrd.p (PERSONS.ID_Card, INPUT-OUTPUT LC_IDCard).
         ASSIGN LC_Words = LC_Words + " %I" + PERSONS.ID_Type + "%" + LC_IDCard.
      END.
      ASSIGN LC_Words = LC_Words +
             " %D" + (IF Persons.DOB_Day > 0 THEN string(PERSONS.DOB_Day, "99") ELSE "_") +
             " %M" + (IF Persons.DOB_Month > 0 THEN string(PERSONS.DOB_Month, "99") ELSE "_") +
             " %Y" + (IF Persons.DOB_Year > 0 THEN string(PERSONS.DOB_Year, "9999") ELSE "_").
      IF TRIM(PERSONS.BA_Code) <> "" THEN
         ASSIGN lc_Words = lc_Words + " %A" + PERSONS.BA_Code.
      IF PERSONS.Prof_Code > 0 THEN
         ASSIGN lc_Words = lc_Words + 
                           " %P" + trim(string(PERSONS.Prof_Code, ">>>>>9")).
   END.
   ELSE DO:
      ASSIGN PERSONS.Arab_Name:SCREEN-VALUE = PERSONS.Arb_FirstName
             PERSONS.EducLevel = ""
             PERSONS.Marital   = "9"
             PERSONS.ARAB_NAME = PERSONS.ARAB_NAME:SCREEN-VALUE.
             LC_Names = PERSONS.FirstName + " " + PERSONS.Maiden.
             RUN lib\AdjToken.p (LC_Names, INPUT-OUTPUT LC_WORK1).
      DO i = 1 TO NUM-ENTRIES(LC_WORK1, " "):
         LC_Work = "%1" + ENTRY(i, LC_WORK1, " ").
         IF LOOKUP(LC_Work, LC_Words, " ") = 0 THEN    /* Consider Token Once */
            ASSIGN LC_Words = LC_Words + " " + LC_Work.
      END. 
      IF TRIM(PERSONS.ID_Card) <> "" THEN DO:
         RUN lib\AdjIDCrd.p (PERSONS.ID_Card, INPUT-OUTPUT LC_IDCard).
         ASSIGN LC_Words = LC_Words + " %IR%" + LC_IDCard.
      END.
      IF TRIM(PERSONS.BA_Code) <> "" THEN
         ASSIGN LC_Words = LC_Words + " %A" + PERSONS.BA_Code.
   END.
           
   ASSIGN LC_Words = LC_Words + " $" + PERSONS.Gender.
      
   IF PERSONS.Status_Code = "8"           /* Black-listed */
      THEN ASSIGN LC_Words = LC_Words + " %B".

   IF CAN-FIND(FIRST AGENTS WHERE AGENTS.PIN = PERSONS.PIN) 
      THEN ASSIGN LC_Words = LC_Words + " #A".
      
   IF CAN-FIND(FIRST HOSPITAL WHERE HOSPITAL.PIN = PERSONS.PIN) OR
      (PERSONS.Gender = "O" AND PERSONS.BA_Code BEGINS "62")
      THEN ASSIGN LC_Words = LC_Words + " #H".

   /* Profession Codes under Category 245 (245000 - 245999) 
        are reserved for Medical Doctors */
   
   IF CAN-FIND(FIRST DOCTORS WHERE DOCTORS.PIN = PERSONS.PIN) OR
      (PERSONS.Gender = "M" OR PERSONS.Gender = "F") AND 
      (PERSONS.Prof_Code >= 245000 AND PERSONS.Prof_Code <= 245999)
      THEN ASSIGN LC_Words = LC_Words + " #D".
            
   ASSIGN PERSONS.Word_index = LC_Words + (IF LC_AccExe <> "" THEN " " + LC_AccExe ELSE "").  
END.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE CheckTitle MAIN-WIN 
PROCEDURE CheckTitle :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   CASE GC_CoDir:
        WHEN "Nisr" THEN DO:
             FIND CODES WHERE CODES.Tbl_Name = "Title"
                          AND CODES.Code = PERSONS.Per_Title NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CODES THEN DO:
                MESSAGE "Invalid Title Code!" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
             LL_Work = no.
             IF CODES.Repl_With = "" THEN DO:
                IF INDEX("MF", PERSONS.Gender) > 0 THEN LL_Work = yes.
             END.
             ELSE DO:
                IF INDEX(CODES.Repl_With, PERSONS.Gender) = 0 THEN LL_Work = yes.
             END.
             IF LL_Work THEN DO:
                MESSAGE "Title Discrepancy with Gender!" SKIP(1)
                        "Please Select the appropriate Title." SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "ERROR".
             END.
         END.
        OTHERWISE .
   END CASE.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Chk_AName MAIN-WIN 
PROCEDURE Chk_AName :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_ENAME         AS CHAR NO-UNDO.
DEF INPUT PARAMETER PL_MSG           AS LOG  NO-UNDO.
DEF INPUT PARAMETER PC_TYPE          AS CHAR NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_ANAME  AS CHAR NO-UNDO.

IF PC_ENAME <> "" THEN DO:
    run lib\get_arname.p(PC_ENAME ,PL_MSG,PC_TYPE,input-output PC_ANAME).
    IF RETURN-VALUE <> "" THEN RETURN "ERROR". 
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Clr_Fld MAIN-WIN 
PROCEDURE Clr_Fld :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
DO WITH FRAME main-frame:

    ASSIGN lc_arbname     = ""
           LC_arbfstname  = ""
           LC_arbfth      = ""
           LC_arbfml      = ""
           LC_ArbFamily   = ""
           LC_Maiden_Arab = ""
           lc_arbname    = PERSONS.Arab_Name 
           LC_arbfstname = PERSONS.Arb_FirstName
           LC_arbfth     = PERSONS.Arb_Father
           LC_arbfml     = PERSONS.Arb_Family
           PERSONS.Arab_Name:SCREEN-VALUE       = ""     
           PERSONS.Arb_FirstName:SCREEN-VALUE   = ""
           PERSONS.Arb_Father:SCREEN-VALUE      = ""
           PERSONS.Arab_Name      = ""    
           PERSONS.Arb_FirstName  = ""
           PERSONS.Arb_Father     = ""
           PERSONS.Arb_Family     = "".  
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Edit-MoreInfo MAIN-WIN 
PROCEDURE Edit-MoreInfo :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF VAR LL_Single AS LOG    NO-UNDO.

HIDE FRAME MAIN-FRAME       IN WINDOW MAIN-WIN.
VIEW FRAME MORE-FRAME       IN WINDOW MAIN-WIN.

MORE-DATA:
DO:
   ASSIGN LL_Single = (PERSONS.Marital = "1").
   FIND PERDATA WHERE PERDATA.PIN = PERSONS.PIN EXCLUSIVE-LOCK NO-ERROR.
   IF NOT AVAILABLE PERDATA THEN DO:
      CREATE PERDATA.
      ASSIGN PERDATA.PIN           = PERSONS.PIN
             PERDATA.User_No       = GI_UserNo
             PERDATA.LastUpdate    = TODAY
             PERDATA.NbrChild      = 0
             PERDATA.AgesList      = ""
             PERDATA.MarriedOn     = ?
             PERDATA.SpouseName    = ""
             PERDATA.Prof_Code     = 0
             PERDATA.AnnIncome     = "1"
             PERDATA.BankPIN       = 0
             PERDATA.BankCurrent   = no
             PERDATA.BankLoan      = no
             PERDATA.BankSaving    = no
             PERDATA.FreqTravel    = no
             PERDATA.BusTravel     = no
             PERDATA.LeisureTravel = no
             PERDATA.TravelFreq    = 0
             PERDATA.Hobbies       = ""
             LC_BankRef            = ""
             LC_SpouseProf         = "".
   END.
   ELSE DO:
      ASSIGN PERDATA.User_No       = GI_UserNo
             PERDATA.LastUpdate    = TODAY.
      IF PERDATA.Prof_Code > 0 THEN DO:
         RUN lib\GetProf.p (PERDATA.Prof_Code, no, OUTPUT LC_SpouseProf).
         LC_SpouseProf = ENTRY(1,LC_SpouseProf).
      END.
      ELSE LC_SpouseProf = (IF PERDATA.SpouseName = "" THEN "" ELSE "Unknown").
      IF PERDATA.BankPIN > 0 THEN DO:
         FIND MAIN-BUFFER WHERE MAIN-BUFFER.PIN = PERDATA.BankPIN NO-LOCK NO-ERROR.
         IF AVAILABLE MAIN-BUFFER
            THEN LC_BankRef = MAIN-BUFFER.Maiden.
            ELSE LC_BankRef = "*** Error ***".
      END.
      ELSE LC_BankRef = "". 
   END.

   DISPLAY PERSONS.PIN
           LC_FullMore
           LC_BankRef  
           LC_SpouseProf
           {&LIST-3}
           PERDATA.LastUpdate 
           PERDATA.User_No
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.

   ASSIGN LL_Save = yes.
   ENABLE {&LIST-3}
          B_OK-More
          B_Cancel-More
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.
   
   ASSIGN LC_Action = "Browse".
   IF LL_Single THEN DO:
      ASSIGN PERDATA.NbrChild:SENSITIVE   = no
             PERDATA.AgesList:SENSITIVE   = no
             PERDATA.MarriedOn:SENSITIVE  = no
             PERDATA.SpouseName:SENSITIVE = no
             PERDATA.Prof_Code:SENSITIVE  = no
             PERDATA.NbrChild             = 0
             PERDATA.AgesList             = ""
             PERDATA.MarriedOn            = ?
             PERDATA.SpouseName           = ""
             PERDATA.Prof_Code            = 0.
      DISPLAY PERDATA.NbrChild
              PERDATA.AgesList
              PERDATA.MarriedOn
              PERDATA.SpouseName
              PERDATA.Prof_Code
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.
   END.
   WAIT-FOR "CHOOSE" OF B_OK-More IN FRAME MORE-FRAME.
   HIDE FRAME MORE-FRAME.
   VIEW FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
   DO WITH FRAME MAIN-FRAME:
      ASSIGN CB_Entity:INNER-LINES     = 7
             CB_Language:INNER-LINES   = 3
             CB_Education:INNER-LINES  = 6
             CB_Marital:INNER-LINES    = 6
             CB_Morality:INNER-LINES   = 5.
   END.
END.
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
  DISPLAY LC_Temporary CB_Entity LC_Status LC_Short_Title LC_First_Title 
          LC_Father_Title LC_Family_Title LC_ArbFamily LC_Maiden_Arab 
          LL_ConvertToArabic CB_Marital CB_IDType LC_Nationality LC_Nationality2 
          CB_Education CB_Language LC_Activity LC_Address LC_Profession 
          CB_Morality 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.PIN PERSONS.Status_Date PERSONS.Per_Title PERSONS.FirstName 
          PERSONS.Father PERSONS.Family PERSONS.Maiden PERSONS.Arb_FirstName 
          PERSONS.Arb_Father PERSONS.Arab_Name PERSONS.In_Date PERSONS.DOB_Day 
          PERSONS.DOB_Month PERSONS.DOB_Year PERSONS.BirthPlace PERSONS.ID_Card 
          PERSONS.Nationality PERSONS.Nationality2 PERSONS.Blood PERSONS.BA_Code 
          PERSONS.Prof_Code PERSONS.Mobile PERSONS.Col_Adr PERSONS.Email 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  ENABLE B_Address PERSONS.Per_Title PERSONS.FirstName PERSONS.Maiden 
         PERSONS.Arb_FirstName PERSONS.Arb_Father LC_ArbFamily LC_Maiden_Arab 
         PERSONS.BirthPlace CB_Marital CB_IDType PERSONS.Nationality 
         PERSONS.Nationality2 PERSONS.Blood CB_Education CB_Language 
         PERSONS.BA_Code LC_Address PERSONS.Mobile PERSONS.Email CB_Morality 
         B_Done B_Cancel B_HELP B_AddInfo 
      WITH FRAME MAIN-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
  FRAME MAIN-FRAME:SENSITIVE = NO.
  DISPLAY LC_FullMore LC_SpouseProf LC_BankRef 
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PERDATA THEN 
    DISPLAY PERDATA.NbrChild PERDATA.AgesList PERDATA.MarriedOn PERDATA.SpouseName 
          PERDATA.Prof_Code PERDATA.BankPIN PERDATA.AnnIncome 
          PERDATA.BankCurrent PERDATA.BankLoan PERDATA.BankSaving 
          PERDATA.FreqTravel PERDATA.Hobbies PERDATA.BusTravel 
          PERDATA.LeisureTravel PERDATA.TravelFreq PERDATA.LastUpdate 
          PERDATA.User_No 
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.
  IF AVAILABLE PERSONS THEN 
    DISPLAY PERSONS.PIN 
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.
  ENABLE PERDATA.NbrChild PERDATA.AgesList PERDATA.MarriedOn PERDATA.SpouseName 
         PERDATA.Prof_Code PERDATA.BankPIN PERDATA.AnnIncome 
         PERDATA.BankCurrent PERDATA.BankLoan PERDATA.BankSaving 
         PERDATA.FreqTravel PERDATA.Hobbies PERDATA.BusTravel 
         PERDATA.LeisureTravel PERDATA.TravelFreq B_OK-More B_Cancel-More 
         RECT-13 RECT-14 RECT-15 
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.
  {&OPEN-BROWSERS-IN-QUERY-MORE-FRAME}
  FRAME MORE-FRAME:SENSITIVE = NO.
  VIEW MAIN-WIN.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ErrorMsg MAIN-WIN 
PROCEDURE ErrorMsg :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DEF INPUT PARAMETER P_Message AS CHAR NO-UNDO.
   MESSAGE P_Message
      VIEW-AS ALERT-BOX ERROR.
   RETURN.  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Find_Entity MAIN-WIN 
PROCEDURE Find_Entity :
/* -----------------------------------------------------------
   Purpose:     
-------------------------------------------------------------*/
DEF VAR LC_WorkName AS CHAR          NO-UNDO.
DEF VAR LI_PIN      LIKE PERSONS.PIN NO-UNDO.
   ASSIGN LC_NewName = PERSONS.FirstName + PERSONS.Father + 
                       PERSONS.Family + PERSONS.MAIDEN + 
                       STRING(PERSONS.DOB_Day, "99") +
                       STRING(PERSONS.DOB_Month, "99") +
                       STRING(PERSONS.DOB_Year, "9999").
          LC_NameNew = PERSONS.FirstName + " " + PERSONS.Father + " " +
                       PERSONS.Family + 
                       (IF PERSONS.MAIDEN = "" THEN "" ELSE ("(" + PERSONS.MAIDEN + ")")) +
                       (IF INDEX("MF",PERSONS.Gender) > 0 
                           THEN (" DOB: " + STRING(PERSONS.DOB_Day, "99/") +
                                            STRING(PERSONS.DOB_Month, "99/") +
                                            STRING(PERSONS.DOB_Year, "9999"))
                           ELSE "").
   IF LC_Action = "Add" OR
      LC_NewName <> LC_OldName THEN DO:
      RUN lib\FindPers.p (MAIN-WIN,
                          PERSONS.Gender, 
                          PERSONS.FirstName,
                          PERSONS.Father,
                          PERSONS.Family,
                          PERSONS.Maiden,
                          PERSONS.DOB_Day,
                          PERSONS.DOB_Month,
                          PERSONS.DOB_Year,
                          PERSONS.PIN,
                          OUTPUT LI_PIN).
      IF LC_Action = "Add" THEN DO:
         IF LI_PIN > 0 THEN RETURN "ERROR".
      END.
      ELSE DO:
         IF LI_PIN > 0 AND 
            LI_PIN <> PERSONS.PIN THEN DO:
            ASSIGN LC_WorkName = {incl\FullName.i}.
            RUN lib\GetPName.p (LI_PIN, no, OUTPUT LC_WORK).
            MESSAGE "ATTENTION! Possible Double Situtation Between" SKIP(1)
                    "PIN: " + TRIM(STRING(PERSONS.PIN,"->>>>>>>9")) +
                        " (" + LC_WorkName + ") and" SKIP
                     "PIN: " + TRIM(STRING(LI_PIN,"->>>>>>>9")) +
                        " (" + LC_Work + ")."
               VIEW-AS ALERT-BOX WARNING
              TITLE "Double Situation Detected".
         END.
      END.
   END.
   RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Pre-Edit MAIN-WIN 
PROCEDURE Pre-Edit :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:   
  ASSIGN LC_OldName = PERSONS.FirstName + PERSONS.Father + 
                      PERSONS.Family + PERSONS.MAIDEN + 
                      STRING(PERSONS.DOB_Day, "99") +
                      STRING(PERSONS.DOB_Month, "99") +
                      STRING(PERSONS.DOB_Year, "9999")
         LC_OrgName = PERSONS.FirstName + " " + PERSONS.Father + " " +
                      PERSONS.Family + 
                      (IF PERSONS.MAIDEN = "" THEN "" ELSE ("(" + PERSONS.MAIDEN + ")")) +
                      (IF INDEX("MF",PERSONS.Gender) > 0 
                          THEN (" DOB: " + STRING(PERSONS.DOB_Day, "99/") +
                                           STRING(PERSONS.DOB_Month, "99/") +
                                           STRING(PERSONS.DOB_Year, "9999"))
                          ELSE "")
         LC_Temporary:SCREEN-VALUE = "".
     
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Read_Address MAIN-WIN 
PROCEDURE Read_Address :
/* -----------------------------------------------------------
  Purpose:     Read Persons Collection Address if Available.
  Parameters:  I-O Adr-RECID    Address Table Record ID
  Notes:       
-------------------------------------------------------------*/
  DEF VAR li_PIN   LIKE ADDRESS.PIN     no-undo.
  DEF VAR li_Adrno LIKE ADDRESS.Adr_Seq no-undo.
  DEF VAR LC_CRLF  AS CHAR              no-undo.

  LC_CRLF = chr(13) + chr(10).

  IF LC_Action = "Add" THEN 
     Assign Li_PIN   = 0
            Li_Adrno = 99.
  ELSE 
     DO:
       IF PERSONS.Col_Adr = 0
       THEN FIND FIRST ADDRESS WHERE ADDRESS.PIN = PERSONS.PIN
                                  NO-LOCK NO-ERROR.
       ELSE FIND ADDRESS WHERE ADDRESS.PIN = PERSONS.PIN
                           AND ADDRESS.Adr_Seq = PERSONS.Col_Adr 
                            NO-LOCK NO-ERROR.
       IF NOT AVAILABLE ADDRESS THEN 
          Assign Li_PIN   = 0
                 Li_Adrno = 99.
       END.

  IF Li_PIN = 0 AND Li_Adrno = 99 THEN 
     FIND ADDRESS WHERE ADDRESS.PIN = 0 AND
                        ADDRESS.Adr_Seq = 99 NO-LOCK NO-ERROR.
  IF AVAILABLE ADDRESS THEN DO:
     IF ADDRESS.CoName = "" THEN DO:
        LC_Address = "[ " + ADDRESS.Adr_Type + " ]" + LC_CRLF.
     END.
     ELSE
        ASSIGN LC_Address = ADDRESS.CoName     + LC_CRLF.

     ASSIGN LC_Address = LC_Address +
                         ADDRESS.Adr_Line1  + LC_CRLF +
                         ADDRESS.Adr_Line2  + LC_CRLF +
                         ADDRESS.Adr_Line3  + LC_CRLF.
     IF ADDRESS.Adr_Phone[1] + 
        ADDRESS.Adr_Phone[2] + ADDRESS.Adr_Phone[3] <> "" THEN
        LC_Address = LC_Address + "Phones: " + 
                     "  "   + ADDRESS.Adr_Phone[1] + LC_CRLF +
                     chr(9) + ADDRESS.Adr_Phone[2] + LC_CRLF +
                     chr(9) + ADDRESS.Adr_Phone[3].
   END.
   ELSE LC_Address = "No Address Found".
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetFrame MAIN-WIN 
PROCEDURE SetFrame :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
LL_ConvertToArabic = NO.
RUN lib\SysParam.p ("_SYSTEM.INI", "_INSTALLED-IN", OUTPUT cDeployedIn).
IF RETURN-VALUE <> "" THEN cDeployedIn = "422".  
RUN lib\SysParam.p ("_SYSTEM.INI", "ARABIC-CONVERT", OUTPUT LC_Work).
IF RETURN-VALUE = "" THEN LL_ConvertToArabic = (LC_Work = "yes").  

FIND ADDRESS WHERE ADDRESS.PIN     = PERSONS.PIN
               AND ADDRESS.Adr_Seq = PERSONS.Col_Adr NO-LOCK NO-ERROR.
RUN Read_Address.
DO WITH FRAME MAIN-FRAME:
   ASSIGN CRLF             = chr(13) + chr(10)
          PL_Cancel        = no
          LC_Action        = P_Action
          B_Cancel:VISIBLE = (LC_Action <> "View")
          B_Done:LABEL     = (IF LC_Action <> "View" THEN "Save" ELSE "Done")
          B_Done:TOOLTIP   = B_Done:LABEL
          LC_GenderPage    = PERSONS.Gender
          ADR-RECID        = RECID(PERSONS)
          {incl\IniCombo.i CB_Education}
          {incl\IniCombo.i CB_Language}
          {incl\IniCombo.i CB_Marital}
          {incl\IniCombo.i CB_IDType}
          {incl\IniCombo.i CB_Morality}
          {incl\IniCombo.i CB_Entity}
          {incl\SetCombo.i PERSONS.Gender      CB_Entity}
          {incl\SetCombo.i PERSONS.Cor_Lang    CB_Language}
          {incl\SetCombo.i PERSONS.Morality    CB_Morality}
          {incl\SetCombo.i PERSONS.ID_Type     CB_IDType}
          {incl\SetCombo.i PERSONS.Status_Code LC_Status}
          LC_Temporary  = (IF LC_Action = "Add" THEN "(Temporary)" ELSE "")
          LC_Activity   = ""
          LC_Profession = ""
          cIDType = PERSONS.ID_Type
          LL_HCP = CAN-FIND(HOSPITAL WHERE HOSPITAL.PIN = PERSONS.PIN NO-LOCK).
   
   IF LC_Action = "Edit" THEN DO:
      CREATE T-PERSONS.
      BUFFER-COPY   PERSONS
               TO T-PERSONS.
   END.
   ELSE DO:
      IF LC_Action = "Add" THEN DO:
          
          PERSONS.Nationality = cDeployedIn.
      END.
   END.
   IF PERSONS.Gender = "M" OR 
      PERSONS.Gender = "F" THEN DO:
      ASSIGN LC_First_Title  = "First Name"
             LC_Father_Title = "Father"
             LC_Family_Title = "Family"
             LC_Short_Title  = "Maiden Name"
             {incl\SetCombo.i PERSONS.EducLevel CB_Education}
             {incl\SetCombo.i PERSONS.Marital   CB_Marital}
             {incl\SetCombo.i PERSONS.ID_Type   CB_IDType}.
      IF PERSONS.Nationality2 <> "" THEN
         RUN lib\GetFull.p("_COUNTRIES", PERSONS.Nationality2, GC_Language, no,
                           OUTPUT LC_NATIONALITY2).
      ELSE LC_Nationality2 = "".
       IF NUM-ENTRIES(persons.Arb_Family, "|") > 1 THEN DO:
           ASSIGN LC_ArbFamily   = ENTRY(1, persons.Arb_Family, "|")
                  LC_Maiden_Arab = ENTRY(2, persons.Arb_Family, "|").
       END.
       ELSE DO: 
              ASSIGN LC_ArbFamily = persons.Arb_Family.
       END.

      IF PERSONS.Prof_Code > 0 THEN DO:
         FIND PROFESSION WHERE PROFESSION.Prof_Code = PERSONS.Prof_Code 
                            NO-LOCK NO-ERROR.
         IF AVAILABLE PROFESSION 
         THEN LC_Profession = PROFESSION.Prof_Desc.
         ELSE LC_Profession = "*** Error ***".
      END.
   END.
   ELSE DO:
       IF NUM-ENTRIES(persons.Arb_Family, "|") > 1 THEN
             ASSIGN LC_Maiden_Arab = ENTRY(2, persons.Arb_Family, "|").
       ELSE  ASSIGN LC_Maiden_Arab = persons.Arb_Family.

      /*IF NUM-ENTRIES(persons.Arb_Family, "|") = 1 THEN DO:
         C_Maiden = LEFT-TRIM(persons.Arb_Family) NO-ERROR.
         ASSIGN LC_Maiden_Arab = ENTRY(1, C_Maiden, "|").
      END.*/
      ASSIGN LC_First_Title  = "Full Name"
              LC_Father_Title = ""
              LC_Family_Title = ""
              LC_Short_Title  = (IF PERSONS.Gender = "J" 
                                   THEN "" ELSE "Short Name"). 
     RUN lib\GetFull.p("Activity", PERSONS.BA_Code, GC_Language, no,
                        OUTPUT LC_Activity).
   END.
   /*
   ASSIGN PERSONS.Arab_Name:LABEL = (IF GC_AppLang = "2" OR
                                        GC_CoDir = "Nisr" 
                                        THEN "in Latin"
                                        ELSE "in Arabic").
   ASSIGN PERSONS.Arb_FirstName:LABEL = (IF GC_AppLang = "2" OR
                                        GC_CoDir = "Nisr" 
                                        THEN "in Latin"
                                        ELSE "in Arabic"). */
   RUN lib\GetFull.p("_COUNTRIES", PERSONS.Nationality, GC_Language, no,
                     OUTPUT LC_NATIONALITY).

   RUN Set_Page.
   RUN Pre-Edit.
   CASE LC_Action:
        WHEN "Add"  THEN APPLY "ENTRY" TO CB_Entity.
        WHEN "Edit" THEN DO:
             IF LL_CanEdit 
                THEN     APPLY "ENTRY" TO PERSONS.FirstName.
                ELSE     APPLY "ENTRY" TO CB_Language.
         END.
   END CASE.
   
END.  
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SetView MAIN-WIN 
PROCEDURE SetView :
/* -----------------------------------------------------------
  Purpose:     
-------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   DISPLAY LC_Address
           LC_ArbFamily
           LC_Maiden_Arab.
  IF LC_Action = "View" THEN DO:
    /*  IF PERSONS.Gender <> "M" AND
         PERSONS.Gender <> "F" THEN DO:*/
      IF LOOKUP (PERSONS.GENDER,"M,F") = 0 THEN DO:
         ASSIGN PERSONS.DOB_Day:LABEL         = "Founded"
                PERSONS.Father:VISIBLE        = no
                PERSONS.Family:VISIBLE        = no
                PERSONS.FirstName:WIDTH-CHARS = 56.43
                PERSONS.ID_Card:LABEL         = "Register no"
                PERSONS.Nationality2:VISIBLE  = no
                LC_Nationality2:VISIBLE       = no
                PERSONS.Prof_Code:VISIBLE     = no
                LC_Profession:VISIBLE         = no
              /*  PERSONS.Mobile:VISIBLE        = no*/
                PERSONS.Mobile:VISIBLE        = LOOKUP (PERSONS.GENDER,"J,O") > 0
                PERSONS.Blood:VISIBLE         = no
                CB_Education:VISIBLE          = no
                CB_Marital:VISIBLE            = no
                CB_IDType:VISIBLE             = no
                PERSONS.BirthPlace:VISIBLE    = NO
                LC_ArbFamily:VISIBLE          = NO
                LC_Maiden_Arab:VISIBLE        = YES
                LC_ArbFamily:SENSITIVE        = NO
                LC_Maiden_Arab:SENSITIVE      = NO.
             DISPLAY PERSONS.FirstName 
                 PERSONS.BA_Code LC_Activity LC_Maiden_Arab.
      END.
      ELSE DO:
              ASSIGN PERSONS.DOB_Day:LABEL         = "Birthdate"
                PERSONS.Father:VISIBLE        = yes
                PERSONS.Family:VISIBLE        = yes
                LC_ArbFamily:VISIBLE          = YES
                LC_Maiden_Arab:VISIBLE        = YES
                PERSONS.FirstName:WIDTH-CHARS = 19.86
                PERSONS.ID_Card:LABEL         = (IF PERSONS.ID_Type = ""
                                                    THEN "ID#"
                                                    ELSE ENTRY(MINIMUM(INTEGER(PERSONS.ID_Type),4),"Citizenship,Work Permit,Passport no,Other ID#"))
                PERSONS.BA_Code:VISIBLE       = no
                LC_Activity:VISIBLE           = NO
                LC_Maiden_Arab:SENSITIVE      = NO
                LC_ArbFamily:SENSITIVE        = NO.

               DISPLAY PERSONS.FirstName    PERSONS.Father  PERSONS.Family
                 PERSONS.Nationality2 LC_Nationality2 LC_Maiden_Arab LC_ArbFamily CB_Education 
                 PERSONS.Prof_Code    LC_Profession   CB_Marital CB_IDType
                 PERSONS.Mobile       PERSONS.Blood   PERSONS.BirthPlace .
              
       END.
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Set_Page MAIN-WIN 
PROCEDURE Set_Page :
/* -----------------------------------------------------------
  Purpose:     Set Page Widgets depending on Entity Type
-------------------------------------------------------------*/
DEF VAR LC_Code AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:  


  IF LC_Action <> "View" THEN 
     ASSIGN CB_Education:INNER-LINES  = 6
            CB_Language:INNER-LINES   = 3
            CB_Marital:INNER-LINES    = 6
            CB_Morality:INNER-LINES   = 5
            CB_Entity:INNER-LINES     = 7.

     DISPLAY {&LIST-2}
          {&MAIN-DISPLAY}
          LC_First_Title
          LC_Father_Title
          LC_Family_Title
          LC_Short_Title
          PERSONS.FirstName
          PERSONS.Arb_FirstName
          LC_ArbFamily          WHEN LC_GenderPage = "F" OR LC_GenderPage = "M"
          LC_Maiden_Arab        WHEN LC_GenderPage <> "M"
          PERSONS.Blood         WHEN LC_GenderPage = "F" OR LC_GenderPage = "M"
          PERSONS.Nationality2  WHEN LC_GenderPage = "F" OR LC_GenderPage = "M"
          CB_Education          WHEN LC_GenderPage = "F" OR LC_GenderPage = "M"
          CB_Marital            WHEN LC_GenderPage = "F" OR LC_GenderPage = "M"
          CB_IDType             WHEN LC_GenderPage = "F" OR LC_GenderPage = "M".
            
  CASE LC_GenderPage:
       WHEN "M" OR WHEN "F" THEN DO:
            ASSIGN PERSONS.DOB_Day:LABEL         = "Birthdate"
                   LC_First_Title                = "First Name"
                   LC_Father_Title               = "Father"
                   LC_Family_Title               = "Family"
                   LC_Short_Title                = "Maiden Name"
                   PERSONS.Family:VISIBLE        = yes
                   PERSONS.Father:VISIBLE        = yes
                   PERSONS.FirstName:WIDTH-CHARS = 27.80
                   PERSONS.Arb_FirstName:WIDTH-CHARS = 27.80
                   /*PERSONS.Arb_Family:VISIBLE    = yes*/
                   LC_ArbFamily:VISIBLE          = YES
                   LC_Maiden_Arab:VISIBLE        = YES
                   PERSONS.Arb_Father:VISIBLE    = yes                   
                   PERSONS.ID_Card:LABEL         = (IF PERSONS.ID_Type = ""
                                                    THEN "ID#"
                                                    ELSE ENTRY(MINIMUM(INTEGER(PERSONS.ID_Type),4),"Citizenship,Work Permit,Passport no,Other ID#"))
                   PERSONS.ID_Card:TOOLTIP       = (IF PERSONS.ID_Type = ""
                                                       THEN "Unknown ID#"
                                                       ELSE ENTRY(MINIMUM(INTEGER(PERSONS.ID_Type),4),"Citizenship or Hafiza#,Work Permit or IQAMA#,Passport no,Other ID#"))
                   PERSONS.BA_Code:VISIBLE       = no
                   LC_Activity:VISIBLE           = no
                   LC_Profession:SCREEN-VALUE    = LC_Profession
                   LC_Nationality:SCREEN-VALUE   = LC_Nationality
                   LC_Nationality2:SCREEN-VALUE  = LC_Nationality2
                   LC_ArbFamily:SCREEN-VALUE     = LC_ArbFamily
                   LC_Maiden_Arab:SCREEN-VALUE   = LC_Maiden_Arab.

            IF LC_Action <> "View" THEN 
               ASSIGN  PERSONS.Family:SENSITIVE    = yes
                       PERSONS.Father:SENSITIVE    = yes
                       LC_ArbFamily:VISIBLE        = YES
                       LC_Maiden_Arab:VISIBLE      = YES
                       /*PERSONS.Arb_Family:VISIBLE  = yes */
                       PERSONS.Arb_Father:VISIBLE  = yes
                       PERSONS.Maiden:SCREEN-VALUE =  
                          (IF LC_GenderPage = "M" THEN "" ELSE PERSONS.Maiden)
                       PERSONS.Maiden:SENSITIVE    = (LC_GenderPage = "F")
                       LC_Maiden_Arab:SCREEN-VALUE =  
                          (IF LC_GenderPage = "M" THEN "" ELSE LC_Maiden_Arab)
                       LC_Maiden_Arab:SENSITIVE    = (LC_GenderPage = "F")
                       LC_ArbFamily:SCREEN-VALUE   = LC_ArbFamily
                       LC_ArbFamily:SENSITIVE      = YES
                       DOB_Day:SENSITIVE           = yes
                       DOB_Month:SENSITIVE         = yes
                       DOB_Year:SENSITIVE          = yes
                       PERSONS.Nationality2:SENSITIVE = yes
                       PERSONS.Prof_Code:VISIBLE   = yes
                       PERSONS.Prof_Code:SENSITIVE = yes
                       PERSONS.BA_Code             = ""
                       PERSONS.BA_Code:VISIBLE     = no
                       LC_Activity:VISIBLE         = no
                       PERSONS.ID_Card:SENSITIVE   = (PERSONS.ID_Type <> "")
                       PERSONS.Mobile:SENSITIVE    = yes
                       PERSONS.Blood:SENSITIVE     = yes
                       CB_Education:SENSITIVE      = yes
                       CB_Marital:SENSITIVE        = yes
                       CB_IDType:SENSITIVE         = YES.
                   /*IF LC_Action = "View" THEN 
                       ASSIGN LC_Maiden_Arab:SENSITIVE = NO
                              LC_ArbFamily:SENSITIVE   = NO.*/
                      
       END.
       WHEN "J" THEN DO:
            ASSIGN PERSONS.DOB_Day:LABEL = "Birthdate"
                   LC_First_Title  = "Full Name"
                   LC_Father_Title = ""
                   LC_Family_Title = ""
                   LC_Short_Title  = ""
                   LC_ArbFamily    = ""
                   PERSONS.Family:VISIBLE        = NO
                   PERSONS.Father:VISIBLE        = NO
                   LC_ArbFamily:VISIBLE          = NO
                   LC_Maiden_Arab:VISIBLE        = YES
                   PERSONS.Arb_Father:VISIBLE    = NO
                   PERSONS.FirstName:WIDTH-CHARS = 78.7
                   PERSONS.Arb_FirstName:WIDTH-CHARS = 78.7
                   PERSONS.Nationality2:VISIBLE  = no
                   LC_Nationality2:VISIBLE       = no
                   PERSONS.Prof_Code:VISIBLE     = no
                   LC_Profession:VISIBLE         = no
                   PERSONS.BirthPlace:SENSITIVE  = no
                   PERSONS.ID_Card:LABEL          = "ID#"
                   PERSONS.ID_Card:TOOLTIP        = ""
                   PERSONS.ID_Card:VISIBLE       = no
                   PERSONS.Mobile:VISIBLE        = YES
                   PERSONS.Blood:VISIBLE         = no
                   CB_Education:VISIBLE          = no
                   CB_Marital:VISIBLE            = no
                   CB_IDType:VISIBLE             = no
                   LC_Activity:SCREEN-VALUE      = LC_Activity
                   LC_Maiden_Arab:SCREEN-VALUE   = "".

            IF LC_Action <> "View" THEN 
               ASSIGN  PERSONS.Per_Title:SCREEN-VALUE = 
                         (IF LC_Action = "Add" THEN "M/S." ELSE PERSONS.Per_Title)
                       PERSONS.BA_Code:SENSITIVE      = NOT LL_HCP
                       ID_Card:SCREEN-VALUE           = ""
                       ID_Card:SENSITIVE              = no
                       PERSONS.Prof_Code    = 0
                       PERSONS.DOB_Day      = 0
                       PERSONS.DOB_Month    = 0
                       PERSONS.DOB_Year     = 0
                       LC_ArbFamily:SCREEN-VALUE     = ""
                       LC_Maiden_Arab:SCREEN-VALUE   = ""
                       PERSONS.ID_Card      = ""
                       PERSONS.Blood        = ""
                       PERSONS.EducLevel    = ""
                       PERSONS.Nationality2 = ""
                       PERSONS.Marital      = "9".   
                    
                /*IF LC_Action = "View" THEN 
                   ASSIGN LC_Maiden_Arab:SENSITIVE = NO
                          LC_ArbFamily:SENSITIVE = NO.*/
         END.
         
       OTHERWISE DO:
            ASSIGN  PERSONS.DOB_Day:LABEL = "Founded"
                    LC_First_Title  = "Full Name"
                    LC_Father_Title = ""
                    LC_Family_Title = ""
                    LC_ArbFamily    = ""
                    LC_Short_Title  = "Short Name"
                    PERSONS.Family:VISIBLE   = no
                    PERSONS.Father:VISIBLE   = no
                    LC_ArbFamily:VISIBLE     = NO
                    LC_Maiden_Arab:VISIBLE   = YES
                    /*PERSONS.Arb_Family:VISIBLE = NO*/
                    PERSONS.Arb_Father:VISIBLE = NO
                    PERSONS.Prof_Code:VISIBLE = no
                    LC_Profession:VISIBLE     = no
                    PERSONS.FirstName:WIDTH-CHARS = 78.7
                    PERSONS.Arb_FirstName:WIDTH-CHARS = 78.7
                    PERSONS.Nationality2:VISIBLE = no
                    LC_Nationality2:VISIBLE      = no
                    PERSONS.Prof_Code:VISIBLE    = no
                    PERSONS.BirthPlace:VISIBLE   = no
                    PERSONS.ID_Card:LABEL        = "Register no"
                    PERSONS.ID_Card:TOOLTIP      = "Register#"                    
                    PERSONS.Mobile:VISIBLE       = LOOKUP (PERSONS.GENDER,"M,F,J,O") > 0
                    PERSONS.Blood:VISIBLE        = no
                    CB_Education:VISIBLE         = no
                    CB_Marital:VISIBLE           = no
                    CB_IDType:VISIBLE            = NO
                    LC_Maiden_Arab:SCREEN-VALUE  = LC_Maiden_Arab.
                    
            IF LC_Action <> "View" THEN DO:
               ASSIGN  /*PERSONS.Family:SCREEN-VALUE = ""
                       PERSONS.Father:SCREEN-VALUE = ""
                       PERSONS.Family:SENSITIVE = no
                       PERSONS.Father:SENSITIVE = no */
                       PERSONS.Maiden:SENSITIVE = yes
                       Dob_Day:SENSITIVE        = yes
                       Dob_Month:SENSITIVE      = yes
                       Dob_Year:SENSITIVE       = yes
                       PERSONS.Per_Title:SCREEN-VALUE =
                        (IF LC_Action = "Add" THEN "M/S." ELSE PERSONS.Per_Title)
                       ID_Card:SCREEN-VALUE     = ""
                       LC_ArbFamily:SCREEN-VALUE = ""
                       LC_Maiden_Arab:SCREEN-VALUE   = LC_Maiden_Arab
                       LC_Maiden_Arab:SENSITIVE = YES
                       ID_Card:SENSITIVE        = yes
                       PERSONS.BA_Code:SENSITIVE = NOT LL_HCP
                       PERSONS.Prof_Code = 0
                       PERSONS.ID_Card   = ""
                       PERSONS.Blood     = ""
                       PERSONS.EducLevel = ""
                       PERSONS.Nationality2 = ""
                       PERSONS.Marital   = "9".   


               IF INDEX("BI",LC_GenderPage) > 0 THEN DO:
                  IF LC_GenderPage = "B" THEN
                     ASSIGN PERSONS.BA_Code = "5221"
                            LC_Activity     = "Bank".
                  ELSE
                     ASSIGN PERSONS.BA_Code = "5241"
                            LC_Activity     = "Insurance/Reinsurance".
                  DISPLAY PERSONS.BA_Code
                          LC_Activity.
                  ASSIGN PERSONS.BA_Code:SENSITIVE = no.
               END.
               ELSE
                  ASSIGN PERSONS.BA_Code:SENSITIVE = NOT LL_HCP.
            END.   
            ASSIGN LC_Activity:SCREEN-VALUE = LC_Activity.
         END.
  END CASE.
 
  IF LC_Action = "View" THEN DO:
     DISABLE {&LIST-2}
             PERSONS.Blood
             CB_Entity CB_Education CB_Marital CB_IDType LC_Maiden_Arab LC_ArbFamily.
  END.
  ELSE DO:
     ASSIGN LL_EditID =  (LC_Action = "Add")  OR
                        ((LC_Action = "Edit") AND LL_CanEdit).

     IF NOT LL_EditID THEN DO:
        ASSIGN PERSONS.Per_Title:SENSITIVE   = no
               PERSONS.FirstName:SENSITIVE   = no
               PERSONS.Arb_FirstName:SENSITIVE = no
               PERSONS.Maiden:SENSITIVE      = no
               LC_Maiden_Arab:SENSITIVE      = NO
               LC_ArbFamily:SENSITIVE        = NO
               PERSONS.Arab_Name:SENSITIVE   = no
               PERSONS.BirthPlace:SENSITIVE  = no
               PERSONS.Nationality:SENSITIVE = no.
        IF LC_GenderPage = "M" OR 
           LC_GenderPage = "F" THEN
           ASSIGN PERSONS.Father:SENSITIVE      = no
                  PERSONS.Arb_Father:SENSITIVE  = no
                  LC_Maiden_Arab:SENSITIVE      = NO
                  PERSONS.Family:SENSITIVE      = no
                  LC_ArbFamily:SENSITIVE        = NO
                  PERSONS.DOB_Day:SENSITIVE     = no
                  PERSONS.DOB_Month:SENSITIVE   = no
                  PERSONS.DOB_Year:SENSITIVE    = no
                  PERSONS.ID_Card:SENSITIVE     = no.
        ELSE
           IF LC_GenderPage <> "J" THEN
              ASSIGN PERSONS.DOB_Day:SENSITIVE   = no
                     PERSONS.DOB_Month:SENSITIVE = no
                     PERSONS.DOB_Year:SENSITIVE  = no
                     PERSONS.ID_Card:SENSITIVE   = no
                     LC_Maiden_Arab:SENSITIVE    = NO.
     END.
  END.
  ASSIGN LL_1stTime        = no
         B_AddInfo:VISIBLE = (INDEX("MF", PERSONS.Gender) > 0).

  DISPLAY LC_First_Title
          LC_Father_Title
          LC_Family_Title
          LC_Short_Title
          LC_ArbFamily          WHEN LC_GenderPage = "F" OR LC_GenderPage = "M"
          LC_Maiden_arab        WHEN LC_GenderPage <> "M"
          PERSONS.Blood         WHEN LC_GenderPage = "F" OR LC_GenderPage = "M"
          PERSONS.Nationality2  WHEN LC_GenderPage = "F" OR LC_GenderPage = "M"
          CB_Education          WHEN LC_GenderPage = "F" OR LC_GenderPage = "M"
          CB_Marital            WHEN LC_GenderPage = "F" OR LC_GenderPage = "M"
          CB_IDType             WHEN LC_GenderPage = "F" OR LC_GenderPage = "M".
END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE ValidateID MAIN-WIN 
PROCEDURE ValidateID :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR cPassport AS CHAR NO-UNDO.
DEF VAR cList AS CHAR NO-UNDO.
DEF VAR cWords AS CHAR NO-UNDO.
DEF VAR cIDCard AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   IF NUM-ENTRIES(TRIM(LC_Work), " ") > 1 THEN DO:
      MESSAGE "Invalid" CB_IDType:SCREEN-VALUE "ID Format:" PERSONS.ID_Card:SCREEN-VALUE SKIP(1)
              "ID cannot have embedded space(s) in it!" SKIP(1)
              "Please Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
       RETURN "NO-MSG".
   END.
   LC_Work = UPPER(LC_Work).
   CASE cIDType:
        WHEN "1" THEN DO:
             {root\Citizenship.i}
         END.
        WHEN "2" THEN DO:
             {root\WorkPermit.i}
         END.
        WHEN "3" THEN DO:
             FIND LOCATION WHERE LOCATION.Loc_Code = "0000" + SUBSTR(LC_Work,1,3) NO-LOCK NO-ERROR.
             IF NOT AVAILABLE LOCATION THEN DO:
                MESSAGE "Invalid Issuing Country for Passport:" PERSONS.ID_Card:SCREEN-VALUE SKIP(1)
                        "Please Retry." SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "NO-MSG".
             END.
             IF SUBSTR(LC_Work,4,1) <> "-" THEN DO:
                MESSAGE "Invalid Passport no Format:" PERSONS.ID_Card:SCREEN-VALUE SKIP(1)
                        "Please Seperate Issuing Country and Passport no with a DASH!" SKIP(1)
                        "    For example: 422-982882A" SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "NO-MSG".
             END.
             cPassport = TRIM(SUBSTR(LC_Work,5)).
             IF INDEX(cPassport, ".") = 0 THEN DO:
                LD_Work = DECIMAL(cPassport) NO-ERROR.
                IF NOT ERROR-STATUS:ERROR THEN DO:
                   cPassport = TRIM(STRING(LD_Work,">>>>>>>>>>>>>>9")).
                END.
             END.
             IF cPassport = "" THEN DO:
                MESSAGE "Invalid Passport no in:" PERSONS.ID_Card:SCREEN-VALUE SKIP(1)
                        "Please Retry." SKIP(1)
                   VIEW-AS ALERT-BOX ERROR.
                RETURN "NO-MSG".
             END.
             IF LENGTH(cPassport) < 3 THEN DO:
                MESSAGE "Length of Passport no in:" PERSONS.ID_Card:SCREEN-VALUE SKIP(1)
                        "This is just a Warning!" SKIP(1)
                   VIEW-AS ALERT-BOX WARNING.
             END.
             PERSONS.ID_Card:SCREEN-VALUE = SUBSTR(LC_Work,1,4) + cPassport.
             IF PERSONS.Nationality:SCREEN-VALUE = "" THEN
                PERSONS.Nationality:SCREEN-VALUE = SUBSTR(LC_Work,1,3).
         END.
        OTHERWISE DO:
             PERSONS.ID_Card:SCREEN-VALUE = LC_Work.
         END.
   END CASE.
   RUN lib\AdjIDCrd.p (PERSONS.ID_Card:SCREEN-VALUE, INPUT-OUTPUT cIDCard).
   ASSIGN cWords = "%I" + cIDType + "%" + cIDCard
          cList = "".
   FOR EACH B-PERSONS WHERE B-PERSONS.Word_index CONTAINS cWords NO-LOCK:
       IF B-PERSONS.PIN <> PERSONS.PIN AND
          INDEX("MF", B-PERSONS.Gender) > 0 THEN DO:
          cList = cList + chr(10) + TRIM(STRING(B-PERSONS.PIN)) + " - " +
                  B-PERSONS.FirstName + " " + TRIM(B-PERSONS.Father + " ") + " " + B-PERSONS.Family.
       END.
   END.
   IF cList <> "" THEN DO:
      MESSAGE "ATTENTION" GC_UserID SKIP(1)
              CAPS(PERSONS.ID_Card:LABEL) ":" PERSONS.ID_Card:SCREEN-VALUE SKIP(1)
              "EXISTS ALREADY FOR THE FOLLOWING PERSONS:" SKIP
              cList SKIP(1)
              "PLEASE MAKE SURE YOUR ENTRY IS CORRECT, AND IF" SKIP
              "SO, THEN THE OTHER PERSON(S) HAVE WRONG ID(S)!" SKIP(1) 
         VIEW-AS ALERT-BOX WARNING
        TITLE "POSSIBLE DOUBLES!".
   END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE View-MoreInfo MAIN-WIN 
PROCEDURE View-MoreInfo :
/* -----------------------------------------------------------
     Purpose:     
  Parameters:  <none>
       Notes:       
-------------------------------------------------------------*/
FIND PERDATA WHERE PERDATA.PIN = PERSONS.PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERDATA THEN DO:
   MESSAGE "No More Information is Available"
      VIEW-AS ALERT-BOX INFORMATION
        IN WINDOW MAIN-WIN.
   RETURN "".
END.

HIDE FRAME MAIN-FRAME        IN WINDOW MAIN-WIN.
DISABLE {&LIST-3} 
   WITH FRAME MORE-FRAME.
VIEW FRAME MORE-FRAME        IN WINDOW MAIN-WIN.

   HIDE B_Cancel-More IN FRAME MORE-FRAME.
   IF PERDATA.Prof_Code > 0 THEN DO:
      RUN lib\GetProf.p (PERDATA.Prof_Code, no, OUTPUT LC_SpouseProf).
      LC_SpouseProf = ENTRY(1,LC_SpouseProf).
   END.
   ELSE LC_SpouseProf = (IF PERDATA.SpouseName = "" THEN "" ELSE "Unknown").
   IF PERDATA.BankPIN > 0 THEN DO:
      FIND MAIN-BUFFER WHERE MAIN-BUFFER.PIN = PERDATA.BankPIN NO-LOCK NO-ERROR.
      IF AVAILABLE MAIN-BUFFER
         THEN LC_BankRef = MAIN-BUFFER.Maiden.
         ELSE LC_BankRef = "*** Error ***".
   END.
   ELSE LC_BankRef = "". 
   
   DISPLAY PERSONS.PIN
           LC_FullMore
           LC_BankRef  
           LC_SpouseProf
           {&LIST-3}
           PERDATA.LastUpdate 
           PERDATA.User_No
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.

   ASSIGN LL_Save = no.

   ENABLE B_OK-More
      WITH FRAME MORE-FRAME IN WINDOW MAIN-WIN.

   LC_Action = "Browse".
   WAIT-FOR "CHOOSE" OF B_OK-More IN FRAME MORE-FRAME.
   HIDE FRAME MORE-FRAME IN WINDOW MAIN-WIN.
   VIEW FRAME MAIN-FRAME IN WINDOW MAIN-WIN.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

