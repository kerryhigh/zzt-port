program PlayerQuestionKeyDebugPromptProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game, Input;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	i: integer;

procedure SetupPlayer;
begin
	WorldCreate;
	Board.StatCount := 0;
	Board.Stats[0].X := 30;
	Board.Stats[0].Y := 12;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := 0;
	Board.Tiles[30][12].Element := E_PLAYER;
	Board.Tiles[30][12].Color := ElementDefs[E_PLAYER].Color;
	Board.Info.MaxShots := 2;
	Board.Info.TimeLimitSec := 0;
	Board.Info.IsDark := false;
	World.Info.Health := 100;
	World.Info.Ammo := 11;
	World.Info.Gems := 9;
	World.Info.Torches := 2;
	World.Info.TorchTicks := 2;
	World.Info.EnergizerTicks := 4;
	World.Info.BoardTimeSec := 123;
	World.Info.BoardTimeHsec := 45;
	for i := 1 to 7 do World.Info.Keys[i] := false;
	World.Info.Keys[1] := true;
	CurrentTick := 0;
	TickSpeed := 4;
	TickTimeDuration := 4;
	InputDeltaX := 0;
	InputDeltaY := 0;
	InputShiftPressed := false;
	InputShiftAccepted := false;
	InputKeyPressed := '?';
	PlayerDirX := 0;
	PlayerDirY := 0;
	GamePaused := false;
	DebugEnabled := false;
	SoundEnabled := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBlockQueueing := false;
	SoundBuffer := '';
	SoundBufferPos := 1;
end;

begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	SetupPlayer;
	Assign(output, 'PLAYERQ.OUT');
	Rewrite(output);
	GameDebugPromptSetProbeInput('HEALTH');
	ElementDefs[E_PLAYER].TickProc(0);
	Write(output, 'question-health',
		' ', World.Info.Health,
		' ', World.Info.Ammo,
		' ', World.Info.Gems,
		' ', World.Info.Torches,
		' ', World.Info.TorchTicks,
		' ', World.Info.EnergizerTicks,
		' ', World.Info.BoardTimeSec,
		' ', World.Info.BoardTimeHsec,
		' ', Ord(DebugEnabled),
		' ', Ord(Board.Info.IsDark),
		' ', World.Info.CurrentBoard,
		' ', Ord(World.Info.IsSave),
		' ', Board.StatCount,
		' ', Board.Stats[0].X,
		' ', Board.Stats[0].Y,
		' ', Ord(InputKeyPressed),
		' ', SoundCurrentPriority,
		' ', Ord(SoundEnabled),
		' ', Ord(SoundBlockQueueing),
		' ', Ord(SoundIsPlaying),
		' ', Length(SoundBuffer),
		' ', SoundBufferPos);
	for i := 1 to 2 do begin
		if i <= Length(SoundBuffer) then
			Write(output, ' ', Ord(SoundBuffer[i]))
		else
			Write(output, ' 0');
	end;
	WriteLn(output);
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
