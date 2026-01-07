/* dbread.p */
/* by Peter van Dam (prvdam@caiw.nl) */

define input parameter filename as char no-undo.       
define output parameter headerlength as integer no-undo.
define output parameter records as integer no-undo.
define output parameter recordlength as integer no-undo.

def shared temp-table t-dbase
    field counter# as integer format "zz9"
    field fieldname# as char format "x(11)"
    field fieldtype# as char format "x(9)"
    field fieldlength# as integer format "zz9"
    field decimals# as integer format "zz9"
    index counter# is unique primary
          counter#.

def var counter1# as integer no-undo.
def var counter2# as integer no-undo.
def var number# as integer no-undo.
def var filelength# as integer label "File length" no-undo.
def var lstop# as logical no-undo.

define stream dbase-in.

for each t-dbase:
  delete t-dbase.
end.       

if search(filename) = ? then do:
  return error filename + " not found.".
end.
        
input stream dbase-in from value(filename) 
      binary no-convert.

/* file size should be at least 64 bytes (header + 1 field) */

seek stream dbase-in to end.                        
filelength# = seek(dbase-in).

if filelength# < 64 then do:
  return error "Not a valid .dbf file".
end.    

seek stream dbase-in to 0.

/* byte 0 must equal 03H */

readkey stream dbase-in.

if lastkey ne 3 then do:
  message "Warning: Unknown .dbf format".
end.

readkey stream dbase-in.
readkey stream dbase-in.
readkey stream dbase-in.

run getnumber (4, output records).

run getnumber (2, output headerlength).

run getnumber (2, output recordlength).

run getnumber (3, output number#).

run getnumber (1, output number#).

if number# ne 0 then do:
  return error "Database encrypted".
end.

do counter1# = 1 to 16:
  readkey stream dbase-in.
end.

/* doublecheck */

if headerlength + records * recordlength + 1 <> filelength# 
and headerlength + records * recordlength <> filelength# then
  return error "Incorrect dBASE file length".



/* now get the record description */

do counter1# = 1 to truncate(headerlength / 32,0) - 1:

  create t-dbase.                  
  assign t-dbase.counter# = counter1#.

  assign lstop# = false.
  do counter2# = 1 to 11:
    readkey stream dbase-in.
    if lastkey = 0 then 
      assign lstop# = true.
    if lstop# = false then
      assign t-dbase.fieldname# = t-dbase.fieldname# + chr(lastkey).         
  end.               

  overlay(t-dbase.fieldname#,1,12) = t-dbase.fieldname#. 
  
  readkey stream dbase-in. 
  assign t-dbase.fieldtype# = chr(lastkey).
  case t-dbase.fieldtype#:
    when "C" then t-dbase.fieldtype# = "Character".
    when "N" then t-dbase.fieldtype# = "Numeric".
    when "D" then t-dbase.fieldtype# = "Date".
    when "F" then t-dbase.fieldtype# = "Floating".
    when "L" then t-dbase.fieldtype# = "Logical".
    when "M" then t-dbase.fieldtype# = "Memo".
  end case.
  
  run getnumber (4, output number#).
  
  run getnumber (1, output t-dbase.fieldlength#).              
  
  run getnumber (1, output t-dbase.decimals#).   
                     
  do counter2# = 1 to 14:
    readkey stream dbase-in.
  end.
              
end.


PROCEDURE getnumber:  
  /* This routine reads a binary number of any length from
        stream dbase-in and converts it to a Progress integer. 
        
            No "C" needed! */    
            
            define input parameter abyte# as integer. /* no of bytes */  
            define output parameter number# as integer. /* number */       
            define variable counter1# as integer.    
            do counter1# = 1 to abyte#:    
            readkey stream dbase-in.    
            assign number# = number# + lastkey * exp(256,counter1# - 1).  
            end.
            END PROCEDURE. 
/* getnumber */
