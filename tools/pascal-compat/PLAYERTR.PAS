program PlayerTransporterTickProbe;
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
	Board.Tiles[30][12].Element := Board.Stats[0].Under.Element;
	Board.Tiles[30][12].Color := Board.Stats[0].Under.Color;
	Board.Stats[0].X := 10;
	Board.Stats[0].Y := 10;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $17;
	Board.Tiles[10][10].Element := E_PLAYER;
	Board.Tiles[10][10].Color := ElementDefs[E_PLAYER].Color;
	Board.StatCount := 0;
	Board.Tiles[11][10].Element := E_EMPTY;
	Board.Tiles[11][10].Color := 0;
	Board.Tiles[12][10].Element := E_EMPTY;
	Board.Tiles[12][10].Color := 0;
	Board.Tiles[13][10].Element := E_EMPTY;
	Board.Tiles[13][10].Color := 0;
	Board.Tiles[14][10].Element := E_EMPTY;
	Board.Tiles[14][10].Color := 0;
	Board.Tiles[15][10].Element := E_EMPTY;
	Board.Tiles[15][10].Color := 0;
	AddStat(11, 10, E_TRANSPORTER, $2A, 1, StatTemplateDefault);
	Board.Stats[1].StepX := 1;
	Board.Stats[1].StepY := 0;
	AddStat(12, 10, E_TRANSPORTER, $2A, 1, StatTemplateDefault);
	Board.Stats[2].StepX := -1;
	Board.Stats[2].StepY := 0;
	Board.Info.MaxShots := 2;
	Board.Info.TimeLimitSec := 0;
	World.Info.Health := 100;
	World.Info.Ammo := 2;
	World.Info.EnergizerTicks := 0;
	World.Info.TorchTicks := 0;
	CurrentTick := 0;
	TickSpeed := 4;
	TickTimeDuration := 4;
	InputDeltaX := 1;
	InputDeltaY := 0;
	InputShiftPressed := false;
	InputShiftAccepted := false;
	InputKeyPressed := #0;
	PlayerDirX := 0;
	PlayerDirY := 0;
	SoundEnabled := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBlockQueueing := false;
	SoundBuffer := '';
end;

procedure PrintState;
begin
	Write(output, 'move-transporter player ', Board.Stats[0].X, ' ', Board.Stats[0].Y,
		' delta ', InputDeltaX, ' ', InputDeltaY,
		' dir ', PlayerDirX, ' ', PlayerDirY,
		' stats ', Board.StatCount);
	for i := 10 to 15 do
		Write(output, ' t', i - 10, ' ', Board.Tiles[i][10].Element, ' ', Board.Tiles[i][10].Color);
	WriteLn(output, ' under ', Board.Stats[0].Under.Element, ' ', Board.Stats[0].Under.Color,
		' sound ', SoundCurrentPriority, ' ', Length(SoundBuffer));
	Flush(output);
end;

begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	Assign(output, 'PLAYERTR.OUT');
	Rewrite(output);
	SetupPlayer;
	ElementDefs[E_PLAYER].TickProc(0);
	PrintState;
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
