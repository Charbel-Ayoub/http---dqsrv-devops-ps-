/*   File: insur\RenewFleet.p
  Purpose: Similar Call to insur\ApplyFleet.p from insur\Renewals.w Program
           when creating the Proposals, passing a LOCAL POLCOM BUFFER
           instead of the B-POLCOM BUFFER used in insur\Renewals.p
*/


DEF INPUT PARAMETER PI_PolSerNo LIKE POLCOM.Pol_SerNo.

DEF PARAMETER BUFFER FLEETPOL FOR FLEETPOL.

FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_PolSerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
IF NOT AVAILABLE POLCOM THEN RETURN "NO-POLCOM".

RUN insur\ApplyFleet.p (BUFFER FLEETPOL, BUFFER POLCOM).

RETURN "".
