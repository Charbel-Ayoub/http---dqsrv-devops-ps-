/*    File: util\HaveRecords.i {1} {2} {3}
   Purpose: IF CAN-FIND (FIRST TABLE WHERE TABLE.PinFiedlName = PI_PIN) THEN 
                display Records 
            Replacing it by another one.
 Arguments: {1} TABLE Name
            {2} PINFieldName
            {3} YableDescription
*/ 

IF CAN-FIND(FIRST {1} WHERE {1}.{2} = iPIN NO-LOCK) THEN DO:
   ASSIGN LL_Used = YES
          cMsg = "Have Record(s) {3}".
   DISPLAY STREAM OUT-STREAM
       cMsg FORMAT "X(150)" AT 10
       WITH FRAME HR-Frame DOWN NO-LABELS NO-BOX STREAM-IO WIDTH 240.
   DOWN 1 WITH FRAME HR-FRAME.
END.
