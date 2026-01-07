/*  File: insur\PackageMbr.i
 Purpose: Check iF a POLCOM is a Member of a Package of Policies
 Param:  {1} Logical Variable
   Notes: Assumes Availability of the Followings:
            - POLCOM BUFFER
          Returns in LL_Work: Yes / No
*/
   {1} = CAN-FIND (PACKAGES WHERE PACKAGES.Rec_Type  = POLCOM.Rec_Type
                              AND PACKAGES.Product   = POLCOM.Product
                              AND PACKAGES.Policy_No = POLCOM.Policy_No NO-LOCK).
