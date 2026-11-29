program LionProbe;
uses Crt, Video, GameVars, Elements, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
function SignedWord(value: word): integer;
begin
	if value >= $8000 then
		SignedWord := integer(value) - 65536
	else
		SignedWord := integer(value);
end;
procedure SetupLion(playerX, playerY: byte);
begin
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[0].X := playerX;
	Board.Stats[0].Y := playerY;
	Board.Tiles[playerX][playerY].Element := E_PLAYER;
	Board.Tiles[playerX][playerY].Color := ElementDefs[E_PLAYER].Color;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].P1 := 0;
	Board.Stats[1].Cycle := 1;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[10][10].Element := E_LION;
	Board.Tiles[10][10].Color := ElementDefs[E_LION].Color;
	World.Info.Health := 15;
	World.Info.BoardTimeSec := 7;
	World.Info.EnergizerTicks := 0;
	Board.Info.ReenterWhenZapped := false;
	Board.Info.Message := '';
	CurrentStatTicked := 1;
	GamePaused := false;
end;
procedure RunCase(caseId: integer; playerX, playerY: byte; seed: longint;
	targetX, targetY, targetElement, targetColor: byte);
var
	draw1, draw2, draw3, max2, max3, drawCount: integer;
	finalSeed: longint;
	i: integer;
begin
	SetupLion(playerX, playerY);
	Board.Tiles[targetX][targetY].Element := targetElement;
	Board.Tiles[targetX][targetY].Color := targetColor;
	RandSeed := seed;
	draw1 := Random(10);
	draw2 := -1;
	draw3 := -1;
	max2 := 2;
	max3 := -1;
	drawCount := 2;
	if draw1 > Board.Stats[1].P1 then begin
		max2 := 3;
		draw2 := Random(max2);
		if draw2 = 1 then begin
			max3 := 2;
			draw3 := Random(max3);
			drawCount := 3;
		end;
	end else begin
		draw2 := Random(2);
	end;
	RandSeed := seed;
	ElementDefs[E_LION].TickProc(1);
	finalSeed := RandSeed;
	Write(output, caseId, ' ', drawCount, ' ', draw1, ' ', draw2, ' ', draw3,
		' 10 ', max2, ' ', max3, ' ', SignedWord(word(finalSeed)),
		' ', SignedWord(word(finalSeed shr 16)));
	Write(output, ' ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', targetX, ' ', targetY,
		' ', Board.Tiles[targetX][targetY].Element, ' ', Board.Tiles[targetX][targetY].Color,
		' ', Board.Stats[1].Under.Element, ' ', Board.Stats[1].Under.Color,
		' ', World.Info.Health, ' ', Board.StatCount,
		' ', Board.Tiles[playerX][playerY].Color,
		' ', Length(Board.Info.Message));
	for i := 1 to 5 do begin
		if i <= Length(Board.Info.Message) then
			Write(output, ' ', Ord(Board.Info.Message[i]))
		else
			Write(output, ' 0');
	end;
	WriteLn(output, ' ', CurrentStatTicked, ' ', World.Info.BoardTimeSec);
end;
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	Assign(output, 'LION.OUT');
	Rewrite(output);
	RunCase(1, 13, 11, 3, 11, 10, E_EMPTY, $31);
	RunCase(2, 13, 13, 26, 10, 11, E_EMPTY, $31);
	RunCase(3, 13, 10, 0, 11, 10, E_EMPTY, $31);
	RunCase(4, 13, 11, 3, 11, 10, E_SOLID, $31);
	RunCase(5, 11, 10, 0, 11, 10, E_PLAYER, ElementDefs[E_PLAYER].Color);
	Close(output);
end.
