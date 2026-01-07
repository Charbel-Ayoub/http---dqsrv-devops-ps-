&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ims              PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME MAIN-FRAME

/* Temp-Table and Buffer definitions                                    */
DEFINE TEMP-TABLE T-CLAIMSTL NO-UNDO LIKE CLAIMSTL.


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS MAIN-FRAME 
/*------------------------------------------------------------------------
        File: insur\claims\ClaimStl.w
 Description: Setup Claim Settlement Limit /User / Product
      Author: N. Salloum
     Created: 15/01/99 -  8:23 am
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

{incl\sysvar.i}
{incl\Dialog.i}
{incl\VoidWin.i}

/* DEFINITIONS: *****************************************************/

DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LL_CanDoIt      AS LOG  NO-UNDO.
DEF VAR LL_Changed      AS LOG  NO-UNDO.
DEF VAR LL_Saved        AS LOG  NO-UNDO.
DEF VAR LI_Nbr          AS INT  NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.
DEF VAR LC_List         AS CHAR NO-UNDO.
DEF VAR LC_Key          AS CHAR NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-PRODLIM NO-UNDO
    FIELD Key          LIKE CLAIMSTL.StlKey
    FIELD Product      LIKE PRODUCT.Product
    FIELD Limit        AS INT LABEL "Product Limit" FORMAT ">>>,>>>,>>9"
    INDEX T-PRODLIM Key Product.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE DIALOG-BOX
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME MAIN-FRAME
&Scoped-define BROWSE-NAME MAIN-BRW

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES USERS CLAIMSTL T-PRODLIM PRODUCT

/* Definitions for BROWSE MAIN-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-MAIN-BRW USERS.User_Id USERS.User_Name ~
CLAIMSTL.StlAmt 
&Scoped-define ENABLED-FIELDS-IN-QUERY-MAIN-BRW CLAIMSTL.StlAmt 
&Scoped-define ENABLED-TABLES-IN-QUERY-MAIN-BRW CLAIMSTL
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-MAIN-BRW CLAIMSTL
&Scoped-define QUERY-STRING-MAIN-BRW FOR EACH USERS NO-LOCK, ~
      EACH CLAIMSTL WHERE CLAIMSTL.StlKey = ENCODE(CAPS(USERS.User_Id)) NO-LOCK
&Scoped-define OPEN-QUERY-MAIN-BRW OPEN QUERY MAIN-BRW FOR EACH USERS NO-LOCK, ~
      EACH CLAIMSTL WHERE CLAIMSTL.StlKey = ENCODE(CAPS(USERS.User_Id)) NO-LOCK.
&Scoped-define TABLES-IN-QUERY-MAIN-BRW USERS CLAIMSTL
&Scoped-define FIRST-TABLE-IN-QUERY-MAIN-BRW USERS
&Scoped-define SECOND-TABLE-IN-QUERY-MAIN-BRW CLAIMSTL


/* Definitions for BROWSE PROD-BRW                                      */
&Scoped-define FIELDS-IN-QUERY-PROD-BRW T-PRODLIM.Product PRODUCT.Prod_Desc T-PRODLIM.Limit   
&Scoped-define ENABLED-FIELDS-IN-QUERY-PROD-BRW T-PRODLIM.Limit   
&Scoped-define ENABLED-TABLES-IN-QUERY-PROD-BRW T-PRODLIM
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-PROD-BRW T-PRODLIM
&Scoped-define SELF-NAME PROD-BRW
&Scoped-define QUERY-STRING-PROD-BRW FOR EACH T-PRODLIM, ~
                  EACH PRODUCT WHERE PRODUCT.Product = T-PRODLIM.Product NO-LOCK
&Scoped-define OPEN-QUERY-PROD-BRW OPEN QUERY {&SELF-NAME}        FOR EACH T-PRODLIM, ~
                  EACH PRODUCT WHERE PRODUCT.Product = T-PRODLIM.Product NO-LOCK.
&Scoped-define TABLES-IN-QUERY-PROD-BRW T-PRODLIM PRODUCT
&Scoped-define FIRST-TABLE-IN-QUERY-PROD-BRW T-PRODLIM
&Scoped-define SECOND-TABLE-IN-QUERY-PROD-BRW PRODUCT


