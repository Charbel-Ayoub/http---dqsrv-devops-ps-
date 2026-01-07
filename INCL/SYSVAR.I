/* =======================================================================
         FILE: include\sysvar.i
      PURPOSE: GLOBAL SHARED System Variables.
               - Must be included in every Program.
   PARAMETERS: {1} {2}.  "NEW" 
               {2}.  "GLOBAL"
      RETURNS: 
==========================================================================*/
/*** System Variables: Initialized at Startup ***/

DEF {1} {2} SHARED VAR GL_DEMO          AS LOG  INIT False NO-UNDO.
DEF {1} {2} SHARED VAR GI_DEMO_TREC     AS INT  INIT 200 NO-UNDO.
DEF {1} {2} SHARED VAR GI_DEMO_PREC     AS INT  INIT 100 NO-UNDO.

DEF {1} {2} SHARED VAR GC_DIR           AS CHAR          NO-UNDO.
DEF {1} {2} SHARED VAR GL_DEBUG         AS LOG  INIT Yes NO-UNDO.
DEF {1} {2} SHARED VAR GL_FRAME_OVERLAY AS LOG  INIT No  NO-UNDO.
DEF {1} {2} SHARED VAR GL_CREATE_ACCESS AS LOG  INIT Yes NO-UNDO.
DEF {1} {2} SHARED VAR GL_ADMIN         AS LOG  INIT No  NO-UNDO.
DEF {1} {2} SHARED VAR GL_DEVELOP       AS LOG  INIT Yes NO-UNDO.
DEF {1} {2} SHARED VAR GC_APPLANG       AS CHAR FORMAT "9" NO-UNDO.
DEF {1} {2} SHARED VAR GL_UseLang       AS LOG  INIT Yes NO-UNDO.
DEF {1} {2} SHARED VAR GL_Network       AS LOG  NO-UNDO.
DEF {1} {2} SHARED VAR GC_Station       AS CHAR FORMAT "9999" NO-UNDO.
DEF {1} {2} SHARED VAR GI_NbrTrans      AS INT NO-UNDO.
DEF {1} {2} SHARED VAR GC_TransLst      AS CHAR NO-UNDO.
DEF {1} {2} SHARED VAR GC_LogStack      AS CHAR NO-UNDO.
DEF {1} {2} SHARED VAR GI_CoPIN         AS INT NO-UNDO.
DEF {1} {2} SHARED VAR GC_CoName        AS CHAR NO-UNDO.
DEF {1} {2} SHARED VAR GC_CoDir         AS CHAR NO-UNDO.
DEF {1} {2} SHARED VAR Gd_IssuDate      AS DATE INIT TODAY NO-UNDO.

DEF {1} {2} SHARED VAR GC_License       AS CHAR NO-UNDO.
DEF {1} {2} SHARED VAR GI_NbrUsers      AS INT NO-UNDO.
DEF {1} {2} SHARED VAR GI_NbrCos        AS INT NO-UNDO.
DEF {1} {2} SHARED VAR GC_CoNo          AS CHAR NO-UNDO.
DEF {1} {2} SHARED VAR DQ-LIB1          AS HANDLE NO-UNDO.
DEF {1} {2} SHARED VAR GH_MNU-PROCEDURE AS HANDLE NO-UNDO.
DEF {1} {2} SHARED VAR GH_MENU-ITEM     AS HANDLE NO-UNDO.
DEF {1} {2} SHARED VAR GI_RUNNING       AS INT  INIT 0 NO-UNDO.

DEF {1} {2} SHARED VAR GC_STACK         AS CHAR INIT "" NO-UNDO.
DEF {1} {2} SHARED VAR GI_STACK-NO      AS INT  INIT 0 NO-UNDO.
DEF {1} {2} SHARED VAR GH_STACK         AS WIDGET-HANDLE NO-UNDO.

/*** User Variables: Initialized When user logs in ***/

DEF {1} {2} SHARED VAR GI_UserLevel AS INT         NO-UNDO.
DEF {1} {2} SHARED VAR GI_UserNo    AS INT         NO-UNDO.
DEF {1} {2} SHARED VAR GC_UserDept  AS CHAR        NO-UNDO.
DEF {1} {2} SHARED VAR GC_UserUnits AS CHAR        NO-UNDO.
DEF {1} {2} SHARED VAR GC_UserID    AS CHAR        NO-UNDO.
DEF {1} {2} SHARED VAR GC_Language  AS CHAR        NO-UNDO.
DEF {1} {2} SHARED VAR GC_LogFile   AS CHAR        NO-UNDO.

/*  AGENCIES & POINT OF SALES GLOBAL VARIABLES */
DEF {1} {2} SHARED VAR GC_Agency        AS CHAR NO-UNDO.
DEF {1} {2} SHARED VAR GI_PartnerPIN    AS INT NO-UNDO.
DEF {1} {2} SHARED VAR GI_POSNo         AS INT NO-UNDO.
DEF {1} {2} SHARED VAR GI_OutletNo      AS INT NO-UNDO.
DEF {1} {2} SHARED VAR GC_OutletName    AS CHAR NO-UNDO.
DEF {1} {2} SHARED VAR GC_SourceKey     AS CHAR NO-UNDO.
DEF {1} {2} SHARED VAR GC_AgtCode       AS CHAR NO-UNDO.
DEF {1} {2} SHARED VAR GC_IntrodCode    AS CHAR NO-UNDO.

DEF {1} {2} SHARED STREAM SYSLOG.

/*** Accounting Variables: Initialized at Startup ***/

DEF {1} {2} SHARED VAR GC_FISCAL    AS CHAR FORMAT "9999"       NO-UNDO.

/*** System Messaging Settings - may be changed by Program ***/

DEF {1} {2} SHARED VAR MSG-FONT  AS INT INIT 23 NO-UNDO. /* TT Times New Roman Bold 11 */
DEF {1} {2} SHARED VAR MSG-COLOR AS INT INIT 15 NO-UNDO. /* White Background */ 

{INCL\GETPROG.I}
