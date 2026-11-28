program TimedBoardPlayerTickProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game, Input;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;

procedure SetupPlayer(timeLimit, health, timeSec, timeHsec: integer);
begin
	WorldCreate;
	BoardCreate;
	Board.Tiles[30][12].Element := Board.Stats[0].Under.Element;
	Board.Tiles[30][12].Color := Board.Stats[0].Under.Color;
	Board.Stats[0].X := 10;
	Board.Stats[0].Y := 10;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := 0;
	Board.Tiles[10][10].Element := E_PLAYER;
	Board.Tiles[10][10].Color := ElementDefs[E_PLAYER].Color;
	Board.Info.TimeLimitSec := timeLimit;
	Board.Info.ReenterWhenZapped := false;
	World.Info.Health := health;
	World.Info.BoardTimeSec := timeSec;
	World.Info.BoardTimeHsec := timeHsec;
	World.Info.TorchTicks := 0;
	World.Info.EnergizerTicks := 0;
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
	SoundEnabled := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBlockQueueing := false;
	SoundBuffer := '';
	SoundTimeCheckCounter := 0;
	UseSystemTimeForElapsed := true;
	SoundProbeSetTime(0, 0, timeHsec div 100, timeHsec mod 100);
end;

procedure RunAt(labelText: string; hSecs: integer);
var
	i: integer;
	timerP2: integer;
begin
	SoundProbeSetTime(0, 0, hSecs div 100, hSecs mod 100);
	ElementDefs[E_PLAYER].TickProc(0);
	timerP2 := 0;
	if Board.StatCount > 0 then
		timerP2 := Board.Stats[1].P2;
	Write(output, labelText,
		' ', World.Info.BoardTimeSec,
		' ', World.Info.BoardTimeHsec,
		' ', World.Info.Health,
		' ', Board.Stats[0].X,
		' ', Board.Stats[0].Y,
		' ', Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Element,
		' ', Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Color,
		' ', Board.StatCount,
		' ', timerP2,
		' "', Board.Info.Message, '"',
		' ', SoundCurrentPriority,
		' ', Ord(SoundIsPlaying),
		' ', Length(SoundBuffer));
	for i := 1 to Length(SoundBuffer) do
		Write(output, ' ', Ord(SoundBuffer[i]));
	Write(output, ' ', TickTimeDuration, ' ', Ord(SoundBlockQueueing));
	WriteLn(output);
	Flush(output);
end;

begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	Assign(output, 'TIMLIM.OUT');
	Rewrite(output);

	SetupPlayer(11, 100, 0, 0);
	RunAt('below-99', 99);
	RunAt('warn-at-100', 100);
	RunAt('below-next-199', 199);
	RunAt('advance-at-200', 200);
	RunAt('advance-at-300', 300);
	RunAt('advance-at-400', 400);
	RunAt('advance-at-500', 500);
	RunAt('advance-at-600', 600);
	RunAt('advance-at-700', 700);
	RunAt('advance-at-800', 800);
	RunAt('advance-at-900', 900);
	RunAt('advance-at-1000', 1000);
	RunAt('exact-limit-1100', 1100);
	RunAt('over-limit-1200', 1200);

	SetupPlayer(0, 100, 0, 0);
	RunAt('disabled-limit', 100);

	SetupPlayer(11, 0, 0, 0);
	RunAt('already-dead', 100);

	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
