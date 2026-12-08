rem %1 - имя проекта
rem %2 - присланное решение (файл тестов)
rem %3 - название устройства
rem %4 - количество баллов или "?"
rem %5 - количество неверных схем

Language="RUSSIAN"
Reset

Log="$Result$.log"
Bonus = %4

RestoreCurrentDir
MLimit=1000000

MTest = "..\" %2

rem -------- Эталон

IncludeProject "0\" %1
Project %1
Run %3
Reset
ExcludeLinkedProjects

ResultMessage = "Выявлены все неверные схемы"
if ErrorCount > 0 then Bonus = 0; ResultMessage = "Эталонная схема не смогла пройти тест"; Goto "Final"


rem -------- Цикл по всем неверным схемам

I = 1
:LOOP

if I > %5 then goto "Final"
IncludeProject I "\" %1
Project %1
Run %3
Reset
ExcludeLinkedProjects
if ErrorCount = 0 then Bonus = 0; ResultMessage = "Выявлены не все неверные схемы"; Goto "Final"
I = I + 1
goto "LOOP"


rem -------- Завершение скрипта

:Final
Set "echo"=off
Log="$Result$.txt"
Set "echo"=off
echo Bonus
echo ResultMessage
