/*   File: insur\ManRICss.i
  Purpose: Create Manual R/I Cessions & Facultative 
    Notes: Use for Old System Records w/o R/I Records 
*/
DO:
   FIND FIRST CESSION WHERE CESSION.Product    = POLCOM.Product
                        AND CESSION.Policy_No  = POLCOM.Policy_No
                        AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo
                        AND CESSION.Rec_Sign   = "0" NO-LOCK NO-ERROR.
   IF AVAILABLE CESSION THEN RETURN "".
   IF NOT POLCOM.OldSystem THEN DO:
      MESSAGE "Could Not Find R/I Cession(s)!"
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   MESSAGE "Old System Record has No R/I Cession(s) on File," SKIP(1)
           "Please, Create Manual R/I Cession(s), then Retry." SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "NO-RICESS".
END.
RETURN "".
/* eof insur\ManRICss.i */
