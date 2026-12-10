program ElementDrawProbe;
uses Crt, Video, GameVars, Elements, Game, Input, Sounds;
var
	output: text;
	phase, direction: integer;
	initialCharacter: integer;
	phaseLabel: string;
	ch: byte;
	writeCount, lastWriteX, lastWriteY, lastWriteColor, lastWriteChar: integer;
	capturePlayerWrites: boolean;
	playerWriteValues: array[1..4, 1..4] of integer;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
	writeCount := writeCount + 1;
	lastWriteX := x;
	lastWriteY := y;
	lastWriteColor := color;
	if Length(text) > 0 then
		lastWriteChar := Ord(text[1])
	else
		lastWriteChar := -1;
	if capturePlayerWrites and (writeCount <= 4) then begin
		playerWriteValues[writeCount, 1] := x;
		playerWriteValues[writeCount, 2] := y;
		playerWriteValues[writeCount, 3] := color;
		playerWriteValues[writeCount, 4] := lastWriteChar;
	end;
end;
{$F-}

procedure SetupDraw(element: integer; color: byte; stepX, stepY, cycle: integer);
var
	i: integer;
begin
	BoardCreate;
	for i := 1 to MAX_STAT + 1 do begin
		FillChar(Board.Stats[i], SizeOf(Board.Stats[i]), 0);
		Board.Stats[i].Follower := -1;
		Board.Stats[i].Leader := -1;
	end;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].StepX := stepX;
	Board.Stats[1].StepY := stepY;
	Board.Stats[1].Cycle := cycle;
	Board.Tiles[10][10].Element := element;
	Board.Tiles[10][10].Color := color;
end;

procedure CapturePlayerTick(labelText: string; energizerTicks, tick, initialCharacter, initialColor: integer);
var
	i: integer;
begin
	BoardCreate;
	Board.StatCount := 0;
	Board.Stats[0].X := 10;
	Board.Stats[0].Y := 10;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $70;
	Board.Tiles[10][10].Element := E_PLAYER;
	Board.Tiles[10][10].Color := initialColor;
	ElementDefs[E_PLAYER].Character := Chr(initialCharacter);
	World.Info.Health := 100;
	World.Info.Ammo := 0;
	World.Info.Torches := 0;
	World.Info.TorchTicks := 0;
	World.Info.EnergizerTicks := energizerTicks;
	Board.Info.TimeLimitSec := 0;
	CurrentTick := tick;
	TickSpeed := 4;
	TickTimeDuration := 4;
	InputDeltaX := 0;
	InputDeltaY := 0;
	InputShiftPressed := false;
	InputShiftAccepted := false;
	InputKeyPressed := #0;
	PlayerDirX := 0;
	PlayerDirY := 0;
	GamePaused := false;
	GamePlayExitRequested := false;
	writeCount := 0;
	capturePlayerWrites := true;
	ElementDefs[E_PLAYER].TickProc(0);
	capturePlayerWrites := false;
	Write(output, 'player ', labelText, ' ', Ord(ElementDefs[E_PLAYER].Character),
		' ', Board.Tiles[10][10].Color, ' ', World.Info.EnergizerTicks, ' ', writeCount);
	for i := 1 to writeCount do
		Write(output, ' ', playerWriteValues[i, 1], ' ', playerWriteValues[i, 2],
			' ', playerWriteValues[i, 3], ' ', playerWriteValues[i, 4]);
	WriteLn(output);
end;

procedure CapturePlayerSoundTick(labelText: string; torchTicks, energizerTicks: integer);
var
	i: integer;
