@echo off

if not %6.==. goto stage2

rem This is needed to avoid log file blocking

rem kill potentially hunged exes
rem %~dp0..\..\..\process\pskill.exe HLCCAD.exe

rem echo %~dp0hlccad.cmd %1 %2 %3 %4 %5 _stage2_ >>%~dp0Checker.log
call %~dp0schecker.cmd %1 %2 %3 %4 %5 _stage2_ >>nul %~dp0Checker.log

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
@rem copy /y %5 %3

@rem echo start/wait %~dp0HLCCAD.exe -Secret.hcl %1 %2 %3 %4
start/wait %~dp0HLCCAD.exe -Secret.hcl %1 %2 %3 %4

call :trick $result$.txt
goto :eof
:trick
@rem Ругаемся, если размер файла не больше трех байт
if /i %~z1 leq 3 @echo Some problem (zero comment) >>$result$.txt

@echo $result$.txt:
@type $result$.txt

%~dp0..\..\convert.exe $result$.txt
