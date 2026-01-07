/* COMBO-BOX Setting
   {incl\Set-Combo.i {1} {2}}
   where {1} is the Database field
         {2} is the COMBO-BOX Object
*/  
 
{2} = ENTRY(LOOKUP({1},ENTRY(2, {2}:PRIVATE-DATA,"|")),
            ENTRY(1, {2}:PRIVATE-DATA,"|"))
   
