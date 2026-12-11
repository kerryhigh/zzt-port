program EditorStatTextBranchProbe;
uses Crt, Video, GameVars, Game, Input, Editor, TxtWind;
type
	PTextWindowLine = ^TTextWindowLine;
var
	textWindowLimitState: TTextWindowState;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
procedure CaptureTextWindowEditKeyCheckpoints;
var
	outputFile: text;
	step, line, column: integer;
begin
	TextWindowInitState(textWindowLimitState);
	TextWindowAppend(textWindowLimitState, 'OLD');
	TextWindowEditProbeReset;
	InputProbeSetEditorTape(KEY_RIGHT + KEY_INSERT + 'X' + KEY_INSERT +
		KEY_BACKSPACE + KEY_DELETE + KEY_LEFT + KEY_ENTER + KEY_DOWN + KEY_PAGE_DOWN +
		KEY_RIGHT + KEY_RIGHT + KEY_UP + 'A' + KEY_DOWN + KEY_PAGE_UP + KEY_PAGE_DOWN +
		KEY_LEFT + KEY_ENTER + KEY_UP + KEY_BACKSPACE + KEY_CTRL_Y + KEY_ESCAPE);
	TextWindowEdit(textWindowLimitState);
	TextWindowEditProbeEnabled := false;
	Assign(outputFile, 'EDTKEYS.OUT');
	Rewrite(outputFile);
	WriteLn(outputFile, TextWindowEditProbeCount);
	for step := 1 to TextWindowEditProbeCount do begin
		with TextWindowEditProbeData[step] do begin
			Write(outputFile, Key, ' ', LinePos, ' ', CharPos, ' ', Ord(InsertMode), ' ', LineCount);
			for line := 1 to 4 do begin
				Write(outputFile, ' ', LineLength[line]);
				for column := 1 to 50 do
					Write(outputFile, ' ', LineByte[line, column]);
			end;
			WriteLn(outputFile);
		end;
	end;
	Close(outputFile);
	TextWindowFree(textWindowLimitState);
end;
function TextWindowAliasByte(line: PTextWindowLine; index: integer): integer;
begin
	TextWindowAliasByte := 0;
	if (line <> nil) and (Length(line^) >= index) then
		TextWindowAliasByte := Ord(line^[index]);
end;
function TextWindowAliasLength(line: PTextWindowLine): integer;
begin
	TextWindowAliasLength := 0;
	if line <> nil then TextWindowAliasLength := Length(line^);
end;
procedure CaptureTextWindowEditAlias;
var
	outputFile: text;
	retainedLine, firstLine, secondLine: PTextWindowLine;
begin
	TextWindowInitState(textWindowLimitState);
	TextWindowAppend(textWindowLimitState, 'ABCDE');
	retainedLine := PTextWindowLine(textWindowLimitState.Lines[1]);
	InputProbeSetEditorTape(KEY_RIGHT + KEY_RIGHT + KEY_ENTER + KEY_ESCAPE);
	TextWindowEdit(textWindowLimitState);
	firstLine := nil;
	secondLine := nil;
	if textWindowLimitState.LineCount >= 1 then
		firstLine := PTextWindowLine(textWindowLimitState.Lines[1]);
	if textWindowLimitState.LineCount >= 2 then
		secondLine := PTextWindowLine(textWindowLimitState.Lines[2]);
	Assign(outputFile, 'EDTALIAS.OUT');
	Rewrite(outputFile);
	WriteLn(outputFile,
		textWindowLimitState.LineCount, ' ', Ord(firstLine = retainedLine), ' ',
		Ord(secondLine = retainedLine), ' ', Ord(firstLine <> secondLine), ' ',
		TextWindowAliasLength(retainedLine), ' ', TextWindowAliasByte(retainedLine, 1), ' ',
		TextWindowAliasByte(retainedLine, 2), ' ', TextWindowAliasLength(firstLine), ' ',
		TextWindowAliasByte(firstLine, 1), ' ', TextWindowAliasByte(firstLine, 2), ' ',
		TextWindowAliasLength(secondLine), ' ', TextWindowAliasByte(secondLine, 1), ' ',
		TextWindowAliasByte(secondLine, 2), ' ', TextWindowAliasByte(secondLine, 3));
	Close(outputFile);
	TextWindowFree(textWindowLimitState);
