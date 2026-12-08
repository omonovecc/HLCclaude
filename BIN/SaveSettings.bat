@echo off
rem    This batch file saves SynEdit settings from the registry
rem    to files EditorSave.reg, LexicsSave.reg

regedit /e LexicsSave.reg HKEY_CURRENT_USER\Software\SynEdit\Lexics

echo REGEDIT4 > $DelOld$.reg
echo [-HKEY_CURRENT_USER\Software\SynEdit\HistoryLists] >> $DelOld$.reg
start/wait regedit -s $DelOld$.reg
del $DelOld$.reg

regedit /e LexicsSave.reg HKEY_CURRENT_USER\Software\SynEdit\Lexics

echo REGEDIT4 > $DelOld$.reg
echo [-HKEY_CURRENT_USER\Software\SynEdit\Lexics] >> $DelOld$.reg
start/wait regedit -s $DelOld$.reg
del $DelOld$.reg

regedit /e EditorSave.reg HKEY_CURRENT_USER\Software\SynEdit

regedit -s LexicsSave.reg
