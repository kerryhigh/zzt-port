program CentipPr;
uses Crt, Video, GameVars, Elements, Game, Sounds;
type
	TAttackRandomTrace = array[1..4] of integer;
	TCentipedeDrawWrite = record
		X, Y, Color, TextLength, Character: integer;
	end;
const
	CentipedeDrawWriteCapacity = 16;
var
	centipedeDrawCaptureEnabled: boolean;
	centipedeDrawWriteCount: integer;
	centipedeDrawWriteOverflow: boolean;
	centipedeDrawWrites: array[1..CentipedeDrawWriteCapacity] of TCentipedeDrawWrite;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
	if centipedeDrawCaptureEnabled then begin
		if (Length(text) <> 1) or (centipedeDrawWriteCount >= CentipedeDrawWriteCapacity) then
			centipedeDrawWriteOverflow := true
		else begin
			Inc(centipedeDrawWriteCount);
			centipedeDrawWrites[centipedeDrawWriteCount].X := x;
			centipedeDrawWrites[centipedeDrawWriteCount].Y := y;
			centipedeDrawWrites[centipedeDrawWriteCount].Color := color;
			centipedeDrawWrites[centipedeDrawWriteCount].TextLength := Length(text);
			centipedeDrawWrites[centipedeDrawWriteCount].Character := Ord(text[1]);
		end;
	end;
end;
{$F-}
var
	output: text;

procedure CaptureCentipedeCallback(elementId, statId: integer);
begin
	centipedeDrawWriteCount := 0;
	centipedeDrawWriteOverflow := false;
	centipedeDrawCaptureEnabled := true;
	ElementDefs[elementId].TickProc(statId);
	centipedeDrawCaptureEnabled := false;
end;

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

procedure SetupCentipede(chainLength: byte; blocked: boolean);
var
	i: byte;
	x: byte;
begin
	BoardCreate;
	Board.StatCount := chainLength;
	Board.Stats[0].X := 2;
	Board.Stats[0].Y := 2;
	Board.Tiles[2][2].Element := E_PLAYER;
	Board.Tiles[2][2].Color := ElementDefs[E_PLAYER].Color;
	for i := 1 to chainLength do begin
		x := 11 - i;
		Board.Stats[i].X := x;
		Board.Stats[i].Y := 10;
		Board.Stats[i].Cycle := 1;
		Board.Stats[i].StepX := 1;
		Board.Stats[i].StepY := 0;
		Board.Stats[i].P1 := 4;
		Board.Stats[i].P2 := 0;
		Board.Stats[i].P3 := 0;
		Board.Stats[i].Leader := i - 1;
		Board.Stats[i].Follower := i + 1;
		Board.Stats[i].Under.Element := E_EMPTY;
		Board.Stats[i].Under.Color := $70;
		Board.Stats[i].Data := nil;
		Board.Stats[i].DataPos := 0;
		Board.Stats[i].DataLen := 0;
		Board.Stats[i].unk1 := nil;
		Board.Stats[i].unk2 := nil;
		if i = 1 then begin
			Board.Stats[i].Leader := -1;
			Board.Tiles[x][10].Element := E_CENTIPEDE_HEAD;
		end else begin
			Board.Tiles[x][10].Element := E_CENTIPEDE_SEGMENT;
		end;
		Board.Tiles[x][10].Color := ElementDefs[Board.Tiles[x][10].Element].Color;
	end;
	Board.Stats[chainLength].Follower := -1;
	Board.Stats[0].StepX := 0;
	Board.Stats[0].StepY := 0;
	Board.Stats[0].Cycle := 1;
	Board.Stats[0].P1 := 0;
	Board.Stats[0].P2 := 0;
	Board.Stats[0].P3 := 0;
	Board.Stats[0].Leader := 0;
	Board.Stats[0].Follower := 0;
	Board.Stats[0].Data := nil;
	Board.Stats[0].DataPos := 0;
	Board.Stats[0].DataLen := 0;
	Board.Stats[0].unk1 := nil;
	Board.Stats[0].unk2 := nil;
	if blocked then begin
		Board.Tiles[11][10].Element := E_SOLID;
		Board.Tiles[10][9].Element := E_SOLID;
		Board.Tiles[10][11].Element := E_SOLID;
	end else begin
		Board.Tiles[11][10].Element := E_EMPTY;
		Board.Tiles[11][10].Color := $70;
	end;
	World.Info.EnergizerTicks := 0;