end;
procedure CaptureTextWindowEditMiddleAlias;
var
	outputFile: text;
	originalFirst, originalMiddle, originalThird: PTextWindowLine;
	firstLine, secondLine, thirdLine, fourthLine: PTextWindowLine;
begin
	TextWindowInitState(textWindowLimitState);
	TextWindowAppend(textWindowLimitState, 'ONE');
	TextWindowAppend(textWindowLimitState, 'ABCDE');
	TextWindowAppend(textWindowLimitState, 'THREE');
	originalFirst := PTextWindowLine(textWindowLimitState.Lines[1]);
	originalMiddle := PTextWindowLine(textWindowLimitState.Lines[2]);
	originalThird := PTextWindowLine(textWindowLimitState.Lines[3]);
	InputProbeSetEditorTape(KEY_DOWN + KEY_RIGHT + KEY_RIGHT + KEY_ENTER + KEY_ESCAPE);
	TextWindowEdit(textWindowLimitState);
	firstLine := nil;
	secondLine := nil;
	thirdLine := nil;
	fourthLine := nil;
	if textWindowLimitState.LineCount >= 1 then
		firstLine := PTextWindowLine(textWindowLimitState.Lines[1]);
	if textWindowLimitState.LineCount >= 2 then
		secondLine := PTextWindowLine(textWindowLimitState.Lines[2]);
	if textWindowLimitState.LineCount >= 3 then
		thirdLine := PTextWindowLine(textWindowLimitState.Lines[3]);
	if textWindowLimitState.LineCount >= 4 then
		fourthLine := PTextWindowLine(textWindowLimitState.Lines[4]);
	Assign(outputFile, 'EDTMID.OUT');
	Rewrite(outputFile);
	WriteLn(outputFile,
		textWindowLimitState.LineCount, ' ', Ord(firstLine = originalFirst), ' ',
		Ord(secondLine = originalMiddle), ' ', Ord(thirdLine = originalMiddle), ' ',
		Ord(fourthLine = originalThird), ' ', Ord(firstLine <> secondLine), ' ',
		Ord(firstLine <> thirdLine), ' ', Ord(firstLine <> fourthLine), ' ',
		Ord(secondLine <> thirdLine), ' ', Ord(secondLine <> fourthLine), ' ',
		Ord(thirdLine <> fourthLine), ' ',
		TextWindowAliasLength(firstLine), ' ', TextWindowAliasByte(firstLine, 1), ' ',
		TextWindowAliasByte(firstLine, 2), ' ', TextWindowAliasByte(firstLine, 3), ' ',
		TextWindowAliasLength(secondLine), ' ', TextWindowAliasByte(secondLine, 1), ' ',
		TextWindowAliasByte(secondLine, 2), ' ',
		TextWindowAliasLength(thirdLine), ' ', TextWindowAliasByte(thirdLine, 1), ' ',
		TextWindowAliasByte(thirdLine, 2), ' ', TextWindowAliasByte(thirdLine, 3), ' ',
		TextWindowAliasLength(fourthLine), ' ', TextWindowAliasByte(fourthLine, 1), ' ',
		TextWindowAliasByte(fourthLine, 2), ' ', TextWindowAliasByte(fourthLine, 3), ' ',
		TextWindowAliasByte(fourthLine, 4), ' ', TextWindowAliasByte(fourthLine, 5));
	Close(outputFile);
	TextWindowFree(textWindowLimitState);
end;
procedure CaptureTextWindowEditSplitEdgeCase(edgeCase: integer; var outputFile: text);
var
	retainedLine, firstLine, secondLine: PTextWindowLine;
	traceFile: text;
	tape: string;
	i: integer;
