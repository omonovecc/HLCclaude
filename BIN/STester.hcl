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
if ErrorCount > 0 then Bonus = 0; ResultMessage = Get("FirstErrorMessage"); Goto "Final"
MLimit=1000000000
Project %3

MTest=%1 ".tst"
Run %1

if ErrorCount > 0 then Bonus = 0; ResultMessage = Get("FirstErrorMessage"); goto "Final"

Reset
MTest = "_secret.tst"
Run %1

Bonus = %4
if ErrorCount > 0 then ResultMessage = "Не пройден секретный тест: " Get("FirstErrorMessage"); Bonus = 0
if ErrorCount = 0 then ResultMessage = "Все тесты пройдены (основной + секретный)"


:Final
Log="$Result$.txt"
echo Bonus
echo ResultMessage
