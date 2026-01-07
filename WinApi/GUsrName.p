/* File: WinAPI\GUsrName.p - Get Logged in Windows User Name*/
{\dqprog\winapi\windows.i}

DEF OUTPUT PARAMETER pcUserName AS CHAR NO-UNDO.
DEF VAR UserName AS CHAR NO-UNDO.

procedure WinUserName :
   define output parameter name as char.

   def var RetValue as integer no-undo.
   def var nr       as integer no-undo initial 100.
   name = fill(" ", nr).
   run GetUserName{&A} in hpApi (input-output name,
                                 input-output nr,
                                 OUTPUT RetValue).
end procedure.

RUN WinUserName(OUTPUT UserName).
ASSIGN pcUserName = UserName.
RETURN "".