begin
	TextWindowInitState(textWindowLimitState);
	TextWindowAppend(textWindowLimitState, 'ABCDE');
	retainedLine := PTextWindowLine(textWindowLimitState.Lines[1]);
	tape := '';
	if edgeCase >= 2 then
		for i := 1 to 5 do tape := tape + KEY_RIGHT;
	tape := tape + KEY_ENTER;
	if edgeCase = 3 then tape := tape + KEY_ENTER;
	tape := tape + KEY_ESCAPE;
	TextWindowEditProbeReset;
	InputProbeSetEditorTape(tape);
	TextWindowEdit(textWindowLimitState);
	TextWindowEditProbeEnabled := false;
	firstLine := nil;
	secondLine := nil;
	if textWindowLimitState.LineCount >= 1 then
		firstLine := PTextWindowLine(textWindowLimitState.Lines[1]);
	if textWindowLimitState.LineCount >= 2 then
		secondLine := PTextWindowLine(textWindowLimitState.Lines[2]);
	Write(outputFile, edgeCase, ' ', textWindowLimitState.LineCount, ' ',
		Ord(firstLine = retainedLine), ' ', Ord(secondLine = retainedLine), ' ',
		Ord(firstLine <> secondLine), ' ');
	Write(outputFile, TextWindowAliasLength(firstLine));
	for i := 1 to 5 do Write(outputFile, ' ', TextWindowAliasByte(firstLine, i));
	Write(outputFile, ' ', TextWindowAliasLength(secondLine));
	for i := 1 to 5 do Write(outputFile, ' ', TextWindowAliasByte(secondLine, i));
	WriteLn(outputFile);
	Assign(traceFile, 'EDGEDKEY.OUT');
	if edgeCase = 1 then Rewrite(traceFile) else Append(traceFile);
	WriteLn(traceFile, edgeCase, ' ', TextWindowEditProbeCount);
	for i := 1 to TextWindowEditProbeCount do
		WriteLn(traceFile, edgeCase, ' ', TextWindowEditProbeData[i].Key, ' ',
			TextWindowEditProbeData[i].CharPos, ' ', TextWindowEditProbeData[i].LinePos, ' ',
			TextWindowEditProbeData[i].LineCount);
	Close(traceFile);
	TextWindowFree(textWindowLimitState);
end;
procedure CaptureTextWindowEditSplitEdges;
var
	outputFile: text;
begin
	Assign(outputFile, 'EDTEDGE.OUT');
	Rewrite(outputFile);
	CaptureTextWindowEditSplitEdgeCase(1, outputFile);
	CaptureTextWindowEditSplitEdgeCase(2, outputFile);
	CaptureTextWindowEditSplitEdgeCase(3, outputFile);
	Close(outputFile);
end;
procedure CaptureTextWindowLimitCase(initialLines: integer; var outputFile: text);
var
	i: integer;
	firstLength, firstByte, secondLength, secondByte, lastLength, lastByte: integer;
begin
	TextWindowInitState(textWindowLimitState);
	for i := 1 to initialLines do
		TextWindowAppend(textWindowLimitState, 'A');
	InputProbeSetEditorTape(KEY_ENTER + KEY_ESCAPE);
	TextWindowEdit(textWindowLimitState);
	firstLength := Length(textWindowLimitState.Lines[1]^);
	secondLength := Length(textWindowLimitState.Lines[2]^);
	lastLength := Length(textWindowLimitState.Lines[textWindowLimitState.LineCount]^);
	firstByte := 0;
	secondByte := 0;
	lastByte := 0;
	if firstLength > 0 then firstByte := Ord(textWindowLimitState.Lines[1]^[1]);
	if secondLength > 0 then secondByte := Ord(textWindowLimitState.Lines[2]^[1]);
	if lastLength > 0 then lastByte := Ord(textWindowLimitState.Lines[textWindowLimitState.LineCount]^[1]);
	WriteLn(outputFile, initialLines, ' ', textWindowLimitState.LineCount, ' ',
		firstLength, ' ', firstByte, ' ', secondLength, ' ', secondByte, ' ',
		lastLength, ' ', lastByte);
	TextWindowFree(textWindowLimitState);
end;
procedure CaptureTextWindowEditLimits;
var
	outputFile: text;
begin
	Assign(outputFile, 'EDTLMAX.OUT');
	Rewrite(outputFile);
	CaptureTextWindowLimitCase(1023, outputFile);
	CaptureTextWindowLimitCase(1024, outputFile);
	Close(outputFile);
end;
procedure CaptureTextWindowCharLimitCase(caseId, initialLength: integer; overwriteMode: boolean; var outputFile: text);
var
	i: integer;
	tape: string;
	lineText: string;
