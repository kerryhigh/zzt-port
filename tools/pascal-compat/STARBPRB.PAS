program StarBranchProbe;
uses Crt, Video, GameVars, Elements, Game, Sounds;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}

procedure SetupBranchCase(targetElement: byte; targetColor: byte; nextElement: byte);
begin
	Board.StatCount := 1;
	Board.Stats[0].X := 13;
	Board.Stats[0].Y := 10;
	Board.Stats[0].StepX := 0;
	Board.Stats[0].StepY := 0;
	Board.Stats[0].Cycle := 1;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := 0;
	Board.Stats[0].Data := nil;
	Board.Stats[0].DataPos := 0;
	Board.Stats[0].DataLen := 0;
	Board.Tiles[13][10].Element := E_PLAYER;
	Board.Tiles[13][10].Color := ElementDefs[E_PLAYER].Color;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].StepX := 0;
	Board.Stats[1].StepY := 0;
	Board.Stats[1].Cycle := ElementDefs[E_STAR].Cycle;
	Board.Stats[1].P1 := 0;
	Board.Stats[1].P2 := 3;
	Board.Stats[1].P3 := 0;
	Board.Stats[1].Follower := -1;
	Board.Stats[1].Leader := -1;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Stats[1].Data := nil;
	Board.Stats[1].DataPos := 0;
	Board.Stats[1].DataLen := 0;
	Board.Tiles[10][10].Element := E_STAR;
	Board.Tiles[10][10].Color := ElementDefs[E_STAR].Color;
	Board.Tiles[11][10].Element := targetElement;
	Board.Tiles[11][10].Color := targetColor;
	Board.Tiles[12][10].Element := nextElement;
	Board.Tiles[12][10].Color := ElementDefs[nextElement].Color;
	if targetElement = E_PLAYER then begin
		Board.Stats[0].X := 11;
		Board.Tiles[13][10].Element := E_EMPTY;
		Board.Tiles[13][10].Color := ElementDefs[E_EMPTY].Color;
	end;
	World.Info.Health := 100;
	World.Info.Score := 0;
	World.Info.EnergizerTicks := 0;
	CurrentTick := 0;
	RandSeed := 0;
	SoundBlockQueueing := false;
	SoundBuffer := '';
	SoundBufferPos := 1;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
end;

procedure WriteBranchResult(caseId: integer; caseName: string; var output: text);
var
	i: integer;
begin
	Write(output, caseName, ' ', caseId, ' ');
	if Board.StatCount > 0 then begin
		with Board.Stats[1] do
			Write(output, P2, ' ', X, ' ', Y, ' ', StepX, ' ', StepY, ' ',
				Under.Element, ' ', Under.Color, ' ');
	end else
		Write(output, '-1 -1 -1 -1 -1 -1 -1 ');
	Write(output, Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color, ' ',
		Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color, ' ',
		Board.StatCount, ' ', Ord(SoundIsPlaying), ' ', SoundCurrentPriority, ' ',
		SoundBufferPos, ' ', Length(SoundBuffer), ' ');
	for i := 1 to 8 do
		if i <= Length(SoundBuffer) then
			Write(output, Ord(SoundBuffer[i]), ' ')
		else
			Write(output, '0 ');
	WriteLn(output, World.Info.Health, ' ', World.Info.Score, ' ', RandSeed, ' ',
		Board.Tiles[12][10].Element, ' ', Board.Tiles[12][10].Color);
end;

var
	output: text;
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	BoardCreate;
	Assign(output, 'STARBPRB.OUT');
	Rewrite(output);
	SetupBranchCase(E_EMPTY, 0, E_EMPTY);
	ElementDefs[E_STAR].TickProc(1);
	WriteBranchResult(5, 'branch-empty', output);
	SetupBranchCase(E_BREAKABLE, ElementDefs[E_BREAKABLE].Color, E_EMPTY);
	ElementDefs[E_STAR].TickProc(1);
	WriteBranchResult(6, 'branch-breakable', output);
	SetupBranchCase(E_SOLID, ElementDefs[E_SOLID].Color, E_EMPTY);
	ElementDefs[E_STAR].TickProc(1);
	WriteBranchResult(7, 'branch-wall', output);
	SetupBranchCase(E_PLAYER, ElementDefs[E_PLAYER].Color, E_EMPTY);
	ElementDefs[E_STAR].TickProc(1);
	WriteBranchResult(8, 'branch-player', output);
	SetupBranchCase(E_BOULDER, ElementDefs[E_BOULDER].Color, E_EMPTY);
	ElementDefs[E_STAR].TickProc(1);
	WriteBranchResult(9, 'branch-push-open', output);
	SetupBranchCase(E_BOULDER, ElementDefs[E_BOULDER].Color, E_SOLID);
	ElementDefs[E_STAR].TickProc(1);
	WriteBranchResult(10, 'branch-push-blocked', output);
	Close(output);
end.