/* Definitions for DIALOG-BOX MAIN-FRAME                                */
&Scoped-define OPEN-BROWSERS-IN-QUERY-MAIN-FRAME ~
    ~{&OPEN-QUERY-MAIN-BRW}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Bn_Edit Btn_Print Btn_Cancel MAIN-BRW ~
PROD-BRW RECT-80 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Bn_Add 
     IMAGE-UP FILE "icons\new_u":U
     IMAGE-DOWN FILE "icons\new_d":U
     IMAGE-INSENSITIVE FILE "icons\new_h":U
     LABEL "Add Product":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Add Product"
     FONT 4.

DEFINE BUTTON Bn_Edit 
     IMAGE-UP FILE "icons\edit_u":U
     IMAGE-DOWN FILE "icons\edit_d":U
     IMAGE-INSENSITIVE FILE "icons\edit_h":U
     LABEL "&Edit Limits":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Edit Claim Limits"
     FONT 4.

DEFINE BUTTON Bn_Save 
     IMAGE-UP FILE "icons\save_u":U
     IMAGE-DOWN FILE "icons\save_d":U
     IMAGE-INSENSITIVE FILE "icons\save_h":U
     LABEL "Save":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Save Limits"
     FONT 4.

DEFINE BUTTON Btn_Cancel DEFAULT 
     IMAGE-UP FILE "icons\close_u":U
     IMAGE-DOWN FILE "icons\close_d":U
     IMAGE-INSENSITIVE FILE "icons\close_h":U
     LABEL "Close":L 
     SIZE 5.6 BY 1.24 TOOLTIP "Close"
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print 
     IMAGE-UP FILE "icons\print_u":U
     IMAGE-DOWN FILE "icons\print_d":U
     IMAGE-INSENSITIVE FILE "icons\print_h":U
     LABEL "Print Limits" 
     SIZE 5.6 BY 1.24 TOOLTIP "Print Limits"
     BGCOLOR 8 FONT 4.

DEFINE VARIABLE LC_Product AS CHARACTER FORMAT "X(3)":U 
     LABEL "Product" 
     VIEW-AS FILL-IN 
     SIZE 9 BY 1.1 TOOLTIP "Enter * to Add ALL Products"
     BGCOLOR 15 FGCOLOR 1  NO-UNDO.

DEFINE RECTANGLE RECT-80
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL 
     SIZE 70 BY 1.57.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY MAIN-BRW FOR 
      USERS, 
      CLAIMSTL SCROLLING.

DEFINE QUERY PROD-BRW FOR 
      T-PRODLIM, 
      PRODUCT SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS MAIN-BRW MAIN-FRAME _STRUCTURED
  QUERY MAIN-BRW NO-LOCK DISPLAY
      USERS.User_Id FORMAT "X(12)":U COLUMN-FGCOLOR 4 COLUMN-FONT 4
      USERS.User_Name COLUMN-LABEL "User Name" FORMAT "X(30)":U
            WIDTH 30.2 COLUMN-FONT 4
      CLAIMSTL.StlAmt COLUMN-LABEL "Claim Limit /USD" FORMAT ">>>,>>>,>>9":U
            WIDTH 18.2
  ENABLE
      CLAIMSTL.StlAmt
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 66.4 BY 16.38
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 EXPANDABLE TOOLTIP "Users with Claim Settlement Capacity".

