&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME Calendar-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Calendar-Win 
/*------------------------------------------------------------------------

     File: util\calendar.w
  Purpose: Give Calendar Help
------------------------------------------------------------------------*/

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
  def input-output parameter dat as date  no-undo.
  
/* Local Variable Definitions ---                                       */

  def var Wh as widget-handle no-undo.
  def var Ph as widget-handle no-undo.
  def var xx as char no-undo.
  def var i as int no-undo.
  def var found as logical initial false no-undo.
  def var theday as int no-undo.
  def var dd as int no-undo.
  def var mm as int no-undo.
  def var yy as int no-undo.
  def var days as char initial "Sunday,Monday,Tuesday,Wednesday,Thursday,Friday,Saturday" no-undo.
  def var months as char initial "January,February,March,April,May,June,July,August,September,October,November,December" no-undo.
  def var month-days as char initial "31,28,31,30,31,30,31,31,30,31,30,31" no-undo.
  def var m as integer no-undo.
  def var t as date no-undo.
  def var ll as logical initial no no-undo.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE WINDOW

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME FRAME-A

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B-PREV-YEAR B-PREV-MONTH B-NEXT-MONTH ~
B-NEXT-YEAR B-11 B-12 B-13 B-14 B-15 B-16 B-17 B-21 B-22 B-23 B-24 B-25 ~
B-26 B-27 B-31 B-32 B-33 B-34 B-35 B-36 B-37 B-41 B-42 B-43 B-44 B-45 B-46 ~
B-47 B-51 B-52 B-53 B-54 B-55 B-56 B-57 B-61 B-62 B-63 B-64 B-65 B-66 B-67 ~
Btn_OK Btn_Cancel B-TODAY B-add B-decrease 
&Scoped-Define DISPLAYED-OBJECTS Date-FILL Dis-Date 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VAR Calendar-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON B-11 
     LABEL "11":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-12 
     LABEL "12":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-13 
     LABEL "13":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-14 
     LABEL "14":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-15 
     LABEL "15":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-16 
     LABEL "16":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-17 
     LABEL "17":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-21 
     LABEL "21":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-22 
     LABEL "22":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-23 
     LABEL "23":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-24 
     LABEL "24":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-25 
     LABEL "25":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-26 
     LABEL "26":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-27 
     LABEL "27":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-31 
     LABEL "31":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-32 
     LABEL "32":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-33 
     LABEL "33":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-34 
     LABEL "34":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-35 
     LABEL "35":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-36 
     LABEL "36":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-37 
     LABEL "37":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-41 
     LABEL "41":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-42 
     LABEL "42":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-43 
     LABEL "43":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-44 
     LABEL "44":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-45 
     LABEL "45":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-46 
     LABEL "46":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-47 
     LABEL "47":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-51 
     LABEL "51":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-52 
     LABEL "52":L 
     SIZE 5.6 BY 1.24
     FGCOLOR 9 .

DEFINE BUTTON B-53 
     LABEL "53":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-54 
     LABEL "54":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-55 
     LABEL "55":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-56 
     LABEL "56":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-57 
     LABEL "57":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-61 
     LABEL "61":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-62 
     LABEL "62":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-63 
     LABEL "63":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-64 
     LABEL "64":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-65 
     LABEL "65":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-66 
     LABEL "66":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-67 
     LABEL "67":L 
     SIZE 5.6 BY 1.24.

DEFINE BUTTON B-add 
     LABEL "+...":L 
     SIZE 5.6 BY 1.14 TOOLTIP "Add..."
     FONT 4.

DEFINE BUTTON B-decrease 
     LABEL "-...":L 
     SIZE 5.6 BY 1.14 TOOLTIP "Subtract..."
     FONT 4.

DEFINE BUTTON B-NEXT-MONTH 
     LABEL "+ M":L 
     SIZE 5.6 BY 1.14 TOOLTIP "Next Month".

