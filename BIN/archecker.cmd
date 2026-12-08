@echo off

rem для сдачи архивов (без проверки имени решения)

rem %1 - device name
rem %2 - modeling time
rem %3 - required project file name
rem %4 - maxpoint

start/wait %~dp0HLCCAD.exe -Tester %1 %2 %3 %4
%~dp0..\..\convert.exe $result$.txt
