
{\dqprog\winapi\windows.i}

PROCEDURE GetVersionExA EXTERNAL "kernel32.dll" :
  DEFINE INPUT  PARAMETER lpVersionInfo AS LONG.
  DEFINE RETURN PARAMETER ReturnValue   AS LONG.
END PROCEDURE.

def var lpVersionInfo as memptr.
def var dwPlatformID as integer no-undo.
def var chPlatformID as char no-undo.
def var BuildNumber as integer no-undo.
def var MajorVersion as integer no-undo.
def var MinorVersion as integer no-undo.
def var ReturnValue  as integer no-undo.

set-size(lpVersionInfo)   = 148.
put-long(lpVersionInfo,1) = 148.
run GetVersionExA ( get-pointer-value(lpVersionInfo),
                    output ReturnValue).
dwPlatformID = get-long(lpVersionInfo,17).

case dwPlatformID :
  when 0 then chPlatformID = "Win32s on Windows 3.1".
  when 1 then chPlatformID = "Microsoft Windows 95".
  when 2 then chPlatformID = "Microsoft Windows NT".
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
/*
message "PlatformID="   chPlatFormId skip
        "MajorVersion=" MajorVersion skip
        "MinorVersion=" MinorVersion skip
        "BuildNumber="  BuildNumber skip
        "CSDversion="   get-string(lpVersionInfo,21) skip(1)
        "on NT, CSDversion contains version of latest Service Pack" skip
        "on 95/98, CSDversion contains arbitrary extra info, if any"
   view-as alert-box
  title "Windows version".
*/        
message chPlatFormId  skip
        trim(string(MajorVersion,">>>9")) + "." + 
        trim(string(MinorVersion,"99")) + "." +
        trim(string(BuildNumber,">>>>9")) skip(1)
        (if dwPlatformID = 2 
            then "Service Pack: " +
                 (if trim(get-string(lpVersionInfo,21)) = "" 
                     then "none" 
                     else trim(get-string(lpVersionInfo,21))
                  )
            else "") skip
   view-as alert-box
  title "Windows version".

set-size(lpVersionInfo) = 0.

/* Other Functions */
FUNCTION RunningWindows95 RETURNS LOGICAL () :
  /* returns TRUE if you are running Windows 95 */
 
  DEF VAR Win95         AS LOGICAL NO-UNDO.
  DEF VAR lpVersionInfo AS MEMPTR.
  DEF VAR dwPlatformID  AS INTEGER NO-UNDO.
  DEF VAR MinorVersion  AS INTEGER NO-UNDO.
  DEF VAR ReturnValue   AS INTEGER NO-UNDO.
 
  SET-SIZE(lpVersionInfo)   = 148.
  PUT-LONG(lpVersionInfo,1) = 148.
  RUN GetVersionExA IN hpApi( GET-POINTER-VALUE(lpVersionInfo), 
                              OUTPUT ReturnValue).
  dwPlatformID = GET-LONG(lpVersionInfo,17).
  MinorVersion = GET-BYTE(lpVersionInfo,15).
 
  Win95 = (dwPlatformId=1 AND MinorVersion=0).
 
  SET-SIZE(lpVersionInfo) = 0.
  RETURN Win95.
 
END FUNCTION.
 
FUNCTION RunningWindows98 RETURNS LOGICAL () :
  /* returns TRUE if you are running Windows 98 */
 
  DEF VAR Win98         AS LOGICAL NO-UNDO.
  DEF VAR lpVersionInfo AS MEMPTR.
  DEF VAR dwPlatformID  AS INTEGER NO-UNDO.
  DEF VAR MinorVersion  AS INTEGER NO-UNDO.
  DEF VAR ReturnValue   AS INTEGER NO-UNDO.
 
  SET-SIZE(lpVersionInfo)   = 148.
  PUT-LONG(lpVersionInfo,1) = 148.
  RUN GetVersionExA IN hpApi( GET-POINTER-VALUE(lpVersionInfo), 
                              OUTPUT ReturnValue).
  dwPlatformID = GET-LONG(lpVersionInfo,17).
  MinorVersion = GET-BYTE(lpVersionInfo,15).
 
  Win98 = (dwPlatformId=1 AND MinorVersion=10).
 
  SET-SIZE(lpVersionInfo) = 0.
  RETURN Win98.
 
END FUNCTION.
 
