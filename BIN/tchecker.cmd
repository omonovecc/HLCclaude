rem для задач на тестирование тестов

start/wait %~dp0HLCCAD.exe -TTester %1 %2 %3 %4 %5

@rem удаление содержимого папки temp, т.к. HLCCAD гадит и не убирает за собой
@del /Q %temp%\$HLCCAD\*.tmp

%~dp0..\..\convert.exe $result$.txt
