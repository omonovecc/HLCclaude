# Протоколирование ошибок HLCCAD

## Модули (папка `Global`)
- `ULog.pas` — запись в лог:
  - `LogError('Где', 'Текст')` — одна строка в лог;
  - `LogLastError('Где')` — код и текст последней ошибки Windows;
  - `LogPathInfo('Где', 'Путь')` — существует ли файл, код ошибки, тип диска (fixed / NETWORK).
- `UErrorLog.pas` — перехватывает **все необработанные исключения** программы и пишет их в лог.
  Стандартное окно с ошибкой при этом показывается как раньше.

## Как включить
Открыть `Hlccad.dpr` (Project -> View Source) и добавить `UErrorLog` в `uses`, например:

    uses
      Forms,
      UErrorLog,
      ...

## Где лог
1. `<папка exe>\Hlccad_errors.log` (рядом с программой, например `BIN\Hlccad_errors.log`);
2. если туда писать нельзя (сетевой диск только для чтения) — `%TEMP%\hlccad_errors.log`
   (нажать Win+R, ввести `%TEMP%`).

Формат: `дата время [место] текст | exe=путь`. При размере более 1 МБ лог переименовывается в `.old`.

## Справка не открывается на сетевом диске
В `UHelp.pas` перед открытием справки добавить:

    uses ..., ULog;

    LogPathInfo('Help.Open', sHelpFile);          // sHelpFile - полный путь к странице справки
    try
      HelpHTML.Navigate(sHelpFile);
    except
      on E: Exception do LogError('Help.Navigate', E.ClassName + ': ' + E.Message);
    end;

В логе будет видно: найден ли файл, какой код ошибки и сетевой ли это диск.
