&SCOPED-DEFINE Tbl_Name    Variables
&SCOPED-DEFINE SessionId   Variables.Session_Id 
&SCOPED-DEFINE ObjectId    Variables.Object_Id
&SCOPED-DEFINE Attribute   Variables.Attribute
&SCOPED-DEFINE VarStatus   Variables.Var_Status
&SCOPED-DEFINE StrValue    Variables.Str_value
&SCOPED-DEFINE DecValue    Variables.Dec_value
&SCOPED-DEFINE LogValue    Variables.Log_value
&SCOPED-DEFINE DateValue   Variables.Date_value

/*** Get String ***/
FUNCTION Get_Str RETURNS CHAR (INPUT PC_Session AS CHAR, PC_Object AS CHAR, PC_Attribute AS CHAR):
FIND {&Tbl_Name} WHERE {&SessionId} = PC_Session
                   AND {&ObjectId}  = PC_Object
                   AND {&Attribute} = PC_Attribute  NO-LOCK NO-ERROR.
IF NOT AVAIL {&Tbl_Name} OR NOT {&VarStatus} THEN DO:
   RETURN ?.
END.
RETURN {&StrValue}.
END FUNCTION.

/*** Get Date ***/
FUNCTION Get_Date RETURNS DATE (INPUT PC_Session AS CHAR, PC_Object AS CHAR, PC_Attribute AS CHAR):
FIND {&Tbl_Name} WHERE {&SessionId} = PC_Session
                   AND {&ObjectId}  = PC_Object
                   AND {&Attribute} = PC_Attribute  NO-LOCK NO-ERROR.
IF NOT AVAIL {&TBL_NAME} OR NOT {&VarStatus} THEN DO:
   RETURN ?.
END.
RETURN {&DateValue}.
END FUNCTION.

/*** Get Integer ***/
FUNCTION Get_Int RETURNS DEC (INPUT PC_Session AS CHAR, PC_Object AS CHAR, PC_Attribute AS CHAR):
FIND {&Tbl_Name} WHERE {&SessionId} = PC_Session
                   AND {&ObjectId}  = PC_Object
                   AND {&Attribute} = PC_Attribute  NO-LOCK NO-ERROR.
IF NOT AVAIL {&TBL_NAME} OR NOT {&VarStatus} THEN DO:
   RETURN ?.
END.
RETURN {&DecValue}.
END FUNCTION.

/*** Get Log ***/
FUNCTION Get_Log RETURNS LOG (INPUT PC_Session AS CHAR, PC_Object AS CHAR, PC_Attribute AS CHAR):
FIND {&Tbl_Name} WHERE {&SessionId} = PC_Session
                   AND {&ObjectId}  = PC_Object
                   AND {&Attribute} = PC_Attribute  NO-LOCK NO-ERROR.
IF NOT AVAIL {&TBL_NAME} OR NOT {&VarStatus} THEN DO:
   RETURN ?.
END.
RETURN {&LogValue}.
END FUNCTION.

/*** Set String ***/
FUNCTION Set_Str RETURNS LOG (INPUT PC_Session AS CHAR, PC_Object AS CHAR, PC_Attribute AS CHAR, PC_Val AS CHAR ):
FIND {&Tbl_Name} WHERE {&SessionId} = PC_Session
                   AND {&ObjectId}  = PC_Object
                   AND {&Attribute} = PC_Attribute  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.

IF NOT AVAIL {&TBL_NAME} THEN DO:
   CREATE {&TBL_NAME}.
   ASSIGN {&SessionId} = PC_Session   
          {&ObjectId}  = PC_Object
          {&Attribute} = PC_Attribute
          {&VarStatus} = TRUE.  /* Used */
END.
{&VARSTATUS} = TRUE.
{&StrValue} = PC_VAL.
RETURN TRUE.
END FUNCTION.

/*** Set Date ***/
FUNCTION Set_Date RETURNS LOG (INPUT PC_Session AS CHAR, PC_Object AS CHAR, PC_Attribute AS CHAR, PD_Val AS DATE):
FIND {&Tbl_Name} WHERE {&SessionId} = PC_Session
                   AND {&ObjectId}  = PC_Object
                   AND {&Attribute} = PC_Attribute  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.

IF NOT AVAIL {&TBL_NAME} THEN DO:
   CREATE {&TBL_NAME}.
   ASSIGN {&SessionId} = PC_Session   
          {&ObjectId}  = PC_Object
          {&Attribute} = PC_Attribute
          {&VarStatus} = TRUE.  /* Used */
END.
{&VARSTATUS} = TRUE.
{&DateValue} = PD_VAL.
RETURN TRUE.
END FUNCTION.

/*** Set Int ***/
FUNCTION Set_Int RETURNS LOG (INPUT PC_Session AS CHAR, PC_Object AS CHAR, PC_Attribute AS CHAR, PD_Val AS DEC):
FIND {&Tbl_Name} WHERE {&SessionId} = PC_Session
                   AND {&ObjectId}  = PC_Object
                   AND {&Attribute} = PC_Attribute  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.

IF NOT AVAIL {&TBL_NAME} THEN DO:
   CREATE {&TBL_NAME}.
   ASSIGN {&SessionId} = PC_Session   
          {&ObjectId}  = PC_Object
          {&Attribute} = PC_Attribute
          {&VarStatus} = TRUE.  /* Used */
END.
{&VARSTATUS} = TRUE.
{&DecValue} = PD_VAL.
RETURN TRUE.
END FUNCTION.

/*** Set Log ***/
FUNCTION Set_Log RETURNS LOG (INPUT PC_Session AS CHAR, PC_Object AS CHAR, PC_Attribute AS CHAR, PL_Val AS LOG):
FIND {&Tbl_Name} WHERE {&SessionId} = PC_Session
                   AND {&ObjectId}  = PC_Object
                   AND {&Attribute} = PC_Attribute  EXCLUSIVE-LOCK NO-WAIT NO-ERROR.

IF NOT AVAIL {&TBL_NAME} THEN DO:
   CREATE {&TBL_NAME}.
   ASSIGN {&SessionId} = PC_Session   
          {&ObjectId}  = PC_Object
          {&Attribute} = PC_Attribute
          {&VarStatus} = TRUE.  /* Used */
END.
{&VARSTATUS} = TRUE. 
{&LogValue} = PL_VAL.
RETURN TRUE.
END FUNCTION.

/*** Delete Variables ***/
FUNCTION DEL_Var RETURNS LOG (INPUT PC_Session AS CHAR, PC_Object AS CHAR):
IF PC_Object = "" THEN DO:
    FOR EACH {&tbl_name} WHERE {&SessionId} = PC_Session
                           AND {&ObjectId}  = PC_Object:
        {&VarStatus} = FALSE.
    END.
    RETURN TRUE.
END.    
RETURN FALSE.
END FUNCTION.
