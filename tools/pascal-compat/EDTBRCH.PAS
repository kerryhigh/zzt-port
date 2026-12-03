program EditorStatTextBranchProbe;
uses Crt, Video, GameVars, Game, Input, Editor, TxtWind;
var
	textWindowLimitState: TTextWindowState;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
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
begin
	VideoWriteText := QuietWrite;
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
	CaptureTextWindowEditLimits;
end.
