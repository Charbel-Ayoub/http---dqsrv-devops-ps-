/* =======================================================================
      FILE: lib\IsRunning.p
   PURPOSE: Check if a Program is Running as a PERSISTENT Procedure
            by Checking the SESSION Procedures List.  The MODULE name
            will be stored in the 1st element of thePROCEDURE:PRIVATE-DATA
            considered as a List.
PARAMETERS: INPUT  P_MODULE
            OUTPUT P_RUNNING  as logical True or False
      Note: Another version of lib\IsRuning.p (1 n) 
            to be used with the TreeView Menus. (N.Salloum)
==========================================================================*/
DEF INPUT  PARAMETER P_MODULE  AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER P_RUNNING AS LOG  NO-UNDO.
   
DEF VAR hCurrent   AS HANDLE   NO-UNDO.
DEF VAR hNext      AS HANDLE   NO-UNDO.
DEF VAR LL_RUNNING AS LOG      NO-UNDO.
DEF VAR LL_Work    AS LOG      NO-UNDO.
DEF VAR LH_WinHandle AS HANDLE NO-UNDO.

ASSIGN hCurrent   = SESSION:FIRST-PROCEDURE
       LL_RUNNING = False.
          
DO WHILE VALID-HANDLE(hCurrent):
   hNext = IF VALID-HANDLE(hCurrent:NEXT-SIBLING) 
              THEN hCurrent:NEXT-SIBLING
              ELSE ?.
   IF ENTRY(1,hCurrent:PRIVATE-DATA,":") = P_MODULE THEN DO:
      ASSIGN LL_RUNNING = True
             LH_WinHandle = hCurrent:CURRENT-WINDOW
             LH_WinHandle:WINDOW-STATE = 3
             LL_WORK = LH_WinHandle:MOVE-TO-TOP().
      LEAVE.
   END.
   hCurrent = hNext.
END.

Assign P_RUNNING = LL_RUNNING.

RETURN "".

/* eof lib\IsRuning.p */