DEFINE BROWSE PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS PROD-BRW MAIN-FRAME _FREEFORM
  QUERY PROD-BRW DISPLAY
      T-PRODLIM.Product FORMAT "X(8)"  LABEL "Product" COLUMN-FGCOLOR 4 COLUMN-FONT 4
     PRODUCT.Prod_Desc FORMAT "X(40)" COLUMN-FGCOLOR 1 COLUMN-FONT 4
     T-PRODLIM.Limit
  ENABLE
     T-PRODLIM.Limit
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 70 BY 13.81
         BGCOLOR 15 FGCOLOR 1 FONT 4 ROW-HEIGHT-CHARS .67 EXPANDABLE.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME MAIN-FRAME
     Bn_Add AT ROW 1.33 COL 70.2 HELP
          "Change Limits"
     Bn_Edit AT ROW 1.33 COL 76 HELP
          "Change Limits"
     Bn_Save AT ROW 1.33 COL 120.2 HELP
          "Change Limits"
     Btn_Print AT ROW 1.33 COL 126.8 HELP
          "Save Claim Record"
     Btn_Cancel AT ROW 1.33 COL 133
     MAIN-BRW AT ROW 1.38 COL 2
     LC_Product AT ROW 1.38 COL 90.2 COLON-ALIGNED
     PROD-BRW AT ROW 2.76 COL 69.2
     RECT-80 AT ROW 1.14 COL 69.2
     "Note: Set Product Limit to Zero to Delete a Product." VIEW-AS TEXT
          SIZE 58.2 BY .67 AT ROW 16.86 COL 69.6
          FGCOLOR 4 FONT 4
     SPACE(13.19) SKIP(0.46)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         FONT 8
         TITLE "Claim Settlement Limits":L.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: DIALOG-BOX
   Temp-Tables and Buffers:
      TABLE: T-CLAIMSTL T "?" NO-UNDO ims CLAIMSTL
   END-TABLES.
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX MAIN-FRAME
                                                                        */
/* BROWSE-TAB MAIN-BRW Btn_Cancel MAIN-FRAME */
/* BROWSE-TAB PROD-BRW LC_Product MAIN-FRAME */
ASSIGN 
       FRAME MAIN-FRAME:SCROLLABLE       = FALSE.

/* SETTINGS FOR BUTTON Bn_Add IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR BUTTON Bn_Save IN FRAME MAIN-FRAME
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN LC_Product IN FRAME MAIN-FRAME
   NO-DISPLAY NO-ENABLE                                                 */
ASSIGN 
       LC_Product:HIDDEN IN FRAME MAIN-FRAME           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE MAIN-BRW
/* Query rebuild information for BROWSE MAIN-BRW
     _TblList          = "ims.USERS,ims.CLAIMSTL WHERE ims.USERS ..."
     _Options          = "NO-LOCK"
     _JoinCode[2]      = "CLAIMSTL.StlKey = ENCODE(CAPS(USERS.User_Id))"
     _FldNameList[1]   > ims.USERS.User_Id
"USERS.User_Id" ? ? "character" ? 4 4 ? ? ? no ? no no ? yes no no "U" "" ""
     _FldNameList[2]   > ims.USERS.User_Name
"USERS.User_Name" "User Name" ? "character" ? ? 4 ? ? ? no ? no no "30.2" yes no no "U" "" ""
     _FldNameList[3]   > ims.CLAIMSTL.StlAmt
"CLAIMSTL.StlAmt" "Claim Limit /USD" ? "integer" ? ? ? ? ? ? yes ? no no "18.2" yes no no "U" "" ""
     _Query            is OPENED
*/  /* BROWSE MAIN-BRW */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK DIALOG-BOX MAIN-FRAME
/* Query rebuild information for DIALOG-BOX MAIN-FRAME
     _Options          = "SHARE-LOCK"
     _Query            is NOT OPENED
*/  /* DIALOG-BOX MAIN-FRAME */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE PROD-BRW
/* Query rebuild information for BROWSE PROD-BRW
     _START_FREEFORM
OPEN QUERY {&SELF-NAME}
       FOR EACH T-PRODLIM,
           EACH PRODUCT WHERE PRODUCT.Product = T-PRODLIM.Product NO-LOCK.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE PROD-BRW */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME MAIN-FRAME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-FRAME MAIN-FRAME
ON END-ERROR OF FRAME MAIN-FRAME /* Claim Settlement Limits */
DO:
   RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Add MAIN-FRAME
