/*   File: incl\SnglMode.i
  Purpose: Make sure that system is in Single Mode
*/
RUN lib\CountUser.p (OUTPUT LI_Work).
IF LI_Work > 0 THEN DO:
   MESSAGE "Sorry, but this Process Cannot Start with" SKIP
           "Other Users Still Working on the System"   SKIP
           "Please, Ask Users to Log-off then Retry"
      VIEW-AS ALERT-BOX INFORMATION.
  &IF DEFINED(UIB_is_Running) EQ 0 &THEN
   RUN Destroy IN DQ-LIB1 (LH_MENU-ITEM).    /* Menu Item Handle  */
  &ENDIF
   IF NOT GL_Develop THEN RETURN "ERROR".
END.



