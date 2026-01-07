/*
GetVersionExA

Which version of windows are we running

The API is not exactly the same for the different Windows versions so it is 
sometimes usefull to know which Windows version is running. 
However the differences may disappear when Windows 95 and Windows NT mature 
(or when add-ons are installed) so checking for the Windows version may become 
less interesting: you should prefer to check for features instead versions. 

This procedure here shows what Windows version you are running 
providing it's a 32-bit version. These are: 
• Windows 3.1 with win32s 
• Windows 95 
• Windows 95 OSR 2 
• Windows 98 
• NT 3.51 
• NT 4.0 
• NT 5.0 
Windows CE also runs a subset of WIN32 but CE isn't interesting for us. 

The procedure also shows buildnumber and CSDversion. What a CSDversion is, is not always clear: on NT it's a string describing the latest installed Service Pack. On 95 it can be anything but CSDversion will be "a" if Service Pack 1 is installed. 

*/


{\dqprog\winapi\windows.i}

def var lpVersionInfo as memptr.
def var dwPlatformID as integer no-undo.
def var chPlatformID as char no-undo.
def var BuildNumber as integer no-undo.
def var MajorVersion as integer no-undo.
def var MinorVersion as integer no-undo.
def var ReturnValue  as integer no-undo.

set-size(lpVersionInfo)   = 148.
put-long(lpVersionInfo,1) = 148.
run GetVersionExA in hpApi( get-pointer-value(lpVersionInfo), 
                            output ReturnValue).
dwPlatformID = get-long(lpVersionInfo,17).

case dwPlatformID :
  when 0 then chPlatformID = "Win32s on Windows 3.1".
  when 1 then chPlatformID = "Win32 on Windows 95 or 98".
  when 2 then chPlatformID = "Win32 on Windows NT".
end.        

case dwPlatformID :
  when 1 then BuildNumber = get-short(lpVersionInfo,13).
  when 2 then BuildNumber = get-long (lpVersionInfo,13).
  /* what about 'when 0' for 3.1 with win32s ?? */
end.

/* You have Windows 95 OSR 2 if:
     dwPlatformID=1
         and 
     LOWORD(BuildNumber)=1111 (probably hex??)
   Unfortunately I have not had a chance to test that.
*/

case dwPlatformID :
  when 1 then do:
                 MinorVersion = get-byte(lpVersionInfo,15).
                 MajorVersion = get-byte(lpVersionInfo,16).
              end.
  otherwise do:
                 MajorVersion = get-long(lpVersionInfo, 5).
                 MinorVersion = get-long(lpVersionInfo, 9).
              end.
end.

message "MajorVersion=" MajorVersion skip
        "MinorVersion=" MinorVersion skip
        "BuildNumber="  BuildNumber skip
        "PlatformID="   chPlatFormId skip
        "CSDversion="   get-string(lpVersionInfo,21) skip(2)
        "on NT, CSDversion contains version of latest Service Pack" skip
        "on 95, CSDversion contains arbitrary extra info, if any"
        view-as alert-box.
        
set-size(lpVersionInfo) = 0.

/* A couple of convenient functions */


function RunningWindows95 returns logical () :
  /* returns TRUE if you are running Windows 95 */

  def var Win95         as logical no-undo.
  def var lpVersionInfo as memptr.
  def var dwPlatformID  as integer no-undo.
  def var MinorVersion  as integer no-undo.
  def var ReturnValue   as integer no-undo.

  set-size(lpVersionInfo)   = 148.
  put-long(lpVersionInfo,1) = 148.
  run GetVersionExA in hpApi( get-pointer-value(lpVersionInfo), 
                              output ReturnValue).
  dwPlatformID = get-long(lpVersionInfo,17).
  MinorVersion = get-byte(lpVersionInfo,15).

  Win95 = (dwPlatformId=1 and MinorVersion=0).
  
  set-size(lpVersionInfo) = 0.
  return Win95.

end function.

function RunningWindows98 returns logical () :
  /* returns TRUE if you are running Windows 98 */

  def var Win98         as logical no-undo.
  def var lpVersionInfo as memptr.
  def var dwPlatformID  as integer no-undo.
  def var MinorVersion  as integer no-undo.
  def var ReturnValue   as integer no-undo.

  set-size(lpVersionInfo)   = 148.
  put-long(lpVersionInfo,1) = 148.
  run GetVersionExA in hpApi( get-pointer-value(lpVersionInfo), 
                              output ReturnValue).
  dwPlatformID = get-long(lpVersionInfo,17).
  MinorVersion = get-byte(lpVersionInfo,15).

  Win98 = (dwPlatformId=1 and MinorVersion=10).
  
  set-size(lpVersionInfo) = 0.
  return Win98.

end function.

function RunningWindowsNT4 returns logical () :
  /* returns TRUE if you are running Windows NT4.
     I have not had a chance to test this yet */

  def var NT4           as logical no-undo.
  def var lpVersionInfo as memptr.
  def var dwPlatformID  as integer no-undo.
  def var MajorVersion  as integer no-undo.
  def var ReturnValue   as integer no-undo.

  set-size(lpVersionInfo)   = 148.
  put-long(lpVersionInfo,1) = 148.
  run GetVersionExA in hpApi( get-pointer-value(lpVersionInfo), 
                              output ReturnValue).

  dwPlatformID = get-long(lpVersionInfo,17).
  MajorVersion = get-byte(lpVersionInfo, 9).

  NT4 = (dwPlatformId=2 and MajorVersion=4).
  
  set-size(lpVersionInfo) = 0.
  return NT4.

end function.

function RunningWindowsNT5 returns logical () :
  /* returns TRUE if you are running Windows NT5
     although this is guesswork because NT5 is not available 
     at this moment */

  def var NT5           as logical no-undo.
  def var lpVersionInfo as memptr.
  def var dwPlatformID  as integer no-undo.
  def var MajorVersion  as integer no-undo.
  def var ReturnValue   as integer no-undo.

  set-size(lpVersionInfo)   = 148.
  put-long(lpVersionInfo,1) = 148.
  run GetVersionExA in hpApi( get-pointer-value(lpVersionInfo), 
                              output ReturnValue).

  dwPlatformID = get-long(lpVersionInfo,17).
  MajorVersion = get-byte(lpVersionInfo, 9).

  NT5 = (dwPlatformId=2 and MajorVersion=5).
  
  set-size(lpVersionInfo) = 0.
  return NT5.

end function.
