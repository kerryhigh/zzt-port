program PlayerTorchModuloProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game, Input;
var
	output: text;
	writeCount: integer;
{$F+}
procedure CountWrite(x, y, color: byte; text: TVideoLine);
begin
	Inc(writeCount);
end;
{$F-}

procedure SetupPlayer(torchTicks: integer);
begin
	WorldCreate;
	Board.Tiles[30][12].Element := Board.Stats[0].Under.Element;
	Board.Tiles[30][12].Color := Board.Stats[0].Under.Color;
	Board.Stats[0].X := 10;
	Board.Stats[0].Y := 10;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $17;
	Board.Tiles[10][10].Element := E_PLAYER;
	Board.Tiles[10][10].Color := ElementDefs[E_PLAYER].Color;
	Board.StatCount := 0;
	GameStateElement := E_PLAYER;
	Board.Info.MaxShots := 2;
	Board.Info.TimeLimitSec := 0;
	Board.Info.IsDark := false;
	World.Info.Health := 100;
	World.Info.Ammo := 2;
	World.Info.Torches := 2;
	World.Info.EnergizerTicks := 0;
	World.Info.TorchTicks := torchTicks;
	CurrentTick := 0;
	CurrentStatTicked := 0;
	TickSpeed := 4;
	TickTimeDuration := 4;
	InputDeltaX := 0;
	InputDeltaY := 0;
	InputShiftPressed := false;
	InputShiftAccepted := false;
	InputKeyPressed := #0;
	PlayerDirX := 0;
	PlayerDirY := 0;
	ElementDefs[E_PLAYER].Character := #2;
	GamePaused := false;
	SoundEnabled := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBlockQueueing := false;
	SoundBuffer := '';
	writeCount := 0;
end;

procedure PrintState(labelText: string);
begin
	WriteLn(output, labelText,
		' player ', Board.Stats[0].X, ' ', Board.Stats[0].Y,
		' delta ', InputDeltaX, ' ', InputDeltaY,
		' dir ', PlayerDirX, ' ', PlayerDirY,
		' torch ', World.Info.TorchTicks, ' ', World.Info.Torches,
		' health ', World.Info.Health,
		' tile ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' paused ', Ord(GamePaused),
		' sidebar ', Ord(writeCount > 0),
		' sound ', SoundCurrentPriority, ' ', Length(SoundBuffer));
	Flush(output);
end;

begin
	VideoWriteText := CountWrite;
	New(IoTmpBuf);
	Assign(output, 'PLAYERTH.OUT');
	Rewrite(output);
	SetupPlayer(41);
	ElementDefs[E_PLAYER].TickProc(0);
	PrintState('torch-mod40-update');
	SetupPlayer(42);
	ElementDefs[E_PLAYER].TickProc(0);
	PrintState('torch-mod40-no-update');
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
