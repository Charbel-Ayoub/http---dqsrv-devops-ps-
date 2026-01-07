/*   File: insur\prod\SNA\CILDel.p
  Purpose: Delete Individual Medical SMA Record
*/

DEF INPUT PARAMETER PI_PolSerNo AS INT NO-UNDO.

  FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE POLCOM THEN DO:
     MESSAGE "Could Not Find Policy Record," SKIP
             "    in order to Delete SMA!"   SKIP(1)
             "SMA records will NOT be Deleted!"
        VIEW-AS ALERT-BOX ERROR.
     RETURN "NOT-FOUND".
  END.
  FOR EACH MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                     AND MSMADEP.Policy_No = PI_PolSerNo:
      DELETE MSMADEP.
  END.
RETURN "".

/* eof insur\prod\SNA\CILDel.p */