FUNCTION RunningWindowsNT4 RETURNS LOGICAL () :
  /* returns TRUE if you are running Windows NT4.
     I have not had a chance to test this yet */
 
  DEF VAR NT4           AS LOGICAL NO-UNDO.
  DEF VAR lpVersionInfo AS MEMPTR.
  DEF VAR dwPlatformID  AS INTEGER NO-UNDO.
  DEF VAR MajorVersion  AS INTEGER NO-UNDO.
  DEF VAR ReturnValue   AS INTEGER NO-UNDO.
 
  SET-SIZE(lpVersionInfo)   = 148.
  PUT-LONG(lpVersionInfo,1) = 148.
  RUN GetVersionExA IN hpApi( GET-POINTER-VALUE(lpVersionInfo), 
                              OUTPUT ReturnValue).
 
  dwPlatformID = GET-LONG(lpVersionInfo,17).
  MajorVersion = GET-BYTE(lpVersionInfo, 5).
 
  NT4 = (dwPlatformId=2 AND MajorVersion=4).
 
  SET-SIZE(lpVersionInfo) = 0.
  RETURN NT4.
 
END FUNCTION.
 
FUNCTION RunningWindows2000 RETURNS LOGICAL () :
  /* returns TRUE if you are running Windows 2000 */
 
  DEF VAR Win2000       AS LOGICAL NO-UNDO.
  DEF VAR lpVersionInfo AS MEMPTR.
  DEF VAR dwPlatformID  AS INTEGER NO-UNDO.
  DEF VAR MajorVersion  AS INTEGER NO-UNDO.
  DEF VAR ReturnValue   AS INTEGER NO-UNDO.
 
  SET-SIZE(lpVersionInfo)   = 148.
  PUT-LONG(lpVersionInfo,1) = 148.
  RUN GetVersionExA IN hpApi( GET-POINTER-VALUE(lpVersionInfo), 
                              OUTPUT ReturnValue).
 
  dwPlatformID = GET-LONG(lpVersionInfo,17).
  MajorVersion = GET-BYTE(lpVersionInfo, 5).
 
  Win2000 = (dwPlatformId=2 AND MajorVersion=5).
 
  SET-SIZE(lpVersionInfo) = 0.
  RETURN Win2000.
 
END FUNCTION.

FUNCTION WINGetVersion RETURNS CHARACTER () :
/*-----------------------------------------------------------------------------
  Purpose: Calls the WINAPI function GetVersionExA to determine the version
           of the Windows operating system that is running on the machine.
    Notes: Returns "95" for Windows 95, "98" for Windows 98, "NT" for Windows NT
           Returns "undef" if unable to determine platform.
------------------------------------------------------------------------------*/
 
    DEF VAR v_version-buf AS MEMPTR.
    DEF VAR v_platform-id AS INTEGER NO-UNDO.
    DEF VAR v_platform-desc AS CHAR NO-UNDO.
    DEF VAR v_major-version AS INTEGER NO-UNDO.
    DEF VAR v_minor-version AS INTEGER NO-UNDO.
    DEF VAR v_return-value  AS INTEGER NO-UNDO.
 
    SET-SIZE(v_version-buf)   = 148.
    PUT-LONG(v_version-buf,1) = 148.
 
    RUN GetVersionExA (INPUT GET-POINTER-VALUE(v_version-buf),
                       OUTPUT v_return-value).
 
    v_platform-id = GET-LONG(v_version-buf,17).
 
    CASE v_platform-id:
        WHEN 1 THEN DO:
            v_minor-version = GET-BYTE(v_version-buf,15).
            v_major-version = GET-BYTE(v_version-buf,16).
        END.
        OTHERWISE DO:
            v_major-version = GET-LONG(v_version-buf,5).
            v_minor-version = GET-LONG(v_version-buf,9).
        END.
    END.
 
    CASE v_platform-id:
        WHEN 0 THEN v_platform-desc = "3.1".
        WHEN 1 THEN
        DO:
            IF v_minor-version EQ 0 THEN v_platform-desc = "95".
            ELSE IF v_minor-version GT 0 THEN v_platform-desc = "98".
            ELSE v_platform-desc = "undef".
        END.
        WHEN 2 THEN
            v_platform-desc = "NT".
        OTHERWISE
            v_platform-desc = "undef".
    END.
 
    SET-SIZE(v_version-buf) = 0.
 
    RETURN v_platform-desc.
 
END FUNCTION.

MESSAGE "Running:" SKIP(1)
        "Win95?" RunningWindows95() SKIP
        "Win98?" RunningWindows98() SKIP
        "WinNT4?" RunningWindowsNT4() SKIP
        "Win2000?" RunningWindows2000() SKIP(1)
        "Running:" WINGetVersion() SKIP(1)
   VIEW-AS ALERT-BOX INFORMATION.