end;

procedure PrintChain(labelText: string; seed: longint; draws: string);
var
	i: integer;
begin
	Write(output, labelText, ' seed ', seed, ' draws ', draws,
		' count ', Board.StatCount);
	if Board.StatCount >= 1 then
		Write(output, ' s1 ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
			' ', Board.Stats[1].StepX, ' ', Board.Stats[1].StepY,
			' ', Board.Stats[1].Leader, ' ', Board.Stats[1].Follower,
			' ', Board.Stats[1].P1, ' ', Board.Stats[1].P2);
	if Board.StatCount >= 2 then
		Write(output, ' s2 ', Board.Stats[2].X, ' ', Board.Stats[2].Y,
			' ', Board.Stats[2].StepX, ' ', Board.Stats[2].StepY,
			' ', Board.Stats[2].Leader, ' ', Board.Stats[2].Follower,
			' ', Board.Stats[2].P1, ' ', Board.Stats[2].P2);
	if Board.StatCount >= 3 then
		Write(output, ' s3 ', Board.Stats[3].X, ' ', Board.Stats[3].Y,
			' ', Board.Stats[3].StepX, ' ', Board.Stats[3].StepY,
			' ', Board.Stats[3].Leader, ' ', Board.Stats[3].Follower,
			' ', Board.Stats[3].P1, ' ', Board.Stats[3].P2);
	Write(output, ' row ', Board.Tiles[8][10].Element, ' ', Board.Tiles[8][10].Color,
		' ', Board.Tiles[9][10].Element, ' ', Board.Tiles[9][10].Color,
		' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' stat1-tile ', Board.Tiles[Board.Stats[1].X][Board.Stats[1].Y].Element, ' ',
		Board.Tiles[Board.Stats[1].X][Board.Stats[1].Y].Color,
		' seed-after ', RandSeed, ' writes ');
	if centipedeDrawWriteOverflow then
		Write(output, -1)
	else begin
		Write(output, centipedeDrawWriteCount);
		for i := 1 to centipedeDrawWriteCount do
			with centipedeDrawWrites[i] do
				Write(output, ' ', X, ' ', Y, ' ', Color, ' ', TextLength, ' ', Character);
	end;
	WriteLn(output);
end;

procedure PrintAttack(labelText: string; caseId, drawCount: integer;
	randomMax, randomValues: TAttackRandomTrace; seedAfter: longint);
var
	statId, i: integer;
	messageStatId: integer;
begin
	messageStatId := GetStatIdAt(0, 0);
	Write(output, labelText, ' ', caseId, ' ', drawCount);
	for i := 1 to 4 do
		Write(output, ' ', randomMax[i], ' ', randomValues[i]);
	Write(output, ' ', seedAfter,
		' ', World.Info.Health,
		' ', Board.StatCount,
		' ', CurrentStatTicked,
		' ', World.Info.BoardTimeSec,
		' ', Board.Stats[0].X, ' ', Board.Stats[0].Y,
		' ', Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Color,
		' ', messageStatId,
		' ', Board.Tiles[0][0].Element, ' ', Board.Tiles[0][0].Color);
	if messageStatId <> -1 then
		Write(output, ' ', Board.Stats[messageStatId].P2)
	else
		Write(output, ' -1');
	Write(output, ' ', Length(Board.Info.Message));
	for i := 1 to 5 do begin
		if i <= Length(Board.Info.Message) then
			Write(output, ' ', Ord(Board.Info.Message[i]))
		else
			Write(output, ' 0');
	end;
	Write(output,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[9][10].Element, ' ', Board.Tiles[9][10].Color);
	for statId := 0 to 2 do begin
		if statId <= Board.StatCount then begin
			with Board.Stats[statId] do
				Write(output,
					' ', X, ' ', Y, ' ', StepX, ' ', StepY, ' ', Cycle,
					' ', Leader, ' ', Follower, ' ', P1, ' ', P2,
					' ', Board.Tiles[X][Y].Element, ' ', Board.Tiles[X][Y].Color);
		end else
			for i := 1 to 11 do Write(output, ' -1');
	end;
	Write(output, ' ', SoundCurrentPriority,
		' ', Length(SoundBuffer), ' ', SoundBufferPos,
		' ', Ord(SoundIsPlaying));
	for i := 1 to 16 do begin
		if i <= Length(SoundBuffer) then
			Write(output, ' ', Ord(SoundBuffer[i]))
		else
			Write(output, ' 0');
	end;
	WriteLn(output);
