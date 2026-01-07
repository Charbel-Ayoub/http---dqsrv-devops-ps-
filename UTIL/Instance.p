/* Detecting multiple single-user sessions 
   Author : Andrew Goodspeed	Financial Software, Inc.
	(770)662-0404		680 Engineering Drive, Suite 120
	fax (770)662-8413	Norcross, GA  30092
	fsi1@mindspring.com

The way to find out the number of progress sessions invoked is through dll
calls.  Here is an (hopefully functional) example.

This should obviously be placed early on in your start up program.  The
limit value is being passed from the icon through -param, to allow for
overriding of the default of 1.
*/

DEFINE VARIABLE progress-handle          AS INTEGER NO-UNDO.
DEFINE VARIABLE progress-instances       AS INTEGER NO-UNDO.
DEFINE VARIABLE progress-instances-limit AS INTEGER NO-UNDO.

ASSIGN progress-instances-limit = INTEGER(SESSION:PARAMETER) NO-ERROR.
IF    progress-instances-limit EQ ?
   OR progress-instances-limit LT 1
   THEN ASSIGN progress-instances-limit = 1.

RUN GetModuleHandle(OUTPUT progress-handle,
                    INPUT  "_prowin.exe").

RUN GetModuleUsage(OUTPUT progress-instances,
                   INPUT  progress-handle).

IF progress-instances GT progress-instances-limit THEN DO:
  MESSAGE "Your session is the Progress instances N" progress-instances
  VIEW-AS ALERT-BOX.
  QUIT.
END.

PROCEDURE GetModuleHandle EXTERNAL "Kernel" :
  DEFINE RETURN  PARAMETER dll-return      AS SHORT.
  DEFINE INPUT      PARAMETER dll-module-name AS CHARACTER.
END PROCEDURE.

PROCEDURE GetModuleUsage EXTERNAL "Kernel" :
  DEFINE RETURN PARAMETER dll-return AS SHORT.
  DEFINE INPUT     PARAMETER dll-module AS SHORT.
END PROCEDURE.

