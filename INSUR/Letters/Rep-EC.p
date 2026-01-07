/*----------------------------------------------------------------
/*** Cancellation of Surrender letter from Expiry***/
/*SH*/
-----------------------------------------------------------------*/
{incl\sysvar.i}

&SCOPED-DEFINE REPORT-LETTER        "ALP-L" + GC_STATION
&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"

{INCL\DQ-LOOKUP.I}

DEF       PARAMETER BUFFER LETTERS FOR LETTERS.
DEF INPUT PARAMETER        PC_Type     AS char          NO-UNDO.

DEF VAR LC_Delm                        AS CHAR init "^" NO-UNDO. 


/***************************************/

    RUN VALUE("INSUR\LETTERS\REP-SR.P") (BUFFER LETTERS,PC_Type).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

RETURN "".

