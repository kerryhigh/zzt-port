program SharkProbe;
uses Crt, Video, GameVars, Elements, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
procedure SetupShark(playerX: byte; targetElement: byte);
begin
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[0].X := playerX;
	Board.Stats[0].Y := 10;
	Board.Tiles[playerX][10].Element := E_PLAYER;
	Board.Tiles[playerX][10].Color := ElementDefs[E_PLAYER].Color;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].P1 := 0;
	Board.Stats[1].Cycle := 1;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[10][10].Element := E_SHARK;
	Board.Tiles[10][10].Color := ElementDefs[E_SHARK].Color;
	Board.Tiles[11][10].Element := targetElement;
	if targetElement = E_WATER then
		Board.Tiles[11][10].Color := $13
	else if targetElement = E_PLAYER then
		Board.Tiles[11][10].Color := ElementDefs[E_PLAYER].Color
	else
		Board.Tiles[11][10].Color := $31;
	World.Info.Health := 15;
	World.Info.BoardTimeSec := 7;
	World.Info.EnergizerTicks := 0;
	Board.Info.ReenterWhenZapped := false;
	Board.Info.Message := '';
	CurrentStatTicked := 1;
	GamePaused := false;
end;
var
	output: text;
procedure RunSharkCase(caseId: integer; playerX: byte; targetElement: byte; seed: longint);
var
	draw1, draw2, secondMax, i: integer;
	finalSeed: longint;
begin
	SetupShark(playerX, targetElement);
	RandSeed := seed;
	draw1 := Random(10);
	if draw1 > Board.Stats[1].P1 then
		secondMax := 3
	else
		secondMax := 2;
	draw2 := Random(secondMax);
	RandSeed := seed;
	ElementDefs[E_SHARK].TickProc(1);
	finalSeed := RandSeed;
	Write(output, caseId, ' ', draw1, ' ', draw2, ' ', finalSeed,
		' ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' ', Board.Stats[1].Under.Element, ' ', Board.Stats[1].Under.Color,
		' ', World.Info.Health, ' ', Board.StatCount,
		' ', Board.Tiles[playerX][10].Color,
		' ', Length(Board.Info.Message));
	for i := 1 to 5 do begin
		if i <= Length(Board.Info.Message) then
			Write(output, ' ', Ord(Board.Info.Message[i]))
		else
			Write(output, ' 0');
	end;
	WriteLn(output, ' ', CurrentStatTicked, ' ', World.Info.BoardTimeSec,
		' 2 10 ', secondMax, ' -1 ', draw1, ' ', draw2, ' -1');
end;
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	Assign(output, 'SHARK.OUT');
	Rewrite(output);
	RunSharkCase(1, 13, E_WATER, 3);
	RunSharkCase(2, 13, E_WATER, 0);
	RunSharkCase(3, 13, E_EMPTY, 0);
	RunSharkCase(4, 11, E_PLAYER, 0);
	Close(output);
end.