begin
	BoardCreate;
	Board.StatCount := 0;
	Board.Stats[0].X := 10;
	Board.Stats[0].Y := 10;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $70;
	Board.Tiles[10][10].Element := E_PLAYER;
	Board.Tiles[10][10].Color := $1F;
	ElementDefs[E_PLAYER].Character := #2;
	World.Info.Health := 100;
	World.Info.Ammo := 0;
	World.Info.Torches := 0;
	World.Info.TorchTicks := torchTicks;
	World.Info.EnergizerTicks := energizerTicks;
	Board.Info.TimeLimitSec := 0;
	CurrentTick := 0;
	TickSpeed := 4;
	TickTimeDuration := 4;
	InputDeltaX := 0;
	InputDeltaY := 0;
	InputShiftPressed := false;
	InputShiftAccepted := false;
	InputKeyPressed := #0;
	PlayerDirX := 0;
	PlayerDirY := 0;
	GamePaused := false;
	GamePlayExitRequested := false;
	SoundEnabled := true;
	SoundBlockQueueing := false;
	SoundClearQueue;
	SoundCurrentPriority := -1;
	SoundBufferPos := 1;
	SoundDurationMultiplier := 1;
	SoundDurationCounter := 1;
	ElementDefs[E_PLAYER].TickProc(0);
	Write(output, 'player-sound ', labelText,
		' ', World.Info.TorchTicks, ' ', World.Info.EnergizerTicks,
		' ', Ord(SoundEnabled), ' ', Ord(SoundBlockQueueing),
		' ', SoundCurrentPriority, ' ', Ord(SoundIsPlaying),
		' ', SoundBufferPos, ' ', SoundDurationMultiplier,
		' ', SoundDurationCounter, ' ', Length(SoundBuffer));
	for i := 1 to 14 do
		if i <= Length(SoundBuffer) then
			Write(output, ' ', Ord(SoundBuffer[i]))
		else
			Write(output, ' 0');
	WriteLn(output);
end;

procedure CapturePlayerCountdownSoundTick(labelText: string; timerTickValue, boardTimeSec, timeLimitSec: integer);
var
	i: integer;
begin
	BoardCreate;
	Board.StatCount := 0;
	Board.Stats[0].X := 10;
	Board.Stats[0].Y := 10;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $70;
	Board.Tiles[10][10].Element := E_PLAYER;
	Board.Tiles[10][10].Color := $1F;
	ElementDefs[E_PLAYER].Character := #2;
	World.Info.Health := 100;
	World.Info.Ammo := 0;
	World.Info.Torches := 0;
	World.Info.TorchTicks := 0;
	World.Info.EnergizerTicks := 0;
	Board.Info.TimeLimitSec := timeLimitSec;
	World.Info.BoardTimeSec := boardTimeSec;
	World.Info.BoardTimeHsec := 0;
	TimerTicks := timerTickValue;
	SoundTimeCheckCounter := 0;
	UseSystemTimeForElapsed := false;
	CurrentTick := 0;
	TickSpeed := 4;
	TickTimeDuration := 4;
	InputDeltaX := 0;
	InputDeltaY := 0;
	InputShiftPressed := false;
	InputShiftAccepted := false;
	InputKeyPressed := #0;
	PlayerDirX := 0;
	PlayerDirY := 0;
	GamePaused := false;
	GamePlayExitRequested := false;
	SoundEnabled := true;
	SoundBlockQueueing := false;
	SoundClearQueue;
	SoundCurrentPriority := -1;
	SoundBufferPos := 1;
	SoundDurationMultiplier := 1;
	SoundDurationCounter := 1;
	ElementDefs[E_PLAYER].TickProc(0);
	Write(output, 'player-countdown-sound ', labelText,
		' ', TimerTicks, ' ', World.Info.BoardTimeSec, ' ', World.Info.BoardTimeHsec,
		' ', Board.Info.TimeLimitSec, ' ', World.Info.Health,
		' ', Ord(SoundEnabled), ' ', Ord(SoundBlockQueueing),
		' ', SoundCurrentPriority, ' ', Ord(SoundIsPlaying),
		' ', SoundBufferPos, ' ', SoundDurationMultiplier,
		' ', SoundDurationCounter, ' ', Length(SoundBuffer));
	for i := 1 to 14 do
		if i <= Length(SoundBuffer) then
			Write(output, ' ', Ord(SoundBuffer[i]))
		else
			Write(output, ' 0');
	WriteLn(output);
end;

procedure CaptureStar(labelText: string; startColor: byte);
var
	localPhase: integer;
begin
	SetupDraw(E_STAR, startColor, 0, 0, 1);
	for localPhase := 0 to 3 do begin
		CurrentTick := localPhase;
		ch := 0;
		ElementDefs[E_STAR].DrawProc(10, 10, ch);
		WriteLn(output, 'star-', labelText, ' ', localPhase, ' ', Ord(ch),
			' ', Board.Tiles[10][10].Color);
	end;
