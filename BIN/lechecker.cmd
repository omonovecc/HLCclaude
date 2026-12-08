@echo off

if not %6.==. @goto stage2

rem This is needed to avoid log file blocking


rem kill potentially hunged exes
@rem %~dp0..\..\..\process\pskill.exe HLCCAD.exe

rem echo %~dp0hlccad.cmd %1 %2 %3 %4 %5 _stage2_ >>%~dp0leChecker.log
echo %~dp0lechecker.cmd %1 %2 %3 %4 %5 _stage2_ %~dp0leChecker.log
call %~dp0lechecker.cmd %1 %2 %3 %4 %5 _stage2_ >>%~dp0leChecker.log

echo werwerwer

@echo off

rem %1 - device name
rem %2 - modeling time
rem %3 - required project file name
rem %4 - maxpoint
rem %5 - real solution file name
rem %6 - the stage (used in this script internally)

exit /b 0

:stage2

@rem Logging
echo.
echo ========================================================================== 
date /t 
time /t 
echo %0 %*

@echo on

@rem No project name restriction since now!

copy /y %5 le.tst

@rem для задач на симуляцию необходимо удалить файл ограничений для HLCCAD
del /Q limits.txt
del /Q hlccad_settings.sts
del /Q hlccad_hsettings.sts

start/wait %~dp0HLCCAD.exe -Tester %1 %2 %3 %4

@echo $result$.txt:
@type $result$.txt

%~dp0..\..\convert.exe $result$.txt