DEFINE BUTTON B-NEXT-YEAR 
     LABEL "+ Yr":L 
     SIZE 5.6 BY 1.14 TOOLTIP "Next Year"
     FONT 4.

DEFINE BUTTON B-PREV-MONTH 
     LABEL "- M":L 
     SIZE 5.6 BY 1.14 TOOLTIP "Previous Month".

DEFINE BUTTON B-PREV-YEAR 
     LABEL "- Yr":L 
     SIZE 5.6 BY 1.14 TOOLTIP "Previous Year".

DEFINE BUTTON B-TODAY 
     LABEL "Today":L 
     SIZE 9.6 BY 1.14 TOOLTIP "Set Today's date"
     FONT 4.

DEFINE BUTTON Btn_Cancel AUTO-END-KEY DEFAULT 
     LABEL "Cancel":L 
     SIZE 9.5 BY 1.14
     BGCOLOR 8 FONT 4.

DEFINE BUTTON Btn_OK AUTO-GO DEFAULT 
     LABEL "OK":L 
     SIZE 9.5 BY 1.14 TOOLTIP "Paste Displayed Date"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE Date-FILL AS DATE FORMAT "99/99/9999":U 
     VIEW-AS FILL-IN 
     SIZE 16 BY 1.1
     BGCOLOR 8 FGCOLOR 4 FONT 23 NO-UNDO.

DEFINE VARIABLE Dis-Date AS CHARACTER FORMAT "X(256)":U 
     VIEW-AS FILL-IN 
     SIZE 42.8 BY 1.1
     BGCOLOR 15 FGCOLOR 1 FONT 4 NO-UNDO.

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 42.8 BY 9.24.

DEFINE RECTANGLE RECT-20
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 42.8 BY 1.29.

DEFINE VARIABLE val AS INTEGER FORMAT ">,>>>,>>9":U INITIAL 0 
     VIEW-AS FILL-IN 
     SIZE 11.4 BY 1
     FGCOLOR 1  NO-UNDO.

DEFINE VARIABLE Date_Type AS INTEGER 
     VIEW-AS RADIO-SET VERTICAL
     RADIO-BUTTONS 
          "&Days", 1,
"&Weeks", 2,
"&Months", 3,
"&Years", 4
     SIZE 15.2 BY 3.48
     FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.6 BY 3.71
     BGCOLOR 8 .

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 3 GRAPHIC-EDGE  NO-FILL 
     SIZE 16.2 BY 3.71
     BGCOLOR 8 .


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME FRAME-B
     Date_Type AT ROW 1.57 COL 20 NO-LABEL
     val AT ROW 2.71 COL 4 NO-LABEL
     "Value" VIEW-AS TEXT
          SIZE 8.2 BY 1.05 AT ROW 1 COL 3
          FGCOLOR 4 
     RECT-11 AT ROW 1.43 COL 1.8
     RECT-12 AT ROW 1.43 COL 19
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS TOP-ONLY NO-UNDERLINE THREE-D 
         AT COL 5.4 ROW 4.66
         SIZE 36.01 BY 5.62
         TITLE "Enter Number":L.

