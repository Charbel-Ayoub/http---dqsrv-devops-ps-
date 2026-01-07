/*   File: insur\reports\SetOrder.i 
  Purpose: Based on Passed Order Code and DB Table returns an Order String.
    Usage: insur\reports\SetOrder.i "POLCOM"
           1 - Product/PolicyNo
           2 - PolicyHolder
           3 - Agent/PolicyHolder
           4 - Collectore/PolicyHolder
*/
DEF INPUT  PARAMETER cOrder    AS CHAR  NO-UNDO.
DEF OUTPUT PARAMETER cOrderKey AS CHAR  NO-UNDO.
CASE cOrder:
     WHEN "1" THEN ASSIGN cOrderKey = STRING({1}.Product,"X(3)") + STRING({1}.Policy_No,"99999999").
     WHEN "2" THEN ASSIGN cOrderKey = STRING({1}.PIN,"99999999").
     WHEN "3" THEN ASSIGN cOrderKey = STRING({1}.Agt_Code,"X(4)") + STRING({1}.PIN,"99999999").
     WHEN "4" THEN DO:
          IF "{1}" = "POLCOM" THEN DO:
             IF POLCOM.Col_Code = "" THEN
                ASSIGN cOrderKey = "%" + STRING(POLCOM.Agt_Code,"XXXX") + STRING(POLCOM.ACC_PIN,"99999999").
             ELSE
                ASSIGN cOrderKey = STRING(POLCOM.Col_Code,"XXXXX") + STRING(POLCOM.ACC_PIN,"99999999").
          END.
          ELSE DO:
             FIND B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                             AND B-POLCOM.Product   = POLCOM.Product
                             AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
             IF NOT AVAILABLE B-POLCOM THEN DO:
                cOrderKey = "*ERR*".
                RETURN "".
             END.
             IF B-POLCOM.Col_Code = "" THEN
                ASSIGN cOrderKey = "%" + STRING(B-POLCOM.Agt_Code,"XXXX") + STRING(B-POLCOM.ACC_PIN,"99999999").
             ELSE
                ASSIGN cOrderKey = STRING(B-POLCOM.Col_Code,"XXXXX") + STRING(B-POLCOM.ACC_PIN,"99999999").
          END.
     END.
END CASE.
RETURN "".
