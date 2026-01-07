(IF (INDEX("MF",{1}.Gender) > 0)  ~
THEN ({1}.arb_FirstName + " " + {1}.arb_Father + " " + {1}.arb_Family) ~
ELSE {1}.arb_FirstName)


