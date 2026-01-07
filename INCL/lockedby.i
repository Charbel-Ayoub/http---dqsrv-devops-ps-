   /* lockedby.i shows whose got a record locked
      only works if you have virtual system tables
      set up */
   
if proversion >= "8.2" then do:
    {zen\find.i &table = {&file-name}
                &where = {&find-words}
                &type  = {&find-type}
                &lock  = "no"}
     FIND _lock WHERE _lock._lock-recid = int(RECID({&file-name})) NO-LOCK NO-ERROR.
     IF AVAILABLE _lock THEN
         MESSAGE "Record Is In Use By:" _lock._lock-name
         {&mess-disp-type}.
end.
else
