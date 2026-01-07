/************
     INSUR\PROD\ALP\GetEffectdate.p
************/
DEF INPUT           PARAMETER PC_PRODUCT    AS CHAR NO-UNDO.
DEF INPUT           PARAMETER PI_STRNO      AS INT  NO-UNDO.
DEF INPUT           PARAMETER PC_CUR        AS CHAR NO-UNDO.
DEF OUTPUT          PARAMETER PD_effective  AS DATE NO-UNDO.

DEF VAR LC_LIST  AS CHAR NO-UNDO.
DEF VAR LC_MLIST AS CHAR NO-UNDO.
DEF VAR LC_WORK  AS CHAR NO-UNDO.
DEF VAR LI_I     AS INT  NO-UNDO.
DEF VAR LI_DAY   AS INT  NO-UNDO.
DEF VAR LI_mnth  AS INT  NO-UNDO.
DEF VAR LI_year  AS INT  NO-UNDO.
DEF VAR LI_eom   AS INT  NO-UNDO.

/*RUN INSUR\PROD\ALPGETSTR.P (PC_PRODUCT,PI_STRNO,"EffectiveDOM",PC_CUR,OUTPUT LC_LIST).
IF RETURN-VALUE <> "" THEN LC_LIST = "15".
*/
RUN INSUR\PROD\ALPGETSTR.P (PC_PRODUCT,PI_STRNO,"EffectiveBRK",PC_CUR,OUTPUT LC_MLIST).
IF RETURN-VALUE <> "" THEN LC_MLIST = "7".
ASSIGN PD_effective = TODAY + integer(LC_MLIST).

/*
li_day = 0.
do li_i = 1 to num-entries(lc_list):
   ASSIGN LC_WORK = (IF NUM-ENTRIES(lc_Mlist) < LI_I THEN entry(NUM-ENTRIES(lc_Mlist),lc_Mlist) ELSE entry(li_i,lc_Mlist)).
   IF int(entry(li_i,lc_list)) > day(today) AND int(LC_WORK) > day(today) then do:
      assign li_day  = int(entry(li_i,lc_list))
             LI_mnth = month(today)
             LI_year = year(today).      
      leave.
   end.
end.
if li_day = 0 then do:
   assign li_day  = int(entry(1,lc_list))
          LI_mnth = month(today) + 1.
   if LI_mnth > 12 then assign li_mnth = 1
                               LI_year = year(today) + 1.
   else LI_year = year(today).      
end.
run lib\lastday.p (date(li_mnth,1,li_year), output li_eom).
assign pd_effective = date(li_mnth, min(li_day,li_eom), li_year).
*/
RETURN "".