DEFINE FRAME FRAME-A
     B-PREV-YEAR AT ROW 1.19 COL 1.8
     B-PREV-MONTH AT ROW 1.19 COL 8
     Date-FILL AT ROW 1.19 COL 14 COLON-ALIGNED NO-LABEL
     B-NEXT-MONTH AT ROW 1.19 COL 32.6
     B-NEXT-YEAR AT ROW 1.19 COL 39.2
     Dis-Date AT ROW 2.48 COL 1.8 NO-LABEL
     B-11 AT ROW 5.57 COL 3.6
     B-12 AT ROW 5.57 COL 9.2
     B-13 AT ROW 5.57 COL 14.8
     B-14 AT ROW 5.57 COL 20.4
     B-15 AT ROW 5.57 COL 26
     B-16 AT ROW 5.57 COL 31.6
     B-17 AT ROW 5.57 COL 37.2
     B-21 AT ROW 6.81 COL 3.6
     B-22 AT ROW 6.81 COL 9.2
     B-23 AT ROW 6.81 COL 14.8
     B-24 AT ROW 6.81 COL 20.4
     B-25 AT ROW 6.81 COL 26
     B-26 AT ROW 6.81 COL 31.6
     B-27 AT ROW 6.81 COL 37.2
     B-31 AT ROW 8.05 COL 3.6
     B-32 AT ROW 8.05 COL 9.2
     B-33 AT ROW 8.05 COL 14.8
     B-34 AT ROW 8.05 COL 20.4
     B-35 AT ROW 8.05 COL 26
     B-36 AT ROW 8.05 COL 31.6
     B-37 AT ROW 8.05 COL 37.2
     B-41 AT ROW 9.33 COL 3.6
     B-42 AT ROW 9.33 COL 9.2
     B-43 AT ROW 9.33 COL 14.8
     B-44 AT ROW 9.33 COL 20.4
     B-45 AT ROW 9.33 COL 26
     B-46 AT ROW 9.33 COL 31.6
     B-47 AT ROW 9.33 COL 37.2
     B-51 AT ROW 10.57 COL 3.6
     B-52 AT ROW 10.57 COL 9.2
     B-53 AT ROW 10.57 COL 14.8
     B-54 AT ROW 10.57 COL 20.4
     B-55 AT ROW 10.57 COL 26
     B-56 AT ROW 10.57 COL 31.6
     B-57 AT ROW 10.57 COL 37.2
     B-61 AT ROW 11.76 COL 3.6
     B-62 AT ROW 11.76 COL 9.2
     B-63 AT ROW 11.76 COL 14.8
     B-64 AT ROW 11.76 COL 20.4
     B-65 AT ROW 11.76 COL 26
     B-66 AT ROW 11.76 COL 31.6
     B-67 AT ROW 11.76 COL 37.2
     Btn_OK AT ROW 13.62 COL 1.8
     Btn_Cancel AT ROW 13.62 COL 11.8
     B-TODAY AT ROW 13.62 COL 22
     B-add AT ROW 13.62 COL 32.4
     B-decrease AT ROW 13.62 COL 38.6
     RECT-19 AT ROW 4.1 COL 1.8
     RECT-20 AT ROW 4.1 COL 1.8
     "S" VIEW-AS TEXT
          SIZE 2.6 BY .62 TOOLTIP "Sunday" AT ROW 4.48 COL 5.4
          FGCOLOR 0 
     "M" VIEW-AS TEXT
          SIZE 3 BY .71 TOOLTIP "Monday" AT ROW 4.48 COL 10.6
          FGCOLOR 0 
     "T" VIEW-AS TEXT
          SIZE 2.6 BY .76 TOOLTIP "Tuesday" AT ROW 4.48 COL 16.4
          FGCOLOR 0 
     "W" VIEW-AS TEXT
          SIZE 3.4 BY .76 TOOLTIP "Wednesday" AT ROW 4.48 COL 21.8
          FGCOLOR 0 
     "T" VIEW-AS TEXT
          SIZE 2.6 BY .76 TOOLTIP "Thursday" AT ROW 4.48 COL 27.6
          FGCOLOR 0 
     "F" VIEW-AS TEXT
          SIZE 2.6 BY .76 TOOLTIP "Friday" AT ROW 4.48 COL 33.2
          FGCOLOR 0 
     "S" VIEW-AS TEXT
          SIZE 2.6 BY .62 TOOLTIP "Saturday" AT ROW 4.48 COL 38.8
          FGCOLOR 0 
    WITH 1 DOWN NO-BOX OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 44.41 BY 14.19
         BGCOLOR 8 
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
  CREATE WINDOW Calendar-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "Today Is"
         COLUMN             = 34
         ROW                = 6.76
         HEIGHT             = 14.19
         WIDTH              = 44.6
         MAX-HEIGHT         = 30.95
         MAX-WIDTH          = 159.8
         VIRTUAL-HEIGHT     = 30.95
         VIRTUAL-WIDTH      = 159.8
         RESIZE             = no
         SCROLL-BARS        = no
         STATUS-AREA        = no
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
/* SETTINGS FOR WINDOW Calendar-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* SETTINGS FOR FRAME FRAME-A
                                                                        */
