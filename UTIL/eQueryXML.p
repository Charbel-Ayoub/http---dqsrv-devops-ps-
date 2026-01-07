/*   File: util\DB2XML.p
  Purpose: Export a DB Record using XML Format 
   Author: Toufic Jabbour
*/
&SCOPED-DEFINE TEST  yes
&IF DEFINED(TEST) EQ 0 &THEN
DEF SHARED STREAM O-STREAM.
DEF INPUT PARAMETER FieldsList AS CHAR NO-UNDO.
DEF INPUT PARAMETER ValuesList AS CHAR NO-UNDO.
DEF INPUT PARAMETER pAction    AS CHAR NO-UNDO.
&ELSE
DEF NEW SHARED STREAM O-STREAM.
DEF VAR FieldsList  AS CHAR NO-UNDO.
DEF VAR ValuesList  AS CHAR NO-UNDO.
DEF VAR pAction     AS CHAR INIT "EXPORT" NO-UNDO.
&ENDIF

DEF VAR TableName AS CHAR NO-UNDO.
DEF VAR TableL    AS INT  NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.

/* Used in Include file */
DEF VAR FieldValue  AS CHAR EXTENT 200 NO-UNDO.
DEF VAR FieldName   AS CHAR EXTENT 200 NO-UNDO.
DEF VAR AllFields  AS CHAR FORMAT "X(100)" NO-UNDO.
DEF VAR i          AS INT NO-UNDO.
DEF VAR nFields    AS INT NO-UNDO.
DEF VAR FieldPlace AS INT NO-UNDO.
DEF VAR cField     AS CHAR NO-UNDO.
DEF VAR LastVar   AS CHAR FORMAT "X(70)" NO-UNDO.

FUNCTION TagReturn RETURNS CHAR 
(INPUT v-last AS CHAR, INPUT v-string AS CHAR):
  RETURN  "<" + v-last + v-string + ">".
END.
/* END of Used in Include file */
&IF DEFINED(TEST) NE 0 &THEN
ASSIGN FieldsList = "PROFESSION.prof_code,prof_desc,profession.profCateg"
       Valueslist = "100,ADMINISTRATOR,t1".
&ENDIF

IF NUM-ENTRIES(FieldsList) = 0 THEN RETURN "ERROR".
IF NUM-ENTRIES(ENTRY(1, FieldsList), ".") < 2 THEN RETURN "ERROR". 
ASSIGN TableName = ENTRY(1, ENTRY(1, FieldsList), ".").

{incl\DB2XML.i
  &Records    = ValuesList
  &FileName   = TableName
  &Fields     = FieldsList
  &OutFile    = O-STREAM}

&IF DEFINED(TEST) NE 0 &THEN
OUTPUT STREAM O-STREAM CLOSE.
&ENDIF

RETURN "".
