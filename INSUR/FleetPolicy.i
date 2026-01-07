/*  File: insur\FleetPolicy.i
 Purpose: Check is a POLCOM is a Main Fleet Policy
   Notes: Assumes Availability of the Followings:
            - POLCOM BUFFER
            - PRODUCT BUFFER
          Returns in LL_Work: Yes  / No
*/
   {1} = PRODUCT.FleetPolicy AND
         CAN-FIND (FIRST FLEETPOL WHERE FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK).
