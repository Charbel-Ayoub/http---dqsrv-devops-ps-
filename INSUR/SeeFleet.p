for each fleetpol no-lock:
display FLEETPOL.Rec_Type FLEETPOL.Product FLEETPOL.Policy_No FLEETPOL.Pol_SerNo 
        FLEETPOL.PIN FLEETPOL.FleetSeq SKIP(4)
   with frame xxx side-labels 1 columns stream-io.
   for each fleetdet where FLEETDET.Pol_SerNo = FLEETPOL.Pol_SerNo NO-LOCK:
       display FLEETDET.Rec_Type FLEETDET.Product FLEETDET.Policy_No FLEETDET.Pol_SerNo
          with frame ddd down stream-io.
   end.
end.