ON CHOOSE OF Bn_Add IN FRAME MAIN-FRAME /* Add Product */
DO:
   DISABLE Bn_Add Bn_Edit MAIN-BRW PROD-BRW Btn_Print
      WITH FRAME MAIN-FRAME.
   LC_Product = "".
   DISPLAY LC_Product
      WITH FRAME MAIN-FRAME.
   ENABLE LC_Product
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO LC_Product.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Edit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Edit MAIN-FRAME
ON CHOOSE OF Bn_Edit IN FRAME MAIN-FRAME /* Edit Limits */
DO:
   ASSIGN CLAIMSTL.StlAmt:READ-ONLY IN BROWSE MAIN-BRW = no
          T-PRODLIM.Limit:READ-ONLY IN BROWSE PROD-BRW = no
          LL_Changed = yes
          LL_Saved   = no
          Bn_Add:SENSITIVE = yes
          Bn_Edit:SENSITIVE = no
          Bn_Save:SENSITIVE = yes
          Btn_Cancel:TOOLTIP = "Cancel Changes".
   FOR EACH CLAIMSTL NO-LOCK:
       CREATE T-CLAIMSTL.
       BUFFER-COPY   CLAIMSTL
                TO T-CLAIMSTL.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Bn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Bn_Save MAIN-FRAME
ON CHOOSE OF Bn_Save IN FRAME MAIN-FRAME /* Save */
DO:
   LL_Saved = yes.
   RUN SaveLimits.
   APPLY "CHOOSE" TO Btn_Cancel.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Cancel MAIN-FRAME
ON CHOOSE OF Btn_Cancel IN FRAME MAIN-FRAME /* Close */
DO:
   IF LL_Saved OR NOT LL_Changed THEN RETURN.
   LL_Work = no.
   MESSAGE "Sure you want to CANCEL ALL your Changes" SKIP
           "and RESTORE the Original Limits?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN NO-APPLY.
   
   FOR EACH T-CLAIMSTL NO-LOCK:
       FIND CLAIMSTL WHERE CLAIMSTL.StlKey = T-CLAIMSTL.StlKey EXCLUSIVE-LOCK NO-ERROR.
       IF AVAILABLE CLAIMSTL THEN DO:
          BUFFER-COPY T-CLAIMSTL
                   TO CLAIMSTL.
       END.
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME LC_Product
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-FRAME
ON LEAVE OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
   ASSIGN LC_Product.
   ENABLE Bn_Add Bn_Edit Btn_Cancel MAIN-BRW PROD-BRW Btn_Print
      WITH FRAME MAIN-FRAME.
   HIDE LC_Product
     IN FRAME MAIN-FRAME.
   IF LC_Product = "*" THEN DO:
      FOR EACH PRODUCT NO-LOCK:
          FIND T-PRODLIM WHERE T-PRODLIM.Key = LC_Key
                           AND T-PRODLIM.Product = PRODUCT.Product NO-LOCK NO-ERROR.
          IF NOT AVAILABLE T-PRODLIM THEN DO:
             CREATE T-PRODLIM.
             ASSIGN T-PRODLIM.Key = LC_Key
                    T-PRODLIM.Product = PRODUCT.Product
                    T-PRODLIM.Limit = 0.
          END.
      END.
   END.
   ELSE DO:
      FIND PRODUCT WHERE PRODUCT.Product = LC_Product NO-LOCK NO-ERROR.
      IF NOT AVAILABLE PRODUCT THEN DO:
         MESSAGE "Invalid Product Code:" LC_Product
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.      
      END.
      FIND T-PRODLIM WHERE T-PRODLIM.Key = LC_Key
                       AND T-PRODLIM.Product = LC_Product NO-LOCK NO-ERROR.
      IF AVAILABLE T-PRODLIM THEN DO:
         MESSAGE "Product Code:" LC_Product "Already Exists!"
            VIEW-AS ALERT-BOX ERROR.
         RETURN NO-APPLY.      
      END.
      CREATE T-PRODLIM.
      ASSIGN T-PRODLIM.Key = LC_Key
             T-PRODLIM.Product = LC_Product
             T-PRODLIM.Limit = 0.
   END.
   OPEN QUERY PROD-BRW
        FOR EACH T-PRODLIM WHERE T-PRODLIM.Key = LC_Key,
            EACH PRODUCT WHERE PRODUCT.Product = T-PRODLIM.Product NO-LOCK.
   DISPLAY PROD-BRW 
      WITH FRAME MAIN-FRAME.
   APPLY "ENTRY" TO MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL LC_Product MAIN-FRAME
