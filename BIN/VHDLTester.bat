Set Soft=D:\Progra~1\dd\maxplus2\maxplus2.exe
%Soft% -c %1%2.vhd
%3\TxtPrc.exe %1%2.acf "CHECK_OUTPUTS = OFF;" "CHECK_OUTPUTS = ON;"
%Soft% -s -vec "%1%2.vec" -tbl "%1%2.tbl" %1%2.vhd
del %1*.acf
del %1*.cnf
del %1*.fit
del %1*.hex
del %1*.hif
del %1*.mmf
del %1*.ndb
del %1*.pin
del %1*.pof
del %1*.rpt
del %1*.scf
del %1*.snf
del %1*.sof
del %1*.sym
del %1*.tbl
del %1*.ttf
del %1*.dls
del %1*.sym
%3\MaxResume %1%2 >%1%2.crs