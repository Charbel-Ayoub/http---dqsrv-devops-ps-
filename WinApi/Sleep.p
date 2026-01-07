/* File: WinAPI\Sleep.p - Sleep for n Milliseconds
   Notes:
   The P4GL PAUSE function can only be used for whole seconds, not fractions 
   of seconds.
   A loop using the ETIME function can be used to wait for fractions of a 
   second, but will keep the processor busy in the current thread.
   The following call will wait for 0.5 seconds and minimize system load : 
*/
DEF INPUT PARAMETER piMilliseconds AS INT NO-UNDO.
RUN sleep ( piMilliseconds ).
RETURN "".

PROCEDURE Sleep EXTERNAL "KERNEL32":
  DEFINE INPUT  PARAMETER lMilliseconds AS LONG      NO-UNDO.
END PROCEDURE.
