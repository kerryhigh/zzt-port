program BearProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	ix: integer;
procedure RunCase(playerX, playerY, bearX, bearY, p1: byte);
begin
	BoardCreate;
	Board.Tiles[30][12].Element := E_EMPTY;
	Board.Tiles[11][10].Element := E_EMPTY;
	Board.Tiles[11][10].Color := 0;
	Board.Stats[0].X := playerX;
	Board.Stats[0].Y := playerY;
	Board.Tiles[playerX][playerY].Element := E_PLAYER;
	Board.Tiles[playerX][playerY].Color := ElementDefs[E_PLAYER].Color;
	Board.StatCount := 1;
	Board.Stats[1].X := bearX;
	Board.Stats[1].Y := bearY;
	Board.Stats[1].P1 := p1;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[bearX][bearY].Element := E_BEAR;
	Board.Tiles[bearX][bearY].Color := ElementDefs[E_BEAR].Color;
	ElementDefs[E_BEAR].TickProc(1);
	WriteLn(output, Board.Stats[1].X, ' ', Board.Stats[1].Y, ' ',
		Board.Tiles[bearX][bearY].Element, ' ', Board.Tiles[bearX][bearY].Color, ' ',
		Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color);
end;
procedure RunBlockedCase;
begin
	BoardCreate;
	Board.Tiles[30][12].Element := E_EMPTY;
	Board.Tiles[11][10].Element := E_SOLID;
	Board.Tiles[11][10].Color := $2F;
	Board.Stats[0].X := 15;
	Board.Stats[0].Y := 13;
	Board.Tiles[15][13].Element := E_PLAYER;
	Board.Tiles[15][13].Color := ElementDefs[E_PLAYER].Color;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].P1 := 0;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[10][10].Element := E_BEAR;
	Board.Tiles[10][10].Color := ElementDefs[E_BEAR].Color;
	ElementDefs[E_BEAR].TickProc(1);
	WriteLn(output, Board.Stats[1].X, ' ', Board.Stats[1].Y, ' ',
		Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color, ' ',
		Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color);
end;

procedure ResetAttackScene(targetElement, targetColor, playerX: byte; health: integer);
begin
	WorldCreate;
	BoardCreate;
	GameStateElement := E_PLAYER;
	DebugEnabled := false;
	GamePaused := false;
	SoundEnabled := false;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';
	TickSpeed := 4;
	TickTimeDuration := 4;
	CurrentStatTicked := 1;
	World.Info.Health := health;
	Board.Info.ReenterWhenZapped := false;
	Board.Stats[0].X := playerX;
	Board.Stats[0].Y := 10;
	Board.Tiles[playerX][10].Element := E_PLAYER;
	Board.Tiles[playerX][10].Color := ElementDefs[E_PLAYER].Color;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].StepX := 0;
	Board.Stats[1].StepY := 0;
	Board.Stats[1].Cycle := 1;
	Board.Stats[1].P1 := 0;
	Board.Stats[1].P2 := 0;
	Board.Stats[1].P3 := 0;
	Board.Stats[1].Follower := -1;
	Board.Stats[1].Leader := -1;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Stats[1].Data := nil;
	Board.Stats[1].DataLen := 0;
	Board.Tiles[10][10].Element := E_BEAR;
	Board.Tiles[10][10].Color := ElementDefs[E_BEAR].Color;
	Board.Tiles[11][10].Element := targetElement;
	Board.Tiles[11][10].Color := targetColor;
end;

procedure RunAttackCase(caseId: byte; targetElement, targetColor, playerX: byte; health: integer);
begin
	ResetAttackScene(targetElement, targetColor, playerX, health);
	ElementDefs[E_BEAR].TickProc(1);
	Write(output, caseId, ' ', World.Info.Health, ' ', Board.StatCount, ' ', CurrentStatTicked, ' ',
		Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color, ' ',
		Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color, ' ',
		Board.Tiles[0][0].Element, ' ', Board.Tiles[0][0].Color, ' ',
		Board.Stats[1].X, ' ', Board.Stats[1].Y, ' ', Board.Stats[1].P2, ' ',
		Length(Board.Info.Message));
	for ix := 1 to 5 do
		if ix <= Length(Board.Info.Message) then Write(output, ' ', Ord(Board.Info.Message[ix]))
		else Write(output, ' 0');
	Write(output, ' ', SoundCurrentPriority, ' ', Length(SoundBuffer));
	for ix := 1 to 8 do
		if ix <= Length(SoundBuffer) then Write(output, ' ', Ord(SoundBuffer[ix]))
		else Write(output, ' 0');
	WriteLn(output);
end;
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	Assign(output, 'BEARPROB.OUT');
	Rewrite(output);
	RunCase(15, 13, 10, 10, 0);
	RunCase(10, 13, 10, 10, 0);
	RunCase(15, 13, 10, 10, 6);
	RunBlockedCase;
	RunAttackCase(5, E_PLAYER, ElementDefs[E_PLAYER].Color, 11, 15);
	RunAttackCase(6, E_BREAKABLE, $3A, 15, 15);
	Close(output);
end.
