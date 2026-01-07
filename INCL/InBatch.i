/*  File: incl\InBatch.i
 Purpose: Make Sure the Calling Program is Running in BATCH-MODE
*/
&IF {&BATCH-MODE} <> {1} &THEN
MESSAGE "This Program is NOT Supposed to RUN with User-Interface!" SKIP(1)
   VIEW-AS ALERT-BOX ERROR.
RETURN.
&ENDIF

