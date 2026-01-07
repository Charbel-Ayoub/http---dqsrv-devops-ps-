/*   File: lib\SetEnVar.p
  Purpose: Set a New or Change an Environement Variable
     Note: The following code will either create the environment variable
           or change it's value if it already exists.
           The changes will be LOCAL to your process only, not the entire
           machine (on Windows NT at least).
*/
DEF INPUT  PARAMETER cEnvVariable  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER cEnvValue     AS CHAR NO-UNDO.

DEF VAR iResult      AS INT  NO-UNDO.
DEF VAR cValue       AS CHAR NO-UNDO.

RUN SetEnvironmentVariableA (INPUT  cEnvVariable,
                             INPUT  cEnvValue,
                             OUTPUT iResult).
cValue = OS-GETENV(cEnvVariable).
IF iResult <> 1 OR
   cValue <> cEnvValue THEN DO:
   MESSAGE "Failed to Set Environment Valriable:" cEnvVariable SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "ERROR".
END.

PROCEDURE SetEnvironmentVariableA EXTERNAL "KERNEL32.DLL":
    DEFINE INPUT  PARAMETER chrName   AS CHARACTER.
    DEFINE INPUT  PARAMETER chrValue  AS CHARACTER.
    DEFINE RETURN PARAMETER intResult AS LONG.
END PROCEDURE.
