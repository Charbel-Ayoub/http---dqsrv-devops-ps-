function Date2Str returns character ( input d as date, input f as character ):
  define variable oldFmt as character no-undo.
  define variable s      as character no-undo.

  assign
    f = "ymd" when lookup ( f, "mdy,myd,dmy,dym,ymd,ydm" ) eq 0 
    oldFmt = session:date-format 
    session:date-format = f    /* ymd, dmy, mdy , see above */
    s = string ( d, "99999999" )
    session:date-format = oldFmt
    .
  return s.
end function /* date2Str */.

/*display string(date2Str ( today, "ymd" ), "9999/99/99") FORMAT "X(10)"
        string(date2Str ( today, "mdy" ), "99/99/9999") FORMAT "X(10)"
        string(date2Str ( today, "dmy" ), "99/99/9999") FORMAT "X(10)"
        string(date2Str ( today, "dym" ), "99/9999/99") FORMAT "X(10)"
        string(date2Str ( today, "ydm" ), "9999/99/99") FORMAT "X(10)"
        string(date2Str ( today, "xxx" ), "9999/99/99") FORMAT "X(10)"
  .
*/
