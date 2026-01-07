/*    File: insur\PackageMember.i
   Used in: PolCom.w and PolCancel.w
*/   
DEF VAR cChildList  AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   
   ASSIGN cPackageLog = "" cMainPolicy = "".
   IF NOT LL_Package THEN RETURN "".
   FIND PACKAGES WHERE PACKAGES.Rec_Type = POLCOM.Rec_Type
                   AND PACKAGES.Product = POLCOM.Product
                   AND PACKAGES.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PACKAGES THEN DO:
      MESSAGE "The Policy you're Cancelling is a Member of a Package," SKIP(1)
              "which I could'nt Find its Package Record! Very Strange though." SKIP(1)
              "You may not Proceed with this Operation!" SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
   END.
   cMainPolicy = PACKAGES.MainPolicyNo.
   IF PACKAGES.MainFlag = "1" THEN DO:
      FIND B-POLCOM WHERE B-POLCOM.Rec_Type = "1"
                      AND B-POLCOM.Product = ENTRY(1,PACKAGES.MainPolicyNo,"/")
                      AND B-POLCOM.Policy_No = INTEGER(ENTRY(2,PACKAGES.MainPolicyNo,"/"))
                       NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-POLCOM THEN DO:
         MESSAGE "The Policy you're Cancelling is a Child of Package:" PACKAGES.MainPolicyNo SKIP(1)
                 "and I could'nt Find the Main Policy!" SKIP(1)
                 "You may not Proceed with this Operation!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF B-POLCOM.Status_Code <> "C" THEN DO:
         MESSAGE "The Policy you're Cancelling is a Child of Package:" PACKAGES.MainPolicyNo SKIP(1)
                 "and in Order to Cancel it, You must Cancel the Main Policy First!" SKIP(1)
                 "You may not Proceed with this Operation!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
      IF B-POLCOM.Status_Date <> LD_Inception THEN DO:
         MESSAGE "The Policy you're Cancelling is a Child of Package:" PACKAGES.MainPolicyNo SKIP(1)
                 "The Cancellation Date of:" STRING(LD_Inception, "99/99/9999") " DOES NOT MATCH" SKIP
                 "The Main Policy Cancellation Date of:" STRING(B-POLCOM.Status_Date,"99/99/9999") SKIP(1)
                 "You may not Proceed with this Operation!" SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         RETURN "ERROR".
      END.
   END.
   ELSE DO:
      cChildList = "".
      FOR EACH PACKAGES WHERE PACKAGES.MainPolicy = cMainPolicy
                    AND PACKAGES.MainFlag = "1" NO-LOCK:
          cChildList = cChildList + "," + PACKAGES.Product + "/" + TRIM(STRING(PACKAGES.Policy_No)).
      END.
      cPackageLog = " - This is a Main Package Policy and User was Notified To Do the Same for All the Package Policies: " +
                    REPLACE(SUBSTR(cChildList,2), ",", " and ").
      MESSAGE "Attention!" SKIP(1)
              "This is a Main Package Policy that you're Cancelling," SKIP(1)
              "Therefore, you MUST Cancel the Following Member Policies:" SKIP(1)
              REPLACE(SUBSTR(cChildList,2), ",", " and ") SKIP(1)
          VIEW-AS ALERT-BOX WARNING
         TITLE "Cancelling the Main Package Policy...".
   END.
END.
RETURN "".
