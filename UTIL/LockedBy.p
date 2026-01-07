/* File: util\LockedBy.p 
*/
DEF INPUT PARAMETER pRecID AS INT NO-UNDO.
DEF INPUT PARAMETER pTable AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER pMessage AS CHAR NO-UNDO.

DEF VAR iFile-num AS INT NO-UNDO.

FIND _file WHERE _file-name = pTable NO-LOCK NO-ERROR.
IF NOT AVAILABLE _file THEN RETURN "BAD-TABLE".
ASSIGN iFile-num = _file._file-num.
FIND FIRST _lock WHERE _lock-recid = pRecID
                   AND _lock-table = iFile-num
                   AND _lock-flag = "X" NO-LOCK NO-ERROR.
IF NOT AVAILABLE _lock THEN RETURN "NOT-LOCKED".
FIND FIRST _connect WHERE _connect-usr = _lock._lock-usr NO-LOCK NO-ERROR.
IF NOT AVAILABLE _connect THEN RETURN ("USR:" + TRIM(STRING(_lock._lock-usr)) + "-NO-CONNECTION").
ASSIGN pMessage = "Record is LOCKED by: " + _connect-name + CHR(10) +
                  "on Station: " + _connect-device.
RETURN "".
