program TransitionCellDrawProbe;
uses Crt, Video, GameVars, Elements, Game;
const
	EVENT_CAPACITY = 3500;
var
	output: text;
	captureEnabled: boolean;
	eventCount: integer;
	eventOverflow: boolean;
	caseName: string[20];
	cell, x, y, i, pattern: integer;
	tileTypes: array[0..3] of byte;
{$F+}
procedure CaptureWrite(writeX, writeY, color: byte; text: TVideoLine);
var
	characterIndex: integer;
begin
	if not captureEnabled then
		exit;
	for characterIndex := 1 to Length(text) do begin
		Inc(eventCount);
		if eventCount <= EVENT_CAPACITY then
			WriteLn(output, 'EVENT ', caseName, ' ', eventCount,
				' ', writeX + characterIndex - 1,
				' ', writeY, ' ', color, ' ', Ord(text[characterIndex]))
		else
			eventOverflow := true;
	end;
end;
{$F-}

procedure BeginCase(newCaseName: string);
begin
	caseName := newCaseName;
	eventCount := 0;
	eventOverflow := false;
	WriteLn(output, 'CASE ', caseName);
	captureEnabled := true;
end;

procedure EndCase;
begin
	captureEnabled := false;
	WriteLn(output, 'END ', caseName, ' ', eventCount, ' ', Ord(eventOverflow));
end;

begin
	Assign(output, 'TRNDRAW.OUT');
	Rewrite(output);
	VideoWriteText := CaptureWrite;
	New(IoTmpBuf);
	WorldCreate;
	VideoMonochrome := false;
	World.Info.TorchTicks := 0;
	Board.Info.IsDark := false;
	Board.Stats[0].X := 30;
	Board.Stats[0].Y := 12;
	tileTypes[0] := E_EMPTY;
	tileTypes[1] := E_NORMAL;
	tileTypes[2] := E_SOLID;
	tileTypes[3] := E_TEXT_WHITE;
	for x := 1 to BOARD_WIDTH do
		for y := 1 to BOARD_HEIGHT do begin
			pattern := (x * 7 + y * 13) mod 4;
			Board.Tiles[x][y].Element := tileTypes[pattern];
			Board.Tiles[x][y].Color := (x * 3 + y * 5) mod 256;
		end;
	TransitionTableSize := BOARD_WIDTH * BOARD_HEIGHT;
	cell := 0;
	for i := 1 to TransitionTableSize do begin
		TransitionTable[i].X := (cell mod BOARD_WIDTH) + 1;
		TransitionTable[i].Y := (cell div BOARD_WIDTH) + 1;
		cell := cell + 37;
		if cell >= TransitionTableSize then
			cell := cell - TransitionTableSize;
	end;

	BeginCase('fill-load');
	TransitionDrawToFill(#219, $44);
	EndCase;
	BeginCase('board-change');
	TransitionDrawToFill(#219, $05);
	TransitionDrawToBoard;
	EndCase;
	Close(output);
end.
