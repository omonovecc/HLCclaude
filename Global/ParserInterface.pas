// version 2.47
unit ParserInterface;

interface
uses
	windows;

const
	erTokenMismatch					= 1; // Param - text,text,text
	erInvalidSymbol					= 2; // Param - char
	erInvalidArrFile				= 3;
	erFileOpenError					= 4;
	// сообщения C-препроцессора
	erPreprocessorError				= 5;

	UToken_EOF = -1;

type
	pInteger   = ^integer;

	pTokenData = ^TTokenData;
	TTokenData = record
		// ----- don't use this fields
		RefCount			: integer;
		TextBufferLength	: integer;
		PopFilesCount		: integer;
		// -----
		Line			: integer;
		Column			: integer;
		Text			: pChar;
		TextLength		: integer;
		FileName		: pChar;
		Code			: integer;
		SkippedBefore	: integer;
		Data			: pointer;
	end;


	pTreeNode = ^IUnisanTreeNode;

	IUnisanTreeNode = interface(IUnknown)
	end;

	pUnisanExternal = ^IUnisanExternal;
	IUnisanExternal = interface(IUnknown)
	// система управляющих команд

		// Добавить команду
		procedure AddCommand(c : integer); stdcall;
		// Добавить строку
		procedure AddString (c : pChar); stdcall;
		// Добавить константу
		procedure AddConstant(c : integer); stdcall;
		// Вызвать символ действия (если есть опция @gen_src в BNF)
		procedure ExecuteAction(a : integer); stdcall;
		// вычислить значение семантического предиката
		function SemanticPredicate(a : integer) : boolean; stdcall;
		// AddCommand  == false - остановить разбор
		// AddWord        true  - продолжить разбор
		// AddConstant

		// Сообщить о конце файла
		procedure AddEOF; stdcall;
		// Сообщение об ошибке
		procedure Error(code, line, column : integer;
						file_name, param : pChar;
						err_id : integer); stdcall;
		// err_id - константа, описанная в @err() в БНФ,
		// или -1 если не описана

	// препроцессор

		// true  - поместить token в буфер
		// false - не помещать
		function  OnLexerToBuffer(var t : TTokenData) : boolean; stdcall;
		procedure OnBufferToParser(var t : TTokenData) ; stdcall;

		// вызываются лексером
		procedure OnLexerPushFile(file_name : pChar) ; stdcall;
		procedure OnLexerPopFile; stdcall;
		// вызывается для манипуляторов потока,
		// созданных IUnisanCharStream::Push[Back]Position
		procedure OnReloadPosition(line, column : integer; file_name : PChar); stdcall;

		// вызываются парсером
		procedure OnPopFile; stdcall;


	// построение дерева

		// Создание узла указанного типа. Описание констант -
		// типов узлов назодится в генерируемом файле с константами
		function CreateNode(node_type : integer) : pTreeNode; stdcall;

		// Определить поддеревья узла
		// nodes[0] - узел - корень
		// ndoes[1 ... cnt-1] - поддеревья
		function SetChildren(nodes : pTreeNode; cnt : integer) : pTreeNode; stdcall;

		// Добавить поддеревья к узлу
		// соответствует конструкции вида ~(root << node1 node2) в БНФ
		// nodes[0] - узел - корень
		// nodes[1 ... NodesCount-1] - поддеревья
		function AddChildren(nodes : pTreeNode; cnt : integer) : pTreeNode; stdcall;
	end;

	pUnisanAnalyzer   = ^IUnisanAnalyzer;

	pUnisanCharStream = ^IUnisanCharStream;
	IUnisanCharStream = interface(IUnknown)
		// вставить текст начиная с текущей позиции
		// text - текст
		// FileName - строка, которая будет использоваться в качестве имени файла
		// при сообщении об ошибке, функцией GetCurrentFileName и т.д.
		//
		// copyText - надо ликопировать текст во внутренний буфер
		//
		// shouldReloadPosition - надо ли обновить текущую позицию
		//        (строка, столбец, имя файла)
		//
		// shouldUpdatePosition - надо ли обновлять позицию при
		//        чтении символов этого текста
		//
		// прмер shouldReloadPosition == shouldUpdatePosition == false -
		//        подстановка #define
		function PushText(text : PChar; text_length : boolean; copyText, shouldUpdatePostition : boolean) : boolean; stdcall;

		// вставить текст начиная с текущей позиции
		// FileName - имя файла с текстом. Анализатор открывает и читает его сам.
		function PushFile(file_name : PChar; shouldUpdatePostition : boolean) : boolean; stdcall;

		// установить позицию лексического анализатора
		procedure PushPosition(line, column : integer; file_name : PChar); stdcall;

		// добавить текст в конец
		// text - текст
		// FileName - строка, которая будет использоваться в качестве имени файла
		// при сообщении об ошибке, функцией GetCurrentFileName и т.д.
		function PushBackText(text : PChar; text_length : integer; copyText, shouldUpdatePostition : boolean) : boolean; stdcall;

		// добавить текст в конец
		// задать текст для разбора
		// FileName - имя файла с текстом. Анализатор открывает и читает его сам.
		function PushBackFile(file_name : PChar; shouldUpdatePostition : boolean) : boolean; stdcall;

		// установить позицию лексического анализатора
		procedure PushBackPosition(line, colum : integer; file_name : PChar); stdcall;

		function IncludeFile(file_name : PChar) : boolean; stdcall;

		function IncludeText(text : PChar; text_length : integer; copyText : boolean) : boolean; stdcall;

		// установить текущую позицию в начало
		procedure RewindStart; stdcall;

		// посмотреть k-й символ за концом текущей лексемы, можно безопасно вызывать только
		// из IPreprocessor::OnLexerToBuffer
		function PeekChar(k : integer) : integer; stdcall;

		// прочитать следующий символ (после этого он не будет входить в следующую лексему),
		// можно безопасно вызывать только из IPreprocessor::OnLexerToBuffer
		procedure ConsumeChar; stdcall;

		// текущая позиция _лексического_ анализатора,
		// т.е. координаты символа, который будет первым
		// прочитан лексическим анализатором
		function GetCurrentLine     : integer; stdcall;
		function GetCurrentColumn   : integer; stdcall;
		function GetCurrentFileName : pChar; stdcall;

		// интерфейс, используемый для передачи сообщений об ошибках
		procedure SetOwner(an : pUnisanAnalyzer); stdcall;

		procedure Flush; stdcall;

		procedure Clear; stdcall;

		procedure Dump(file_name : PChar); stdcall;

		// текущая позиция (строка, столбец, имя файла) уже установлена?
		function IsPositionSet : boolean; stdcall;
	end;

	IUnisanAnalyzer = Interface(IUnknown)
		// запуск анализатора
		// перед вызовом необходимо указать текст для разбора с помощью
		// LexerIncludeText или LexerIncludeFile
		// true - нет ошибок
		// false - ошибка
		function Run : boolean; stdcall;

		// то же, что Run(), но с С-препроцессором
		//
		// source_path - пути для поиска #incldue "..."
		//
		// include_path - пути для поиска #incldue <...>
		// пути перечисляются через ',', ';' или '\n'
		//
		// defined_symbols - предопределённые символы
		// строка формируется так:
		// символ 1\n
		// значение символа 1\n
		// ...
		function RunWithPreprocessor(source_path, include_path, defined_symbols : PChar) : boolean; stdcall;

		// можно вызывать во время анализа
		procedure AddDefinedSymbol(symbol, value : PChar); stdcall;

		// сброс анализатора, остаётся только информация из arr-файла
		procedure Reset; stdcall;

		// завершение работы анализатора
		// Terminate может быть вызывана из методов IPreprocessor или IMessageSystem во время
		// работы анализатора. После вызова надо вернуть управление анализатору, после чего
		// он вернёт управление из метода IAnalyzer::Run()
		procedure Terminate; stdcall;

		// получение и установка потока символов
		function CharStream : pUnisanCharStream; stdcall;

		function  GetCharStream(cs : pUnisanCharStream) : boolean; stdcall;
		procedure SetCharStream(cs : pUnisanCharStream); stdcall;

		// прочитать следующую лексему, можно безопасно вызывать
		// только из IPreprocessor::OnLexerToBuffer
		procedure LexerGetNextToken(var t : TTokenData); stdcall;

		// пропустить лексему (не добавлять в буфер),
    	// надо вызывать, если лексема была прочитана LexerGetNextToken
		// можно безопасно вызывать только из IPreprocessor::OnLexerToBuffer
		procedure SkipToken(var t : TTokenData); stdcall;

		// добавить лексему в буфер, можно безопасно вызывать
		// только из IPreprocessor::OnLexerToBuffer
		procedure BufferAddToken(var t : TTokenData); stdcall;

		// посмотреть k-ю лексему в буфере. k=0 - текущая лексема, которая будет
		// первой прочитана синтаксическим анализатором
		// token присваивается указатель на k-ю лексему
		// Вызвает IPreprocessor::OnLexerToBuffer пока в буфере менее k+1 лексем
		function BufferPeekToken(k : integer) : pTokenData; stdcall;

		// создать лексему (для создания лексем всегда надо
		// использовать этот метод)
		function NewToken(token_text_buf_len : integer) : pTokenData; stdcall;

		// увеличить количество ссылок на лексему
		procedure AddRefToken(var t : TTokenData); stdcall;

		// создать копию лексемы
		function CloneToken(token: pTokenData) : pTokenData; stdcall;

		// уменьшить количество ссылок на лексему
		procedure ReleaseToken(var t : TTokenData); stdcall;

		// текущая позиция _синтаксического_ анализатора,
		// т.е. координаты первого символа
		// последней прочитанной лексемы
		function GetCurrentLine     : integer; stdcall;
		function GetCurrentColumn   : integer; stdcall;
		function GetCurrentFileName : pChar; stdcall;

		// возвращает вершину синтаксического дерева
		// stack_index==0 - текущий массив деревьев
		// index - индекс в этом массиве
		function GetTree(index, stack_index : integer) : pTreeNode; stdcall;

		// возвращает строку символов, соответствующую $<string_index> : TERM
		function GetString(string_index : integer): pChar; stdcall;


		// надо ли строить синтаксическое дерево
		// по умолчанию - да
		procedure SetTreeBuilder(b : boolean); stdcall;

		// надо ли вызывать методы препроцессора
		// по умолчанию - да
		procedure SetPreprocessor(b : bool); stdcall;

		// установить интерфейс для построения синтаксического дерева
		function LoadFromFile(file_name: pChar) : boolean; stdcall;

		// установить интерфейс для построения синтаксического дерева
		function LoadFromMemory(mem : pointer; mem_size : integer) : boolean; stdcall;

		// установить интерфейс для построения синтаксического дерева
		function LoadFromResource(module, resource_id : integer; resource_type : PChar) : boolean; stdcall;
	end;

	pUnisanFactory = ^IUnisanFactory;
	IUnisanFactory = interface(IUnknown)
		function CreateCharStream(cs : pUnisanCharStream) : boolean; stdcall;
		function CreateAnalyzer(ue : IUnisanExternal; ua : pUnisanAnalyzer) : boolean; stdcall;
	end;


	// получить интерфейс анализатора
	TCreateUnisanInstance = function (uf : pUnisanFactory) : boolean; stdcall;

implementation
end.