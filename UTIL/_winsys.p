/*
*************************************************************
* Copyright (c) 1984-1995 by Progress Software Corporation  *
*                                                           *
* All rights reserved.  No part of this program or document *
* may be  reproduced in  any form  or by  any means without *
* permission in writing from Progress Software Corporation. *
*************************************************************

Procedure:    _winsys.p
Author:       R. Ryan 
Created:      1/95
Purpose:      written by Bob Ryan (from gfs's API examples) to
              provide basic windows' system information to better
              help tech support
              
Modified on 01/15/95 by gfs - ported to Win32

*/          


define output parameter pLabel1 as char.
define output parameter pLabel2 as char.

IF OPSYS EQ "WIN32" THEN DO:
  define variable lpmemorystatus as memptr.
  define variable lpsysteminfo   as memptr.
  define variable procnum        as integer   no-undo.
  define variable proctype       as character no-undo.
  define variable PctMemInUse    as integer   no-undo.
  define variable SwapFree       as integer   no-undo.
  define variable TotPhysMem     as integer   no-undo.
  define variable FreePhysMem    as integer   no-undo.
  
  /* set up pointers */
  set-size(lpmemorystatus)   = 32.
  put-long(lpmemorystatus,1) = 32.
  set-size(lpsysteminfo)     = 40.
  
  RUN GlobalMemoryStatus (INPUT-OUTPUT lpmemorystatus).
  RUN GetSystemInfo (INPUT-OUTPUT lpsysteminfo).
  
  ASSIGN
    PctMemInUse  = GET-LONG(lpmemorystatus,5)
    TotPhysMem   = GET-LONG(lpmemorystatus,9) / 1024
    FreePhysMem  = GET-LONG(lpmemorystatus,13) / 1024
    ProcNum      = GET-SHORT(lpsysteminfo,1)
    ProcType     = STRING(GET-LONG(lpsysteminfo,25))
    SwapFree     = GET-LONG(lpmemorystatus,21) / 1024.

  CASE procnum:
    WHEN 0 THEN ProcType = "Intel "   + (IF ProcType = "586" THEN "Pentium" ELSE ProcType).
    WHEN 1 THEN ProcType = "MIPS "    + Proctype.
    WHEN 2 THEN ProcType = "ALPHA "   + Proctype.
    WHEN 3 THEN ProcType = "PowerPC " + ProcType.
    OTHERWISE ProcType = "unknown processor".
  END CASE.
   
  pLabel1 = SESSION:WINDOW-SYSTEM + " running on an " + ProcType.
  pLabel2 = "Phys. memory: " + STRING(TotPhysMem, ">,>>>,>>>K") + " -"
            + STRING(FreePhysMem, ">>,>>>,>>>K free").         
  
  /* free pointers */
  set-size(lpmemorystatus) = 0.
  set-size(lpsysteminfo)   = 0.
  
END.
ELSE DO:
  /* Win16 version */
  def var FreeRes  as int format ">>9%" no-undo.
  def var wFlags   as int no-undo.
  def var c        as int no-undo.
  def var Math     as int no-undo.
  def var CPU      as int no-undo.
  def var FreeMem  as int no-undo.
  def var ExecMode as int no-undo.
  def var WinMode  as char format "x(30)".
  def var WinMem   as dec format ">>>,>>> KB".  
  def var WinCPU   as char no-undo.
  def var Win87    as char no-undo.
  
  run GetWinFlags(output wFlags).
  run GetFreeSpace(output FreeMem).
  run GetFreeSystemResources(input 0, output FreeRes).
  
  ExecMode = wFlags.
  
  repeat c = 1 to 5:
    ExecMode = ExecMode / 2.
  end.
  
  if ExecMode MOD 2 = 0 then
    WinMode = " Windows Enhanced Mode".
  else
    WinMode = " Windows Standard Mode".
  
  WinMem = FreeMem / 1024.
   
  Math = wFlags / 1024.
  if Math MOD 2 = 0 then 
    Win87 = "".
  else
  /* gandy 
    Win87 = " (Math Co-Proc)". 
  */
     Win87 = "".
    
  assign CPU = wFlags.
  repeat c = 1 to 4:
    CPU = CPU / 2.
    if CPU MOD 2 = 0 then do:
      case c:
        when 1 then WinCPU = "286".
        when 2 then WinCPU = "386".
        when 3 then WinCPU = "486". 
        when 4 then WinCpu = "586".
      end case.  
      leave.
    end.    
  end.
  
  pLabel1 = WinCpu + WinMode + Win87.
  pLabel2 = string(WinMem,">>>,>>> KB Memory") + " (" + string(FreeRes,">>9% Free") + ")".
  
END.
/*
** Procedures ..............
*/
/* Win16 API calls */
procedure GetFreeSpace external "krnl386.exe":
  define return parameter amount as long.
end.

procedure GetWinFlags external "krnl386.exe":
  define return parameter wFlags as long.
end.

procedure GetFreeSystemResources external "user.exe":
  define input parameter flags as short.
  define return parameter res as short.
end.

/* Win32 API calls */
procedure GlobalMemoryStatus external "kernel32.dll":
  define input-output parameter lpmemorystatus as memptr.
end.

procedure GetSystemInfo external "kernel32.dll":
  define input-output parameter lpSystemInfo as memptr.
end.

