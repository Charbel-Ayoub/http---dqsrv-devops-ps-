
def var v-DaysPerMonth as i no-undo 
                            extent 12 
                            init[31,28,31,30,31,30,31,31,31,31,30,31]. 
def var v-WeekOfYear as i no-undo. 
def var v-DayOfYear as i no-undo. 
def var v-i as i no-undo. 
def var v-date as da no-undo format "99/99/9999". 

update v-date. 
do v-i = 1 to month(v-date) - 1: 
   /* if february - check for leap year */ 
   if v-i = 2 then 
   do: 
      if (year(v-date) mod 4 = 0) 
        and ((year(v-date) mod 100 <> 0) or (year(v-date) mod 400 = 0)) then 
         v-DayOfYear = v-DayOfYear + 29. 
      else 
         v-DayOfYear = v-DayOfYear + 28. 
   end. 
   else 
      v-DayOfYear = v-DayOfYear + v-DaysPerMonth[v-i]. 
end. 
v-DayOfYear = v-DayOfYear + day(v-date). 
v-WeekOfYear = trunc(v-DayOfYear / 7,0) + 1. 
display v-DayOfYear v-WeekOfYear. 