end;

procedure CaptureTransporterTick(direction, phase: integer);
var
	stepX, stepY: integer;
begin
	case direction of
		0: begin stepX := 0; stepY := -1; end;
		1: begin stepX := 0; stepY := 1; end;
		2: begin stepX := -1; stepY := 0; end;
	else begin stepX := 1; stepY := 0; end;
	end;
	SetupDraw(E_TRANSPORTER, $0F, stepX, stepY, 2);
	CurrentTick := phase * 2;
	writeCount := 0;
	lastWriteX := -1;
	lastWriteY := -1;
	lastWriteColor := -1;
	lastWriteChar := -1;
	ElementDefs[E_TRANSPORTER].TickProc(1);
	WriteLn(output, 'transporter-tick ', direction, ' ', phase, ' ', writeCount,
		' ', lastWriteX, ' ', lastWriteY, ' ', lastWriteColor, ' ', lastWriteChar);
end;

procedure CapturePusher(direction: integer);
var
	stepX, stepY: integer;
begin
	case direction of
		0: begin stepX := 1; stepY := 0; end;
		1: begin stepX := -1; stepY := 0; end;
		2: begin stepX := 0; stepY := -1; end;
	else begin stepX := 0; stepY := 1; end;
	end;
	SetupDraw(E_PUSHER, $0F, stepX, stepY, 1);
	ch := 0;
	ElementDefs[E_PUSHER].DrawProc(10, 10, ch);
	WriteLn(output, 'pusher ', direction, ' ', Ord(ch));
end;

procedure CaptureDuplicator(p1: integer);
begin
	SetupDraw(E_DUPLICATOR, $0F, 0, 0, 1);
	Board.Stats[1].P1 := p1;
	ch := 0;
	ElementDefs[E_DUPLICATOR].DrawProc(10, 10, ch);
	WriteLn(output, 'duplicator ', p1, ' ', Ord(ch));
end;

procedure CaptureObject(p1: integer);
begin
	SetupDraw(E_OBJECT, $0F, 0, 0, 1);
	Board.Stats[1].P1 := p1;
	ch := 0;
	ElementDefs[E_OBJECT].DrawProc(10, 10, ch);
	WriteLn(output, 'object ', p1, ' ', Ord(ch));
end;

procedure CaptureLine(mask: integer);
var
	i: integer;
begin
	SetupDraw(E_LINE, $0F, 0, 0, 1);
	for i := 0 to 3 do
		if (mask and (1 shl i)) <> 0 then begin
			if (i mod 2) = 0 then
				Board.Tiles[10 + NeighborDeltaX[i]][10 + NeighborDeltaY[i]].Element := E_LINE
			else
				Board.Tiles[10 + NeighborDeltaX[i]][10 + NeighborDeltaY[i]].Element := E_BOARD_EDGE;
		end;
	ch := 0;
	ElementDefs[E_LINE].DrawProc(10, 10, ch);
	WriteLn(output, 'line ', mask, ' ', Ord(ch));
end;

procedure CaptureBomb(p1: integer);
begin
	SetupDraw(E_BOMB, $0F, 0, 0, 1);
	Board.Stats[1].P1 := p1;
	ch := 0;
	ElementDefs[E_BOMB].DrawProc(10, 10, ch);
	WriteLn(output, 'bomb ', p1, ' ', Board.Stats[1].P1, ' ', Ord(ch));
end;

procedure CaptureSpinningGun(tick: integer);
begin
	SetupDraw(E_SPINNING_GUN, $0F, 0, 0, 1);
	CurrentTick := tick;
	ch := 0;
	ElementDefs[E_SPINNING_GUN].DrawProc(10, 10, ch);
	WriteLn(output, 'spinning ', tick, ' ', Ord(ch));
end;

procedure CaptureBlinkWall;
begin
	SetupDraw(E_BLINK_WALL, $0F, 0, 0, 1);
	ch := 0;
	ElementDefs[E_BLINK_WALL].DrawProc(10, 10, ch);
	WriteLn(output, 'blink-wall ', Ord(ch));
end;

