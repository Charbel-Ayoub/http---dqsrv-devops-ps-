/*-----------------------------------------------------------
         File: Insur\Letters\Rep-RE.P
  Description: Printing Cancellation Letters - not requested
  Jocelyne
------------------------------------------------------------*/
DEF       PARAMETER BUFFER LETTERS FOR LETTERS.
DEF INPUT PARAMETER        PC_Type     AS char          NO-UNDO.

RUN INSUR\LETTERS\REP-AN.P(BUFFER LETTERS,PC_Type).
RETURN RETURN-VALUE.

RETURN "".

                                                    