/* SETTINGS FOR FILL-IN Date-FILL IN FRAME FRAME-A
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN Dis-Date IN FRAME FRAME-A
   NO-ENABLE ALIGN-L                                                    */
/* SETTINGS FOR RECTANGLE RECT-19 IN FRAME FRAME-A
   NO-ENABLE                                                            */
/* SETTINGS FOR RECTANGLE RECT-20 IN FRAME FRAME-A
   NO-ENABLE                                                            */
/* SETTINGS FOR FRAME FRAME-B
   NOT-VISIBLE                                                          */
ASSIGN 
       FRAME FRAME-B:HIDDEN           = TRUE
       FRAME FRAME-B:MOVABLE          = TRUE
       FRAME FRAME-B:SENSITIVE        = FALSE.

/* SETTINGS FOR FILL-IN val IN FRAME FRAME-B
   ALIGN-L                                                              */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(Calendar-Win)
THEN Calendar-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK FRAME FRAME-B
/* Query rebuild information for FRAME FRAME-B
     _Query            is NOT OPENED
*/  /* FRAME FRAME-B */
&ANALYZE-RESUME

 




/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME FRAME-B
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL FRAME-B Calendar-Win
ON END-ERROR OF FRAME FRAME-B /* Enter Number */
DO:
  ASSIGN VAL:screen-value = "0"
        frame frame-b:visible = false
        frame frame-a:sensitive = true.
  APPLY "GO" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-add Calendar-Win
ON CHOOSE OF B-add IN FRAME FRAME-A /* +... */
DO:
   apply "+" to self.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-decrease
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-decrease Calendar-Win
ON CHOOSE OF B-decrease IN FRAME FRAME-A /* -... */
DO:
  apply "-" to self.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-NEXT-MONTH
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-NEXT-MONTH Calendar-Win
ON CHOOSE OF B-NEXT-MONTH IN FRAME FRAME-A /* + M */
DO:
assign  dd = day(date-fill)
        mm = month(date-fill)
        yy = year(date-fill).
  m = integer(entry((if mm = 12 then 1 else mm + 1),month-days)).
  m = if (mm + 1 = 2) and (yy mod 4 = 0) then m + 1 else m .
  date-fill = date((if mm = 12 then  1 else mm + 1),
                   (if dd > m then m else dd) ,
                    if mm = 12 then yy + 1 else yy ).
  display date-fill with frame {&frame-name}.
  Run Refresh.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-NEXT-YEAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-NEXT-YEAR Calendar-Win
ON CHOOSE OF B-NEXT-YEAR IN FRAME FRAME-A /* + Yr */
DO:
assign  dd = day(date-fill)
        mm = month(date-fill)
        yy = year(date-fill).
  m = if dd = 29 and (yy + 1) mod 4 <> 0 and mm = 2 
       then 28 else dd.
  date-fill = date(mm, m, yy + 1  ).
  display date-fill with frame {&frame-name}.
  Run Refresh.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-PREV-MONTH
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-PREV-MONTH Calendar-Win
ON CHOOSE OF B-PREV-MONTH IN FRAME FRAME-A /* - M */
DO:
assign  dd = day(date-fill)
        mm = month(date-fill)
        yy = year(date-fill).
  m = integer(entry((if mm = 1 then 12 else mm - 1),month-days)).
  m = if (mm - 1 = 2) and (yy mod 4 = 0) then m + 1 else m .
  date-fill = date((if mm = 1 then  12 else mm - 1),
                   (if dd > m then m else dd) ,
                    if mm = 1 then yy - 1 else yy ).
  display date-fill with frame {&frame-name}.
  Run Refresh.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-PREV-YEAR
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-PREV-YEAR Calendar-Win
ON CHOOSE OF B-PREV-YEAR IN FRAME FRAME-A /* - Yr */
DO:
assign  dd = day(date-fill)
        mm = month(date-fill)
        yy = year(date-fill).
  m = if dd = 29 and (yy - 1) mod 4 <> 0 and mm = 2 
       then 28 else dd.
  date-fill = date(mm, m, yy - 1  ).
  display date-fill with frame {&frame-name}.
  Run Refresh.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-TODAY
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-TODAY Calendar-Win
ON CHOOSE OF B-TODAY IN FRAME FRAME-A /* Today */
DO:
  assign date-fill = today.
  display date-fill with frame {&frame-name}.
  Run Refresh.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Calendar-Win
