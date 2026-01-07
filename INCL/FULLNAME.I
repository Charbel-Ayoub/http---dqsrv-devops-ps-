(IF (PERSONS.Gender = "F" and ~
     INDEX("24",PERSONS.Marital) > 0 AND ~
     TRIM(PERSONS.Maiden) <> "") ~
 THEN (PERSONS.FirstName + " " + PERSONS.Maiden + " " + PERSONS.Family) ~
 ELSE (PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family))
