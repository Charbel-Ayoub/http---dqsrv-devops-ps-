{winapi\file-api.i}
 
DEF VAR lpFindData AS MEMPTR NO-UNDO.
 
DEF VAR longname AS CHAR  NO-UNDO.
DEF VAR shortname AS CHAR  NO-UNDO.
DEF VAR SIZE AS INTEGER  NO-UNDO.
DEF VAR chDate AS DATE  NO-UNDO.
DEF VAR chTime AS INTEGER  NO-UNDO.
 
/* get a lpFindData structure */
RUN FileFind IN hpFileApi ("d:\ims3\ims.r", OUTPUT lpFindData).
 
/* read information from the lpFileInfo structure */
RUN FileInfo_LongName  IN hpFileApi(lpFindData, OUTPUT longname).
RUN FileInfo_ShortName IN hpFileApi(lpFindData, OUTPUT shortname).
RUN FileInfo_Size      IN hpFileApi(lpFindData, OUTPUT SIZE).
RUN FileInfo_LastWrite IN hpFileApi(lpFindData, OUTPUT chDate, OUTPUT chTime).
 
MESSAGE 
 "name="       longname SKIP
 "short name=" shortname SKIP
 "modified="   string(chDate,"99/99/9999") STRING(chTime,"hh:mm:ss") SKIP
 "size="       SIZE " bytes"
 VIEW-AS ALERT-BOX.

