program BoardTileOutputProbe;
uses Crt, Video, GameVars, Elements, Game, Sounds;
var
	output: text;
	writeCount, lastWriteX, lastWriteY, lastWriteColor, lastWriteChar, lastWriteLength: integer;
	i, element: integer;
{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
begin
	Inc(writeCount);
	lastWriteX := x;
	lastWriteY := y;
	lastWriteColor := color;
	lastWriteLength := Length(text);
	if lastWriteLength > 0 then
		lastWriteChar := Ord(text[1])
	else
		lastWriteChar := -1;
end;
{$F-}

procedure CaptureTile(caseId, x, y, elementId, tileColor, isDark, torchTicks,
	playerX, playerY, forceDarkness, monochrome, tick, p1, stepX, stepY: integer);
begin
	BoardCreate;
	for i := 1 to MAX_STAT + 1 do begin
		FillChar(Board.Stats[i], SizeOf(Board.Stats[i]), 0);
		Board.Stats[i].Follower := -1;
		Board.Stats[i].Leader := -1;
	end;
	Board.StatCount := 1;
	Board.Stats[0].X := playerX;
	Board.Stats[0].Y := playerY;
	Board.Stats[1].X := x;
	Board.Stats[1].Y := y;
	Board.Stats[1].Cycle := 1;
	Board.Stats[1].P1 := p1;
	Board.Stats[1].StepX := stepX;
	Board.Stats[1].StepY := stepY;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[x][y].Element := elementId;
	Board.Tiles[x][y].Color := tileColor;
	Board.Info.IsDark := isDark <> 0;
	World.Info.TorchTicks := torchTicks;
	ForceDarknessOff := forceDarkness <> 0;
	VideoMonochrome := monochrome <> 0;
	CurrentTick := tick;
	writeCount := 0;
	lastWriteX := -1;
	lastWriteY := -1;
	lastWriteColor := -1;
	lastWriteChar := -1;
	lastWriteLength := 0;
	BoardDrawTile(x, y);
	WriteLn(output, 'tile ', caseId, ' ', writeCount, ' ', lastWriteLength,
		' ', lastWriteX, ' ', lastWriteY, ' ', lastWriteColor, ' ', lastWriteChar,
		' ', Board.Tiles[x][y].Element, ' ', Board.Tiles[x][y].Color);
end;

begin
	New(IoTmpBuf);
	TickSpeed := 4;
	WorldCreate;
	SoundUninstall;
	ElementDefs[E_PLAYER].Character := #2;
	VideoWriteText := CaptureWrite;
	Assign(output, 'TILEOUT.OUT');
	Rewrite(output);

	{ One direct BoardDrawTile observation for every defined element ID. }
	for element := 0 to MAX_ELEMENT do
		CaptureTile(element, 10, 10, element, $A6, 0, 0, 1, 1, 0, 0, 7, 5, 1, -1);

	{ Colored text cells use a different foreground attribute in monochrome mode. }
	for element := E_TEXT_BLUE to E_TEXT_WHITE do
		CaptureTile(54 + (element - E_TEXT_BLUE), 10, 10, element, $A6,
			0, 0, 1, 1, 0, 1, 7, 5, 1, -1);

	{ Darkness, visible elements, torch radius boundary, and ForceDarknessOff. }
	CaptureTile(61, 12, 12, E_NORMAL, $A6, 1, 0, 1, 1, 0, 0, 7, 5, 1, -1);
	CaptureTile(62, 12, 12, E_PLAYER, $A6, 1, 0, 1, 1, 0, 0, 7, 5, 1, -1);
	CaptureTile(63, 12, 12, E_PASSAGE, $A6, 1, 0, 1, 1, 0, 0, 7, 5, 1, -1);
	CaptureTile(64, 12, 12, E_TORCH, $A6, 1, 0, 1, 1, 0, 0, 7, 5, 1, -1);
	CaptureTile(65, 14, 10, E_NORMAL, $A6, 1, 1, 10, 10, 0, 0, 7, 5, 1, -1);
	CaptureTile(66, 10, 15, E_NORMAL, $A6, 1, 1, 10, 10, 0, 0, 7, 5, 1, -1);
	CaptureTile(67, 14, 10, E_NORMAL, $A6, 1, 0, 10, 10, 0, 0, 7, 5, 1, -1);
	CaptureTile(68, 14, 10, E_NORMAL, $A6, 1, 0, 10, 10, 1, 0, 7, 5, 1, -1);

	{ Pascal's tile array includes the outer fringe; byte coordinates wrap at zero. }
	CaptureTile(69, 0, 0, E_NORMAL, $D4, 0, 0, 10, 10, 0, 0, 7, 5, 1, -1);
	CaptureTile(70, BOARD_WIDTH + 1, BOARD_HEIGHT + 1, E_NORMAL, $D4,
		0, 0, 10, 10, 0, 0, 7, 5, 1, -1);

	Close(output);
end.
