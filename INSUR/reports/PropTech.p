/*  File: insur\Reports\P-AllPrp.p
 Purpose: Print All Pending Proposals
*/

DEF VAR LC_Product     AS CHAR       NO-UNDO.
DEF VAR LI_Nbr         AS INT        NO-UNDO.
DEF VAR LC_FileName    AS CHAR       NO-UNDO.

DEF NEW SHARED TEMP-TABLE T-POLSERNO NO-UNDO LIKE REPOINTR.
LC_Product = "FAP".
ASSIGN LI_Nbr = 0
       LC_FileName = "C:\PropTech.prn".
FOR EACH POLCOM WHERE POLCOM.Rec_Type = "0"
                  AND POLCOM.Product  = LC_Product 
                  AND POLCOM.PIN > 1 NO-LOCK:
    CREATE T-POLSERNO.
    ASSIGN LI_Nbr = LI_Nbr + 1
           T-POLSERNO.Rep_File = LI_Nbr
           T-POLSERNO.Rep_Page = LI_Nbr
           T-POLSERNO.Rep_Pointer = POLCOM.Pol_SerNo.
END.
RUN insur\reports\TechShet.w (LC_FileName, 0).
RETURN "".
