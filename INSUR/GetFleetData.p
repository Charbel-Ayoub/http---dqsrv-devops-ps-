/*   File: insur\GetFleetData.p
  Purpose: Check if Given Policy if a Fleet Member,
             and if so, Get Fleet Mother Policy no,
                        Get Fleet Strategy Key (String(Main Policy SerNo)) and,
                        Get Fleet Strategy No.
*/
DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF OUTPUT PARAMETER PL_FleetMember AS LOG NO-UNDO.
DEF OUTPUT PARAMETER PC_MainFleetPol AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_FleetStrKey AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PI_StrNo AS INT NO-UNDO.

ASSIGN PL_FleetMember = no
       PC_MainFleetPol = "/"
       PC_FleetStrKey = "".
FIND FLEETDET WHERE FLEETDET.Rec_Type = POLCOM.Rec_Type
                AND FLEETDET.Product = POLCOM.Product
                AND FLEETDET.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
IF NOT AVAILABLE FLEETDET THEN RETURN "".
/*
MESSAGE FLEETDET.Rec_Type FLEETDET.Product FLEETDET.Policy_No SKIP
        FLEETDET.Pol_SerNo.*/
FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = FLEETDET.Pol_SerNo 
                AND FLEETPOL.FleetSeq  = FLEETDET.FleetSeq NO-LOCK NO-ERROR.
IF NOT AVAILABLE FLEETPOL THEN RETURN "NO-MAIN-POLICY".
ASSIGN PL_FleetMember = yes
       PC_MainFleetPol = TRIM(FLEETPOL.Product) + "/" + TRIM(STRING(FLEETPOL.Policy_No))
       PC_FleetStrKey = TRIM(STRING(FLEETPOL.Pol_SerNo))
       PI_StrNo = FLEETPOL.FleetSeq.
RETURN "".