end;

procedure CaptureAttackRandoms(var drawCount: integer;
	var randomMax, randomValues: TAttackRandomTrace; var seedAfter: longint);
var
	i: integer;
begin
	seedAfter := RandSeed;
	RandSeed := 0;
	drawCount := 0;
	for i := 1 to 4 do begin
		randomMax[i] := -1;
		randomValues[i] := -1;
	end;
	randomMax[1] := 10;
	randomValues[1] := Random(10);
	Inc(drawCount);
	randomMax[2] := 10;
	randomValues[2] := Random(10);
	Inc(drawCount);
	if ParamStr(1) = '3' then begin
		randomMax[3] := 3;
		randomValues[3] := Random(3);
		Inc(drawCount);
		if randomValues[3] = 0 then begin
			randomMax[4] := 2;
			randomValues[4] := Random(2);
			Inc(drawCount);
		end;
	end;
	RandSeed := seedAfter;
end;

procedure SetupCentipedeAttack(chainLength: byte);
begin
	SetupCentipede(chainLength, false);
	Board.Tiles[2][2].Element := E_EMPTY;
	Board.Tiles[2][2].Color := $70;
	Board.Stats[0].X := 11;
	Board.Stats[0].Y := 10;
	Board.Tiles[11][10].Element := E_PLAYER;
	Board.Tiles[11][10].Color := ElementDefs[E_PLAYER].Color;
	Board.Stats[1].P1 := 0;
	Board.Stats[1].P2 := 0;
	Board.Stats[1].StepX := 1;
	Board.Stats[1].StepY := 0;
	World.Info.Health := 15;
	World.Info.BoardTimeSec := 7;
	Board.Info.ReenterWhenZapped := false;
	Board.Info.Message := '';
	CurrentStatTicked := 1;
	TickTimeDuration := 4;
	SoundEnabled := true;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundBuffer := '';
	SoundBufferPos := 0;
	SoundDurationCounter := 1;
	SoundIsPlaying := false;
end;

var
	chainSeed, reverseSeed: longint;
	attackSeedAfter: longint;
	attackDrawCount: integer;
	attackRandomMax, attackRandomValues: TAttackRandomTrace;
begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	chainSeed := 0;
	reverseSeed := FindSeed3(10, 0, 2, 0, 2, 0);
	if ParamCount > 0 then begin
		if ParamStr(1) = '1' then begin
			Assign(output, 'CENTIA1.OUT');
			SetupCentipedeAttack(1);
		end else if ParamStr(1) = '2' then begin
			Assign(output, 'CENTIA2.OUT');
			SetupCentipedeAttack(2);
		end else begin
			Assign(output, 'CENTIA3.OUT');
			SetupCentipedeAttack(1);
			Board.Stats[1].P2 := 40;
		end;
		Rewrite(output);
		RandSeed := 0;
		ElementDefs[E_CENTIPEDE_HEAD].TickProc(1);
		CaptureAttackRandoms(attackDrawCount, attackRandomMax, attackRandomValues, attackSeedAfter);
		if ParamStr(1) = '1' then
			PrintAttack('attack-no-follower', 1, attackDrawCount, attackRandomMax, attackRandomValues, attackSeedAfter)
		else if ParamStr(1) = '2' then
			PrintAttack('attack-follower', 2, attackDrawCount, attackRandomMax, attackRandomValues, attackSeedAfter)
		else
			PrintAttack('deviance-random', 3, attackDrawCount, attackRandomMax, attackRandomValues, attackSeedAfter);
		Close(output);
		Halt;
	end;
	Assign(output, 'CENTIP.OUT');
	Rewrite(output);
	SetupCentipede(2, false);
	RandSeed := chainSeed;
	CaptureCentipedeCallback(E_CENTIPEDE_HEAD, 1);
	PrintChain('follow', chainSeed, '0');
	SetupCentipede(3, true);
	RandSeed := reverseSeed;
	CaptureCentipedeCallback(E_CENTIPEDE_HEAD, 1);
	PrintChain('reverse', reverseSeed, '0 0 0');
	SetupCentipede(3, true);
	Board.Tiles[10][9].Element := E_EMPTY;
	Board.Tiles[10][9].Color := $70;
	RandSeed := reverseSeed;
	CaptureCentipedeCallback(E_CENTIPEDE_HEAD, 1);
	PrintChain('perpendicular-first-open', reverseSeed, '0 0 0');
	SetupCentipede(3, true);
	Board.Tiles[10][11].Element := E_EMPTY;
	Board.Tiles[10][11].Color := $70;
	RandSeed := reverseSeed;
	CaptureCentipedeCallback(E_CENTIPEDE_HEAD, 1);
	PrintChain('perpendicular-second-open', reverseSeed, '0 0 0');
	SetupCentipede(1, true);
	Board.Tiles[9][10].Element := E_EMPTY;
	Board.Tiles[9][10].Color := $70;
	RandSeed := reverseSeed;
	CaptureCentipedeCallback(E_CENTIPEDE_HEAD, 1);
	PrintChain('perpendicular-prior-open', reverseSeed, '0 0 0');
	SetupCentipede(1, false);
	RandSeed := 0;
	Board.Stats[1].Leader := -1;
	Board.Stats[1].Follower := -1;
	Board.Tiles[10][10].Element := E_CENTIPEDE_SEGMENT;
	Board.Tiles[10][10].Color := ElementDefs[E_CENTIPEDE_SEGMENT].Color;
	CaptureCentipedeCallback(E_CENTIPEDE_SEGMENT, 1);
	PrintChain('segment-pending', RandSeed, '');
	CaptureCentipedeCallback(E_CENTIPEDE_SEGMENT, 1);
	PrintChain('segment-head', RandSeed, '');
	SetupCentipede(1, false);
	Board.Stats[1].Leader := 0;
	Board.Stats[1].Follower := -1;
	Board.Tiles[10][10].Element := E_CENTIPEDE_SEGMENT;
	Board.Tiles[10][10].Color := ElementDefs[E_CENTIPEDE_SEGMENT].Color;
	CaptureCentipedeCallback(E_CENTIPEDE_SEGMENT, 1);
	PrintChain('segment-linked', RandSeed, '');
	SetupCentipede(3, false);
	Board.Stats[2].Follower := -1;
	Board.Stats[3].Leader := -1;
	RandSeed := chainSeed;
	CaptureCentipedeCallback(E_CENTIPEDE_HEAD, 1);
	PrintChain('detached-first-neighbor', chainSeed, '0');
	SetupCentipede(3, false);
	Board.Stats[2].Follower := -1;
	Board.Stats[3].Leader := -1;
	Board.Stats[3].X := 9;
	Board.Stats[3].Y := 9;
	Board.Tiles[8][10].Element := E_EMPTY;
	Board.Tiles[8][10].Color := $70;
	Board.Tiles[9][9].Element := E_CENTIPEDE_SEGMENT;
	Board.Tiles[9][9].Color := ElementDefs[E_CENTIPEDE_SEGMENT].Color;
	RandSeed := chainSeed;
	CaptureCentipedeCallback(E_CENTIPEDE_HEAD, 1);
	PrintChain('detached-second-neighbor', chainSeed, '0');
	SetupCentipede(3, false);
	Board.Stats[2].Follower := -1;
	Board.Stats[3].Leader := -1;
	Board.Stats[3].X := 9;
	Board.Stats[3].Y := 11;
	Board.Tiles[8][10].Element := E_EMPTY;
	Board.Tiles[8][10].Color := $70;
	Board.Tiles[9][11].Element := E_CENTIPEDE_SEGMENT;
	Board.Tiles[9][11].Color := ElementDefs[E_CENTIPEDE_SEGMENT].Color;
	RandSeed := chainSeed;
	CaptureCentipedeCallback(E_CENTIPEDE_HEAD, 1);
	PrintChain('detached-third-neighbor', chainSeed, '0');
	Close(output);
end.