begin
	TextWindowInitState(textWindowLimitState);
	lineText := '';
	for i := 1 to initialLength do lineText := lineText + 'A';
	TextWindowAppend(textWindowLimitState, lineText);
	tape := '';
	if overwriteMode then tape := tape + KEY_INSERT;
	for i := 1 to 41 do tape := tape + KEY_RIGHT;
	tape := tape + 'B' + KEY_ESCAPE;
	InputProbeSetEditorTape(tape);
	TextWindowEdit(textWindowLimitState);
	Write(outputFile, caseId, ' ', textWindowLimitState.LineCount, ' ',
		Length(textWindowLimitState.Lines[1]^));
	for i := 1 to 42 do begin
		if i <= Length(textWindowLimitState.Lines[1]^) then
			Write(outputFile, ' ', Ord(textWindowLimitState.Lines[1]^[i]))
		else
			Write(outputFile, ' 0');
	end;
	WriteLn(outputFile);
	TextWindowFree(textWindowLimitState);
end;
procedure CaptureTextWindowCharLimits;
var
	outputFile: text;
begin
	Assign(outputFile, 'EDTLEN.OUT');
	Rewrite(outputFile);
	CaptureTextWindowCharLimitCase(1, 41, false, outputFile);
	CaptureTextWindowCharLimitCase(2, 42, false, outputFile);
	CaptureTextWindowCharLimitCase(3, 42, true, outputFile);
	Close(outputFile);
end;
procedure CaptureTextWindowEmptyEscape;
var
	outputFile: text;
begin
	TextWindowInitState(textWindowLimitState);
	TextWindowEditProbeReset;
	InputProbeSetEditorTape(KEY_ESCAPE);
	TextWindowEdit(textWindowLimitState);
	TextWindowEditProbeEnabled := false;
	Assign(outputFile, 'EDTEMPT.OUT');
	Rewrite(outputFile);
	with TextWindowEditProbeData[1] do
		WriteLn(outputFile, TextWindowEditProbeCount, ' ', Key, ' ', LinePos, ' ',
			CharPos, ' ', Ord(InsertMode), ' ', LineCount, ' ', LineLength[1], ' ',
			textWindowLimitState.LineCount);
	Close(outputFile);
	TextWindowFree(textWindowLimitState);
end;
procedure CaptureTextWindowCp437;
var
	outputFile: text;
	i: integer;
begin
	TextWindowInitState(textWindowLimitState);
	TextWindowAppend(textWindowLimitState, chr(128) + chr(130) + chr(255));
	InputProbeSetEditorTape(KEY_RIGHT + chr(255) + KEY_ESCAPE);
	TextWindowEdit(textWindowLimitState);
	Assign(outputFile, 'EDTCP437.OUT');
	Rewrite(outputFile);
	Write(outputFile, textWindowLimitState.LineCount, ' ',
		Length(textWindowLimitState.Lines[1]^));
	for i := 1 to Length(textWindowLimitState.Lines[1]^) do
		Write(outputFile, ' ', Ord(textWindowLimitState.Lines[1]^[i]));
	WriteLn(outputFile);
	Close(outputFile);
	TextWindowFree(textWindowLimitState);
end;
procedure CaptureEditorHelpFileWorkflow;
var
	helpText: text;
	savedFile, outputFile: file;
	bytes: array[0..127] of byte;
	fileLength, bytesRead, ioError: integer;
begin
	Assign(helpText, 'TEST.HLP');
	Rewrite(helpText);
	WriteLn(helpText, 'AZ');
	Close(helpText);
	ResourceDataHeader.EntryCount := -1;
	InputProbeSetEditorTape('TEST' + KEY_ENTER + 'X' + KEY_ESCAPE);
	EditorEditHelpFile;
	Assign(savedFile, 'TEST.HLP');
	Reset(savedFile, 1);
	ioError := IOResult;
	fileLength := 0;
	if ioError = 0 then fileLength := FileSize(savedFile);
	if (ioError = 0) and (fileLength > 0) then begin
		BlockRead(savedFile, bytes, fileLength, bytesRead);
		if bytesRead <> fileLength then fileLength := 0;
	end;
	if ioError = 0 then Close(savedFile);
	Assign(outputFile, 'EDHLP.OUT');
	Rewrite(outputFile, 1);
	if fileLength > 0 then BlockWrite(outputFile, bytes, fileLength);
	Close(outputFile);
