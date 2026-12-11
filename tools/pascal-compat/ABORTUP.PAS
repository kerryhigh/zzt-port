{$M 49152,163840,655360}
program UnpausedPlayerEndPlayReplay;
uses Crt, Video, GameVars, Elements, Sounds, Game, Input;

var
	output: text;
	x, y: integer;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}

begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	RandSeed := 0;
	WorldCreate;
	World.Info.unk1 := 0;
	if not WorldLoad('DEMO', '.ZZT', false) then RunError(254);
	ReturnBoardId := World.Info.CurrentBoard;
	BoardChange(ReturnBoardId);
	BoardEnter;
	{ Keep the real player callback and GamePlayLoop, but remove unrelated
	  autonomous stats so this prompt/timer continuation is a bounded replay. }
	Board.StatCount := 0;
	Board.Stats[0].Cycle := 1;
	GameStateElement := E_PLAYER;
	GamePaused := false;
	JustStarted := false;
	TickSpeed := 0;
	TickTimeCounter := 0;
	SoundTimeCheckCounter := 0;
	UseSystemTimeForElapsed := false;
	TimerTicks := 0;
	SoundEnabled := false;
	SoundIsPlaying := false;
	SoundCurrentPriority := -1;
	SoundBlockQueueing := false;
	SoundBuffer := '';
	SoundBufferPos := 1;
	SoundDurationCounter := 1;
	SoundDurationMultiplier := 1;
	World.Info.TorchTicks := 2;
	World.Info.EnergizerTicks := 0;
	InputDeltaX := 0;
	InputDeltaY := 0;
	InputKeyPressed := #0;
	InputShiftPressed := false;
	InputShiftAccepted := false;
	GamePlayExitRequested := false;
	InputProbeSetKeyBuffer('Q');
	InputProbeSetReadKeys('Y');
	GamePlayLoop(false);
	if not GamePlayExitRequested then RunError(255);
	if InputKeyPressed <> #0 then RunError(256);
	if InputProbeGetKeyBuffer <> '' then RunError(257);
	x := Board.Stats[0].X;
	y := Board.Stats[0].Y;
	Assign(output, 'ABORTUP.OUT');
	Rewrite(output);
	WriteLn(output,
		Ord(GamePlayExitRequested), ' ', Ord(GamePaused), ' ', Ord(InputKeyPressed), ' ',
		Length(InputProbeGetKeyBuffer), ' ', CurrentTick, ' ', CurrentStatTicked, ' ',
		TickTimeDuration, ' ', TickTimeCounter, ' ', World.Info.CurrentBoard, ' ',
		ReturnBoardId, ' ', World.Info.Health, ' ', World.Info.Ammo, ' ',
		Ord(World.Info.IsSave), ' ', Board.StatCount, ' ', x, ' ', y, ' ',
		Board.Tiles[x][y].Element, ' ', Board.Tiles[x][y].Color, ' ',
		Ord(SoundBlockQueueing), ' ', SoundBufferPos, ' ', Length(SoundBuffer), ' ',
		SoundCurrentPriority, ' ', World.Info.TorchTicks, ' ', World.Info.EnergizerTicks);
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
