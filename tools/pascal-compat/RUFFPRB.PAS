program RuffPrb;
uses Crt, Video, GameVars, Elements, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;

function FindSeed3(max1, value1, max2, value2, max3, value3: integer): longint;
var
	candidate: longint;
	r1, r2, r3: integer;
begin
	FindSeed3 := -1;
	for candidate := 0 to 100000 do begin
		RandSeed := candidate;
		r1 := Random(max1);
		if r1 = value1 then begin
			r2 := Random(max2);
			if r2 = value2 then begin
				r3 := Random(max3);
				if r3 = value3 then begin
					FindSeed3 := candidate;
					exit;
				end;
			end;
		end;
	end;
end;

function FindSeed2(max1, value1, max2, value2: integer): longint;
var
	candidate: longint;
	r1, r2: integer;
begin
	FindSeed2 := -1;
	for candidate := 0 to 100000 do begin
		RandSeed := candidate;
		r1 := Random(max1);
		if r1 = value1 then begin
			r2 := Random(max2);
			if r2 = value2 then begin
				FindSeed2 := candidate;
				exit;
			end;
		end;
	end;
end;

procedure SetupRuffian(playerX, playerY: byte);
begin
	BoardCreate;
	{ Match the production callback fixture's initialized game-loop duration. }
	TickSpeed := 2;
	TickTimeDuration := 4;
	Board.StatCount := 1;
	Board.Stats[0].X := playerX;
	Board.Stats[0].Y := playerY;
	Board.Tiles[playerX][playerY].Element := E_PLAYER;
	Board.Tiles[playerX][playerY].Color := ElementDefs[E_PLAYER].Color;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].P1 := 8;
	Board.Stats[1].P2 := 8;
	Board.Stats[1].StepX := 0;
	Board.Stats[1].StepY := 0;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Stats[1].Cycle := 1;
	Board.Tiles[10][10].Element := E_RUFFIAN;
	Board.Tiles[10][10].Color := ElementDefs[E_RUFFIAN].Color;
	World.Info.Health := 15;
	World.Info.BoardTimeSec := 7;
	World.Info.EnergizerTicks := 0;
	Board.Info.ReenterWhenZapped := false;
	Board.Info.Message := '';
	CurrentStatTicked := 1;
	GamePaused := false;
end;

procedure PrintRuffian(labelText: string; draws: string);
var
	i: integer;
begin
	Write(output, labelText, ' draws ', draws,
		' player ', Board.Stats[0].X, ' ', Board.Stats[0].Y);
	Write(output, ' ruffian ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' step ', Board.Stats[1].StepX, ' ', Board.Stats[1].StepY);
	Write(output, ' under ', Board.Stats[1].Under.Element, ' ', Board.Stats[1].Under.Color,
		' tiles ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color);
	Write(output, ' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' ', Board.Tiles[12][10].Element, ' ', Board.Tiles[12][10].Color);
	Write(output, ' health ', World.Info.Health, ' stats ', Board.StatCount,
		' playercolor ', Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Color,
		' message ', Length(Board.Info.Message));
	for i := 1 to 5 do begin
		if i <= Length(Board.Info.Message) then
			Write(output, ' ', Ord(Board.Info.Message[i]))
		else
			Write(output, ' 0');
	end;
	WriteLn(output, ' tick ', CurrentStatTicked, ' time ', World.Info.BoardTimeSec,
		' timer ', Board.Stats[1].P2);
	Flush(output);
end;

var
	wakeSeed, moveSeed, stopSeed, wakeRandomSeed, blockedSeed: longint;
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	wakeSeed := FindSeed3(17, 16, 9, 8, 2, 0);
	moveSeed := FindSeed3(9, 0, 2, 0, 17, 0);
	stopSeed := FindSeed2(9, 8, 17, 16);
	{ These were found using the direct Turbo Pascal Random sequence and are pinned for repeatable runs. }
	wakeRandomSeed := 925;
	blockedSeed := 0;
	Assign(output, 'RUFFIAN.OUT');
	Rewrite(output);
	WriteLn(output, 'seeds ', wakeSeed, ' ', moveSeed, ' ', stopSeed, ' ',
		0, ' ', wakeRandomSeed, ' ', blockedSeed, ' ', 0);
	SetupRuffian(20, 10);
	RandSeed := wakeSeed;
	ElementDefs[E_RUFFIAN].TickProc(1);
	PrintRuffian('wake', '16 8 0');
	RandSeed := moveSeed;
	ElementDefs[E_RUFFIAN].TickProc(1);
	PrintRuffian('move-retain', '0 0 0');
	Board.Stats[1].P1 := 0;
	RandSeed := stopSeed;
	ElementDefs[E_RUFFIAN].TickProc(1);
	PrintRuffian('move-stop', '8 16');

	SetupRuffian(20, 10);
	RandSeed := 0;
	ElementDefs[E_RUFFIAN].TickProc(1);
	PrintRuffian('sleep', '0');

	SetupRuffian(20, 10);
	Board.Stats[1].P1 := 0;
	RandSeed := wakeRandomSeed;
	ElementDefs[E_RUFFIAN].TickProc(1);
	PrintRuffian('wake-random', '16 1 2');

	SetupRuffian(20, 10);
	Board.Stats[1].StepX := 1;
	Board.Tiles[11][10].Element := E_SOLID;
	Board.Tiles[11][10].Color := $1F;
	RandSeed := blockedSeed;
	ElementDefs[E_RUFFIAN].TickProc(1);
	PrintRuffian('blocked', '0 0');

	SetupRuffian(11, 10);
	Board.Stats[1].StepX := 1;
	RandSeed := 0;
	ElementDefs[E_RUFFIAN].TickProc(1);
	PrintRuffian('player-attack', '0 0');

	SetupRuffian(20, 15);
	Board.Tiles[20][10].Element := E_EMPTY;
	Board.Tiles[20][10].Color := $70;
	Board.Stats[1].StepX := 1;
	RandSeed := 0;
	ElementDefs[E_RUFFIAN].TickProc(1);
	PrintRuffian('unaligned-move', '0');
	Close(output);
end.