ON CHOOSE OF Btn_OK IN FRAME FRAME-A /* OK */
DO:
  dat = date(date-fill:screen-value).
  apply "close" to this-procedure.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME FRAME-B
&Scoped-define SELF-NAME Date_Type
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Date_Type Calendar-Win
ON RETURN OF Date_Type IN FRAME FRAME-B
DO:
  assign date_type.
  apply "go" to self.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME FRAME-A
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Calendar-Win 


on choose of b-11 , b-12 , b-13 , b-14 , b-15 , b-16 , b-17 ,
             b-21 , b-22 , b-23 , b-24 , b-25 , b-26 , b-27 ,
             b-31 , b-32 , b-33 , b-34 , b-35 , b-36 , b-37 ,
             b-41 , b-42 , b-43 , b-44 , b-45 , b-46 , b-47 ,
             b-51 , b-52 , b-53 , b-54 , b-55 , b-56 , b-57 ,
             b-61 , b-62 , b-63 , b-64 , b-65 , b-66 , b-67 
do:
   date-fill = date(month(date-fill),
                    integer(self:label),
                    year(date-fill)).
   display date-fill with frame {&frame-name}.
   run display-date.
   run refresh.
end.
on + anywhere 
do:
   ASSIGN frame frame-a:sensitive = false
          frame frame-b:title = "Increment".
   prompt-for val date_type with frame frame-b.
   assign val date_type.
   IF VAL > 0 THEN DO:
      case date_type:
         when 1 then date-fill = date-fill + val.
         when 2 then date-fill = date-fill + (val * 7).
         when 3 then run lib\addmth.p (input-output date-fill, val).
         when 4 then run lib\addmth.p (input-output date-fill, val * 12).
      end case.
      frame frame-a:sensitive = true.
      display date-fill with frame {&frame-name}.
      run refresh.
   END.
end.
on - anywhere 
do:
   ASSIGN frame frame-a:sensitive = false
          frame frame-b:title = "Decrement".
   prompt-for val date_type with frame frame-b.
   assign val date_type.
          
   IF VAL <> 0 THEN DO:
      case date_type:
         when 1 then date-fill = date-fill - val.
         when 2 then date-fill = date-fill - (val * 7).
         when 3 then run lib\Submth.p (input-output date-fill,val).
         when 4 then run lib\Submth.p (input-output date-fill,val * 12).
      end case.
      frame frame-a:sensitive = true.
      display date-fill with frame {&frame-name}.
      run refresh.
   END.
end.
/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
   RUN disable_UI.

/* These events will close the window and terminate the procedure.      */
/* (NOTE: this will override any user-defined triggers previously       */
/*  defined on the window.)                                             */
ON WINDOW-CLOSE OF {&WINDOW-NAME} DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END.
ON ENDKEY, END-ERROR OF {&WINDOW-NAME} DO:
  APPLY "CLOSE":U TO THIS-PROCEDURE.
  RETURN NO-APPLY.
