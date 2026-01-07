/*   File: insur\prod\UPolSMA.p
  Purpose: Update POLSMA
*/

DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.

DEF SHARED VAR GC_CoDir AS CHAR NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.

DEF VAR n      AS INT NO-UNDO.
DEF VAR i      AS INT NO-UNDO.
DEF VAR cIndex AS CHAR NO-UNDO.
DEF VAR cWork  AS CHAR NO-UNDO.

CASE PRODUCT.TemplateCode:
     WHEN "AMI" THEN DO:
          FIND SMAMVI WHERE SMAMVI.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
          IF NOT AVAILABLE SMAMVI THEN RETURN "".
          FIND POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo
                        AND POLSMA.SMA_No = 1 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE POLSMA THEN DO:
             IF LOCKED POLSMA THEN RETURN "".
             CREATE POLSMA.
             ASSIGN POLSMA.Pol_SerNo = POLCOM.Pol_SerNo
                    POLSMA.SMA_No = 1
                    POLSMA.SMA_Active = yes.
          END.
          RUN IndexMotor.
          POLSMA.WordIndex = cIndex.
          
          FOR EACH B-POLCOM WHERE B-POLCOM.Rec_Type= "2"
                              AND B-POLCOM.Product = POLCOM.Product
                              AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK:
              FOR EACH POLSMA WHERE POLSMA.Pol_SerNo = B-POLCOM.Pol_SerNo:
                  DELETE POLSMA.
              END.
          END.
      END.
     OTHERWISE DO:
          FOR EACH B-POLCOM WHERE B-POLCOM.Rec_Type= "2"
                              AND B-POLCOM.Product = POLCOM.Product
                              AND B-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK,
              EACH POLSMA WHERE POLSMA.Pol_SerNo = B-POLCOM.Pol_SerNo:
              POLSMA.WordIndex = "".    /* Empty Word Index for History Record */
              /*
              FOR EACH FAPACDET WHERE FAPACDET.Pol_SerNo = POLCOM.Pol_SerNo
                                  AND FAPACDET.SMA_No = POLSMA.SMA_No:
                  ASSIGN FAPACDET.Rec_Type = "2".
              END.
              */
          END.  
      END.
END CASE.
RETURN "".
PROCEDURE IndexMotor:
DEF VAR cBrand AS CHAR NO-UNDO.
    ASSIGN cIndex =   "$" + TRIM(PRODUCT.TemplateCode) +
                    " %1" + TRIM(POLCOM.Product) +
                    " %P" + REPLACE(TRIM(SMAMVI.PlateNo), " ", "") +
                    " %Y" + STRING(SMAMVI.YearMade,"9999") +
                    " %D" + STRING(SMAMVI.PIN,"99999999").
    /* 
    ASSIGN cIndex = cIndex +         
                    " %C" + REPLACE(TRIM(SMAMVI.ChassisNo), " ", "") +
                    " %M" + REPLACE(TRIM(SMAMVI.MotorNo), " ", ""). */

    cBrand = REPLACE(TRIM(SMAMVI.BrandName), ".", "").
    n = NUM-ENTRIES(cBrand, " ").
    DO i = 1 TO n:
       cWork = ENTRY(i, cBrand, " ").
       IF LENGTH(cWork) < 3 THEN NEXT.
       cIndex = cIndex + " %B" + cWork.
    END.
RETURN "".
END PROCEDURE.
