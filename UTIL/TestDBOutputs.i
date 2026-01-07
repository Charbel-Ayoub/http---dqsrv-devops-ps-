DEF VAR LC_testDB AS Char NO-UNDO INIT "UNKNOWN".
RUN lib\sysParam.p ("_SYSTEM.INI", "_TestDBName", OUTPUT LC_TestDB).
IF trim(PDBName("ims")) = LC_TestDB THEN DO:
    FOR each codes WHERE codes.Tbl_Name = "_System.ini"
                      AND (codes.CODE = "_Documents-Dir"
                       OR codes.CODE = "_Log-Files-Dir"
                       OR codes.CODE = "_Support-Files"):
       Codes.Eng_Full = REPLACE(Codes.Eng_Full,"2","T").
    END. 
END.
 