procedure CaptureConveyorCW(tick: integer);
begin
	SetupDraw(E_CONVEYOR_CW, $0F, 0, 0, 1);
	CurrentTick := tick;
	ch := 0;
	ElementDefs[E_CONVEYOR_CW].DrawProc(10, 10, ch);
	WriteLn(output, 'conveyor-cw ', tick, ' ', Ord(ch));
end;

procedure CaptureConveyorCCW(tick: integer);
begin
	SetupDraw(E_CONVEYOR_CCW, $0F, 0, 0, 1);
	CurrentTick := tick;
	ch := 0;
	ElementDefs[E_CONVEYOR_CCW].DrawProc(10, 10, ch);
	WriteLn(output, 'conveyor-ccw ', tick, ' ', Ord(ch));
end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	capturePlayerWrites := false;
	TickSpeed := 4;
	WorldCreate;
	Assign(output, 'DRAWPRB.OUT');
	Rewrite(output);
	{ Restore the prior DOS timer vector so sound queues remain stable during capture. }
	SoundUninstall;

	CaptureStar('15', $0F);
	CaptureStar('14', $0E);

	SetupDraw(E_STAR, $FF, 0, 0, 1);
	CurrentTick := 0;
	ch := 0;
	ElementDefs[E_STAR].DrawProc(10, 10, ch);
	WriteLn(output, 'star-255 0 ', Ord(ch), ' ', Board.Tiles[10][10].Color);

	for direction := 0 to 3 do begin
		case direction of
			0: SetupDraw(E_TRANSPORTER, $0F, 0, -1, 2);
			1: SetupDraw(E_TRANSPORTER, $0F, 0, 1, 2);
			2: SetupDraw(E_TRANSPORTER, $0F, -1, 0, 2);
		else SetupDraw(E_TRANSPORTER, $0F, 1, 0, 2);
		end;
		for phase := 0 to 3 do begin
			CurrentTick := phase * 2;
			ch := 0;
			ElementDefs[E_TRANSPORTER].DrawProc(10, 10, ch);
			WriteLn(output, 'transporter ', direction, ' ', phase, ' ', Ord(ch));
		end;
	end;
	for direction := 0 to 3 do
		for phase := 0 to 3 do
			CaptureTransporterTick(direction, phase);

	for phase := 0 to 13 do begin
		phaseLabel := 'phase-00';
		phaseLabel[7] := Chr(Ord('0') + (phase div 10));
		phaseLabel[8] := Chr(Ord('0') + (phase mod 10));
		if (phase mod 2) = 0 then
			initialCharacter := 2
		else
			initialCharacter := 1;
		CapturePlayerTick(phaseLabel, 2, phase, initialCharacter, $1F);
	end;
	CapturePlayerTick('energized-expires', 1, 0, 2, $1F);
	CapturePlayerTick('normal-character-reset', 0, 3, 1, $1F);
	CapturePlayerTick('normal-color-reset', 0, 3, 2, $0F);
	CapturePlayerTick('normal-stable', 0, 3, 2, $1F);
	CapturePlayerSoundTick('torch-expiry', 1, 0);
	CapturePlayerSoundTick('energizer-warning', 0, 11);
	CapturePlayerCountdownSoundTick('countdown-before-due', 16, 9, 20);
	CapturePlayerCountdownSoundTick('countdown-warning', 17, 9, 20);
	for direction := 0 to 3 do
		CapturePusher(direction);
	for phase := 0 to 5 do
		CaptureDuplicator(phase);
	CaptureObject(0);
	CaptureObject(1);
	CaptureObject(65);
	CaptureObject(130);
	CaptureObject(255);
	CaptureObject(256);
	CaptureObject(-1);
	for phase := 0 to 15 do
		CaptureLine(phase);
	CaptureBomb(-1);
	CaptureBomb(0);
	CaptureBomb(1);
	CaptureBomb(2);
	CaptureBomb(8);
	CaptureBomb(207);
	CaptureBomb(208);
	CaptureBomb(255);
	CaptureBomb(256);
	for phase := 0 to 15 do
		CaptureSpinningGun(phase);
	CaptureBlinkWall;
	for phase := 0 to 23 do begin
		CaptureConveyorCW(phase);
		CaptureConveyorCCW(phase);
	end;

	Close(output);
end.
