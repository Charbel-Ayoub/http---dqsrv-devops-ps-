def var i as int no-undo.
def var s as char no-undo.
def var e as char no-undo.

assign s = string(TIME,"HH:MM:SS").

{incl\DBCount.i &DB-TABLE = "PERSONS" 
                &WHERE-CLAUSE = "WHERE PERSONS.Word_Index CONTAINS ""$O"" "
                &COUNTER = "i"}

assign e = string(TIME, "HH:MM:SS").

message i "records" SKIP
        "Started at:" s SKIP
        " Ended at:" e
   view-as alert-box information.
