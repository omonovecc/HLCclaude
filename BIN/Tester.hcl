rem %1 - название устройства
rem %2 - время на моделирование
rem %3 - решение
rem %4 - количество баллов или "?"

Language="RUSSIAN"
Reset

Log="$Result$.log"

RestoreCurrentDir
ClearErrors
IncludeProject %3
if ErrorCount > 0 then Bonus = 0; Goto "Final"
MLimit=1000000000

Project %3
MTest=%1 ".tst"
Run %1

Bonus=0
if ErrorCount=0 then Bonus=%4

:Final
Log="$Result$.txt"
echo Bonus
if ErrorCount > 0 then echo Get("FirstErrorMessage")
if ErrorCount = 0 then echo "Все тесты пройдены (нет секретного)"
