{\dqprog\winapi\file-api.i}

def var lpFindData as memptr.

def var longname as char.
def var shortname as char.
def var size as integer.
def var chDate as date.
def var chTime as integer.

/* get a lpFindData structure */
run FileFind in hpFileApi ("acc\worddoc\discount.doc", output lpFindData).

/* read information from the lpFileInfo structure */
run FileInfo_LongName  in hpFileApi(lpFindData, output longname).
run FileInfo_ShortName in hpFileApi(lpFindData, output shortname).
run FileInfo_Size      in hpFileApi(lpFindData, output size).
run FileInfo_LastWrite in hpFileApi(lpFindData, output chDate, output chTime).

message 
 "name="       longname skip
 "short name=" shortname skip
 "modified="   chDate string(chTime,"hh:mm:ss") skip
 "size="       size " bytes"
 view-as alert-box.
 
