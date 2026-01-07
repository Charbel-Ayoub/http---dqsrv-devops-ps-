/*  File: insur\FleetMember.i
 Purpose: Check is a POLCOM is Member of a Fleet Policy
   Notes: Assumes Availability of the followings:
            - POLCOM BUFFER
            - PRODUCT BUFFER
          Returns in LL_Work: Yes  / No
*/
   {1} = PRODUCT.FleetPolicy AND
         NOT CAN-FIND (FIRST FLEETDET WHERE FLEETDET.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK).