end;
procedure CaptureEditorHelpFileMissingWorkflow;
var
	helpText: text;
	savedFile, outputFile: file;
	diagnosticFile: text;
	bytes: array[0..127] of byte;
	fileLength, bytesRead, ioError, ioAfterEdit, readError, step: integer;
begin
	Assign(helpText, 'MISSING.HLP');
	{$I-}
	Erase(helpText);
	ioError := IOResult;
	{$I+}
	ResourceDataHeader.EntryCount := -1;
	TextWindowEditProbeReset;
	TextWindowSaveProbeRewriteResult := -1;
	TextWindowSaveProbeWriteResult := -1;
	InputProbeSetEditorTape('MISSING' + KEY_ENTER + 'X' + KEY_ESCAPE);
	EditorEditHelpFile;
	TextWindowEditProbeEnabled := false;
	ioAfterEdit := IOResult;
	Assign(savedFile, 'MISSING.HLP');
	{$I-}
	Reset(savedFile, 1);
	readError := IOResult;
	{$I+}
	fileLength := 0;
	if readError = 0 then fileLength := FileSize(savedFile);
	if (readError = 0) and (fileLength > 0) then begin
		BlockRead(savedFile, bytes, fileLength, bytesRead);
		if bytesRead <> fileLength then fileLength := 0;
	end;
	if readError = 0 then Close(savedFile);
	Assign(outputFile, 'EDHLMIS.OUT');
	Rewrite(outputFile, 1);
	if fileLength > 0 then BlockWrite(outputFile, bytes, fileLength);
	Close(outputFile);
	Assign(diagnosticFile, 'EDHLMDG.OUT');
	Rewrite(diagnosticFile);
	WriteLn(diagnosticFile, ioAfterEdit, ' ', readError, ' ', fileLength, ' ',
		TextWindowEditProbeCount, ' ', TextWindowSaveProbeRewriteResult, ' ', TextWindowSaveProbeWriteResult);
	for step := 1 to TextWindowEditProbeCount do
		with TextWindowEditProbeData[step] do begin
			Write(diagnosticFile, Key, ' ', LinePos, ' ', CharPos, ' ',
				Ord(InsertMode), ' ', LineCount, ' ', LineLength[1]);
			if LineLength[1] > 0 then Write(diagnosticFile, ' ', LineByte[1, 1]);
			WriteLn(diagnosticFile);
		end;
	Close(diagnosticFile);
	Assign(helpText, 'MISSING.HLP');
	{$I-}
	Erase(helpText);
	ioError := IOResult;
	{$I+}
end;
begin
	VideoWriteText := QuietWrite;
	TextWindowEditProbeEnabled := false;
	TextWindowInit(5, 3, 50, 18);
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	WorldCreate;
	BoardCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	InputProbeSetEditorTape(KEY_ENTER + KEY_RIGHT + KEY_INSERT + 'X' + KEY_INSERT +
		KEY_BACKSPACE + KEY_DELETE + KEY_LEFT + KEY_ENTER + KEY_DOWN + KEY_PAGE_DOWN +
		KEY_RIGHT + KEY_RIGHT + KEY_UP + 'A' + KEY_DOWN + KEY_PAGE_UP + KEY_PAGE_DOWN +
		KEY_LEFT + KEY_ENTER + KEY_UP + KEY_BACKSPACE + KEY_CTRL_Y + KEY_ESCAPE);
	EditorLoop;
	CaptureTextWindowEditKeyCheckpoints;
	CaptureTextWindowEditAlias;
	CaptureTextWindowEditMiddleAlias;
	CaptureTextWindowEditSplitEdges;
	CaptureTextWindowEditLimits;
	CaptureTextWindowCharLimits;
	CaptureTextWindowEmptyEscape;
	CaptureTextWindowCp437;
	CaptureEditorHelpFileWorkflow;
	CaptureEditorHelpFileMissingWorkflow;
end.
