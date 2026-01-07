/*    File: util\CanFind.i {1} {2}
   Purpose: IF CAN-FIND (FIRST TABLE WHERE TABLE.PinFiedlName = PI_PIN) THEN NEXT. 
            Replacing it by another one.
 Arguments: {1} TABLE Name
            {2} PINFieldName
*/ 

IF CAN-FIND(FIRST {1} WHERE {1}.{2} = iPIN NO-LOCK) THEN NEXT.
