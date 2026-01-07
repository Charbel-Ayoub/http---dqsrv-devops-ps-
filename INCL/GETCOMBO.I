/* COMBO-BOX Setting
   {incl\GetCombo.i {1} {2}}
   where {1} is the Database field
         {2} is the COMBO-BOX Object
*/

{1} = ENTRY(LOOKUP({2}:SCREEN-VALUE,ENTRY(1,{2}:PRIVATE-DATA,"|")),
            ENTRY(2,{2}:PRIVATE-DATA,"|"))
