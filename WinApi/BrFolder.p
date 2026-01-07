/* ==========================================================
   File: WinAPI\BrFolder.p
   ========================================================== */

define input  parameter DialogTitle as char no-undo.
define output parameter FolderName  as char no-undo.
define output parameter Canceled    as logical no-undo.

procedure SHBrowseForFolder external "shell32" :
   define input  parameter  lpbi         as long.
   define return parameter  lpItemIDList as long.
end procedure.

procedure SHGetPathFromIDList external "shell32" :
   define input  parameter  lpItemIDList as long.
   define output parameter  pszPath      as char.
end procedure.

def var MAX_PATH       as integer initial 260.
def var lpbi           as memptr.  /* pointer to BROWSEINFO structure */
def var pszDisplayName as memptr.
def var lpszTitle      as memptr.
def var lpItemIDList   as integer no-undo.

set-size(lpbi)           = 32.
set-size(pszDisplayName) = MAX_PATH.
set-size(lpszTitle)      = length(DialogTitle) + 1.

put-string(lpszTitle,1)  = DialogTitle.

put-long(lpbi, 1) = 0.  /* hwnd for parent */
put-long(lpbi, 5) = 0.
put-long(lpbi, 9) = get-pointer-value(pszDisplayName).
put-long(lpbi,13) = get-pointer-value(lpszTitle).
put-long(lpbi,17) = 1. /* BIF_RETURNONLYFSDIRS = only accept a file system directory */
put-long(lpbi,21) = 0. /* lpfn, callback function */
put-long(lpbi,25) = 0. /* lParam for lpfn */
put-long(lpbi,29) = 0.

run SHBrowseForFolder( input  get-pointer-value(lpbi), 
                       output lpItemIDList ).

/* parse the result: */
if lpItemIDList=0 then do:
   Canceled   = yes.
   FolderName = "".
end.
else do:
   Canceled = No.
   FolderName = fill(" ", MAX_PATH).
   run SHGetPathFromIDList(lpItemIDList, output FolderName).
   FolderName = trim(FolderName).
end.   

/* free memory: */
set-size(lpbi)=0.
set-size(pszDisplayName)=0.
set-size(lpszTitle)=0.

/* memory leak:
   lpItemIDList still points to something 
   but I don't know how to free it from Progress */
RETURN "".