ON RETURN OF LC_Product IN FRAME MAIN-FRAME /* Product */
DO:
  APPLY "LEAVE" TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&Scoped-define SELF-NAME MAIN-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON ENTRY OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
  RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL MAIN-BRW MAIN-FRAME
ON VALUE-CHANGED OF MAIN-BRW IN FRAME MAIN-FRAME
DO:
    RUN OVC-MAIN-BRW.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME PROD-BRW
&Scoped-define SELF-NAME PROD-BRW
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL PROD-BRW MAIN-FRAME
ON VALUE-CHANGED OF PROD-BRW IN FRAME MAIN-FRAME
DO:
   IF AVAILABLE T-PRODLIM THEN DO:
      
   END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME MAIN-BRW
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK MAIN-FRAME 


/* ***************************  Main Block  *************************** */
RUN lib\CanDoIt.p  ("CLAIMSTL", "SET-LIMITS", OUTPUT LL_CandoIt).

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = VOID-WIN.

/* Add Trigger to equate WINDOW-CLOSE to END-ERROR                      */
ON WINDOW-CLOSE OF FRAME {&FRAME-NAME} APPLY "END-ERROR":U TO SELF.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
   IF NOT LL_CanDoIt THEN DO:
      MESSAGE "You're not allowed to Set Claim Settlement Limits!" SKIP(1)
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK.
   END.

   RUN AdjustClaimLimits.
   IF RETURN-VALUE = "ERROR" THEN LEAVE MAIN-BLOCK.
   RUN enable_UI.
   ASSIGN CLAIMSTL.StlAmt:READ-ONLY IN BROWSE MAIN-BRW = yes
          T-PRODLIM.Limit:READ-ONLY IN BROWSE PROD-BRW = yes
          LL_Changed = no
          LL_Saved   = no.
   APPLY "VALUE-CHANGED" TO MAIN-BRW.
   WAIT-FOR CHOOSE OF Btn_Cancel.
END.
RUN disable_UI.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
                             ELSE RETURN.
&ENDIF

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE AdjustClaimLimits MAIN-FRAME 
PROCEDURE AdjustClaimLimits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DEF VAR i           AS INT    NO-UNDO.
DEF VAR LI_Nbr      AS INT    NO-UNDO.
DEF VAR LC_User     AS CHAR   NO-UNDO.
DEF VAR LC_Key      AS CHAR   NO-UNDO.
DEF VAR LC_Keys     AS CHAR   NO-UNDO.
DEF VAR LC_Users    AS CHAR   NO-UNDO.
DEF VAR LL_Work     AS LOG    NO-UNDO.

FIND ACCESS WHERE ACCESS.Module = "CLAIMS" 
              AND ACCESS.Button = "SETTLE-CLAIM" NO-LOCK NO-ERROR.
IF NOT AVAILABLE ACCESS THEN DO:
   MESSAGE "Claim Settlement Security Record is Not Found!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
IF TRIM(ACCESS.Users) = "" OR
   INDEX(ACCESS.Users, "*") > 0 OR   
   INDEX(ACCESS.Users, "!") > 0 THEN DO:
   MESSAGE "Claim Settlement Security Record is Invalid" SKIP
           "It must Contain Explicit User Names w/o Negation!" SKIP(1)
           "Use Security Administration Process to Correct" SKIP
           "the Security Record then Retry." SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.
   
ASSIGN LI_Nbr  = NUM-ENTRIES(ACCESS.Users)
       LC_Keys = "".

FOR EACH USERS NO-LOCK:
   ASSIGN LC_Key   = ENCODE(CAPS(USERS.User_Id))
          LC_Keys  = LC_Keys  + "," + LC_Key
          LC_Users = LC_Users + "," + USERS.User_Id.
END.

ASSIGN LC_Keys  = SUBSTR(LC_Keys,2)
       LC_Users = SUBSTR(LC_Users,2).

DO i = 1 TO LI_Nbr:
   ASSIGN LC_User = ENTRY(i, ACCESS.Users)
          LC_Key  = ENCODE(CAPS(LC_User)).
   FIND CLAIMSTL WHERE CLAIMSTL.StlKey = LC_Key NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CLAIMSTL THEN DO:
      CREATE CLAIMSTL.
      ASSIGN CLAIMSTL.StlKey  = LC_Key
             CLAIMSTL.StlProd = ""
             CLAIMSTL.StlAmt  = 0.
   END.
