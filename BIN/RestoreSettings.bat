@echo off
rem This batch file restores SynEdit settings from previously saved
rem EditorSave.reg, LexicsSave.reg to the registry

if not exist EditorSave.reg goto finish
if not exist LexicsSave.reg goto finish

echo REGEDIT4 > $DelOld$.reg
echo [-HKEY_CURRENT_USER\Software\SynEdit] >> $DelOld$.reg
start/wait regedit -s $DelOld$.reg
del $DelOld$.reg

regedit -s EditorSave.reg
regedit -s LexicsSave.reg
:finish