END. 

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  assign date-fill = dat.
         current-window:title = current-window:title + " " + string(dat).
  display date-fill with frame {&frame-name}.
  Run Refresh.
  status input "Press +/- to jump days.".
  ll = no.
  IF NOT THIS-PROCEDURE:PERSISTENT THEN
    WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Calendar-Win _DEFAULT-DISABLE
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
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(Calendar-Win)
  THEN DELETE WIDGET Calendar-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Display-Date Calendar-Win 
PROCEDURE Display-Date :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
  def var extension as char.
  case day(date-fill):
    when 1 or when 21 or when 31 then extension = "st".
    when 2 or when 22            then extension = "nd".
    when 3 or when 23            then extension = "rd".
   OtherWise extension = "th".
  end case.
  dis-date =
  entry(weekday(date-fill),days) + ", " + entry(month(date-fill),Months) + " " +
  string(day(date-fill)) + extension + " " + string(year(date-fill)).
  display dis-date with frame {&frame-name}.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Calendar-Win _DEFAULT-ENABLE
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
  DISPLAY Date-FILL Dis-Date 
      WITH FRAME FRAME-A IN WINDOW Calendar-Win.
  ENABLE B-PREV-YEAR B-PREV-MONTH B-NEXT-MONTH B-NEXT-YEAR B-11 B-12 B-13 B-14 
         B-15 B-16 B-17 B-21 B-22 B-23 B-24 B-25 B-26 B-27 B-31 B-32 B-33 B-34 
         B-35 B-36 B-37 B-41 B-42 B-43 B-44 B-45 B-46 B-47 B-51 B-52 B-53 B-54 
         B-55 B-56 B-57 B-61 B-62 B-63 B-64 B-65 B-66 B-67 Btn_OK Btn_Cancel 
         B-TODAY B-add B-decrease 
      WITH FRAME FRAME-A IN WINDOW Calendar-Win.
  {&OPEN-BROWSERS-IN-QUERY-FRAME-A}
  DISPLAY Date_Type val 
      WITH FRAME FRAME-B IN WINDOW Calendar-Win.
  ENABLE RECT-11 RECT-12 Date_Type val 
      WITH FRAME FRAME-B IN WINDOW Calendar-Win.
  {&OPEN-BROWSERS-IN-QUERY-FRAME-B}
  FRAME FRAME-B:SENSITIVE = NO.
  VIEW Calendar-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE max Calendar-Win 
PROCEDURE max :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------*/
def var m as integer.
  m = day(date-fill) + 20 - day(date-fill + 20).
  message m.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE refresh Calendar-Win 
PROCEDURE refresh :
/* -----------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
-------------------------------------------------------------*/
DO :
do with frame {&frame-name}:
  assign  dd = 1
          mm = month(date-fill)
          yy = year(date-fill)
          theday = day(date-fill)
          i = 1
          Wh = b-11:handle
          found = false.
  do while valid-handle(Wh:next-sibling):
    if wh:name = "B-1" + string(weekday(date(mm,dd,yy))) then 
    do:
       wh:label = "1".
       found = true.
    end.
    else 
    do:
       if found then 
        do:
         m = integer(entry((if mm = 12 then 1 else mm ),month-days)).
         m = if (mm = 2) and (yy mod 4 = 0) then m + 1 else m .
         if i > m then wh:label = "".
         else do:
                i = i + 1.
                wh:label = string(i).
              end.
        end.
       else wh:label = "".
    end.
    wh:font = (if i = theday then 23 else 4 ).
    m = integer(entry((if mm = 12 then 1 else mm ),month-days)).
    m = if (mm = 2) and (yy mod 4 = 0) then m + 1 else m .
    if i > m then 
       do:
         wh:label = "".
      end.
    if wh:label = "" then wh:visible = false.
      else wh:visible = true.
    Wh = Wh:next-sibling.
    
    if wh:type <> "Button" or 
       wh:label = "Today"  or 
       wh:label = "Ok"     or 
       wh:label = "Cancel" then leave.
  end.     
 end.   
END.
run display-date.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