END.

FOR EACH CLAIMSTL:
    ASSIGN i = LOOKUP(CLAIMSTL.StlKey, LC_Keys).
    IF i = 0 THEN DO:
       DELETE CLAIMSTL.
       NEXT.
    END.
    LC_User = ENTRY(i, LC_Users).
    IF LOOKUP(LC_User,ACCESS.Users) = 0 THEN DO:
       LL_Work = no.
       MESSAGE "User:" LC_User "Has a Claim Settlement Limit," SKIP
               "without Being Allowed to Process any Claim" SKIP(1)
               "Would you like to DELETE his Limit?" SKIP(1)
          VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
         TITLE "Please Confirm..."
        UPDATE LL_Work.
       IF LL_Work THEN DO:
          DELETE CLAIMSTL.
          NEXT.
       END.
    END.
    IF CLAIMSTL.StlProd <> "" THEN DO:
       LI_Nbr = NUM-ENTRIES(CLAIMSTL.StlProd).
       DO i = 1 TO LI_Nbr BY 2:
         CREATE T-PRODLIM.
         ASSIGN T-PRODLIM.Key     = CLAIMSTL.StlKey
                T-PRODLIM.Product = ENTRY(i, CLAIMSTL.StlProd)
                T-PRODLIM.Limit   = DECIMAL(ENTRY(i + 1, CLAIMSTL.StlProd)).
       END.
    END. 
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI MAIN-FRAME  _DEFAULT-DISABLE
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI MAIN-FRAME  _DEFAULT-ENABLE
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
  ENABLE Bn_Edit Btn_Print Btn_Cancel MAIN-BRW PROD-BRW RECT-80 
      WITH FRAME MAIN-FRAME.
  {&OPEN-BROWSERS-IN-QUERY-MAIN-FRAME}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE OVC-MAIN-BRW MAIN-FRAME 
PROCEDURE OVC-MAIN-BRW :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
    IF AVAILABLE CLAIMSTL THEN DO:
       ASSIGN PROD-BRW:TOOLTIP = USERS.User_Id + " Limits /Product"
              LC_Key = CLAIMSTL.StlKey.
       OPEN QUERY PROD-BRW
              FOR EACH T-PRODLIM WHERE T-PRODLIM.Key = CLAIMSTL.StlKey,
                  EACH PRODUCT WHERE PRODUCT.Product = T-PRODLIM.Product NO-LOCK.
       DISPLAY PROD-BRW 
          WITH FRAME MAIN-FRAME.
    END.
    ELSE DO:
       ASSIGN PROD-BRW:VISIBLE = no.
    END.
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE SaveLimits MAIN-FRAME 
PROCEDURE SaveLimits :
/*------------------------------------------------------------------------------
  Purpose:     
------------------------------------------------------------------------------*/
DO WITH FRAME MAIN-FRAME:
   FOR EACH T-PRODLIM NO-LOCK
       BREAK BY T-PRODLIM.Key:
       IF FIRST-OF(T-PRODLIM.Key) THEN DO:
          ASSIGN LC_List = "".
       END.
       IF T-PRODLIM.Limit > 0 THEN DO:
          LC_List = LC_List + "," + T-PRODLIM.Product + 
                                     "," + TRIM(STRING(T-PRODLIM.Limit,">>>>>>>>9")).
       END.
       IF LAST-OF(T-PRODLIM.Key) THEN DO:
          IF LC_List <> "" THEN 
             LC_List = SUBSTR(LC_List,2).
          FIND CLAIMSTL WHERE CLAIMSTL.StlKey = T-PRODLIM.Key 
                        EXCLUSIVE-LOCK NO-ERROR.
          IF AVAILABLE CLAIMSTL THEN DO:
             ASSIGN CLAIMSTL.StlProd = LC_List.
          END.
       END.
   END.
   RUN SysLog IN DQ-LIB1 ("CLAIM - USERS SETTLEMENT LIMITS WERE CHANGED").
END.
RETURN "".
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

