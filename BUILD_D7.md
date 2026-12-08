# Сборка HLCCAD в Delphi 7

Ветка `delphi7`. Проект переносится с Delphi 5.

## Что уже изменено в этой ветке
- `Users/RX.INC` — добавлен (нужен модулям библиотеки RX).
- `Users/StrUtils.pas` (из RX) переименован в `Users/RxStrUtils.pas`: в Delphi 7 есть свой `StrUtils`, и без
  переименования возникает ошибка `Unit StdActns was compiled with a different version of StrUtils...`.
- `Users/UHI.dpk`, `Users/HLCCAD.dpk`, `Users/MySmartTabControl.dpk` — пакеты Delphi 7 (`vcl`, `vclx`, `vclsmp`, `designide`).
- `Users/dsgnintf.pas` — удалена копия из Delphi 5 (в Delphi 7 есть собственная).
- Удалены бинарники Delphi 5 из `Users`: `HLCCAD.bpl`, `HLCCAD.dcp`, `UHI.bpl`, `MySmartTabControl.dcu`, `uTMySmartTabControl.dcu`.
- `Global/ULog.pas` — модуль протоколирования ошибок (`LogError`, `LogLastError`).

## ОБЯЗАТЕЛЬНЫЙ ШАГ после переименования StrUtils
Во всех модулях, где написано `StrUtils` в `uses`, нужно заменить на `RxStrUtils`.
Сделать это надо у себя (часть файлов в кодировке Windows-1251, их нельзя править через GitHub):

1. Сделай копию папки проекта (на всякий случай).
2. Notepad++ -> Search -> Find in Files (Ctrl+Shift+F), вкладка Replace in Files.
3. Find what: `StrUtils`   Replace with: `RxStrUtils`
4. Filters: `*.pas;*.dpr`   Directory: папка проекта
5. Включить: In all sub-folders, Match whole word only, Match case. Нажать Replace in Files.
   (Целое слово — чтобы `RxStrUtils` не превратился в `RxRxStrUtils`.)

## Порядок сборки
1. Распаковать в папку с коротким путём без пробелов и русских букв (например `C:\HLCCAD`).
2. Удалить все файлы из папки `DCU` (там около 200 `.dcu` от Delphi 5).
3. Выполнить шаг с заменой `StrUtils` -> `RxStrUtils` (см. выше).
4. Tools -> Environment Options -> Library: BPL output directory и DCP output directory указать на папку,
   куда можно писать (например `C:\Users\<имя>\Desktop\hlcOUT`).
5. Открыть `Hlccad.dpr` и выполнить Project -> Build All.
   Пакеты (`MySmartTabControl`, `UHI`, `HLCCAD`) нужны только для дизайнера форм; проект собирается без них (`UsePackages=0`).

## Если будут ошибки
- Функции `Variant` (`VarArrayCreate`, ...) в Delphi 6+ находятся в модуле `Variants` — добавить его в `uses`.
- Ошибка `{$R *.TLB}`: проверить, что файл `Hlccad.tlb` лежит рядом с `Hlccad.dpr`.
- `DsgnIntf`: в Delphi 7 модуль заменён на `DesignIntf` и `DesignEditors` (нужен пакет `designide`).
- `Cannot create file ...\Delphi7\Bin\delphi.dct` — служебная ошибка из-за прав на Program Files, можно игнорировать.
