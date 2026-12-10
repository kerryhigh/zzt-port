program PausePlayerCellProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game, Input;
const
	MaxCellEvents = 256;
type
	TCellEvent = packed record
		X, Y, Color, Character: byte;
	end;
var
	output: text;
	events: array[1..MaxCellEvents] of TCellEvent;
	eventCount, charIndex, cellX: integer;
	eventOverflow, captureEnabled, stopAfterNewPlayerDraw: boolean;
	inputIndex: integer;
{$F+}
procedure CaptureVideoCell(x, y, color: byte; text: TVideoLine);
begin
	for charIndex := 1 to Length(text) do begin
		cellX := x + charIndex - 1;
		if captureEnabled and (y = 9) and ((cellX = 9) or (cellX = 10)) then begin
			if eventCount < MaxCellEvents then begin
				Inc(eventCount);
				events[eventCount].X := cellX;
				events[eventCount].Y := y;
				events[eventCount].Color := color;
				events[eventCount].Character := Ord(text[charIndex]);
			end else
				eventOverflow := true;
		end;
		if stopAfterNewPlayerDraw and (cellX = 10) and (y = 9)
			and (Board.Stats[0].X = 11) and (Board.Stats[0].Y = 10)
			and (Board.Tiles[11][10].Element = E_PLAYER)
			and GamePaused
			and (color = ElementDefs[E_PLAYER].Color)
			and (Ord(text[charIndex]) = Ord(ElementDefs[E_PLAYER].Character)) then
			GamePlayExitRequested := true;
	end;
end;
{$F-}

begin
	VideoWriteText := CaptureVideoCell;
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	WorldCreate;
	Board.Stats[0].X := 10;
	Board.Stats[0].Y := 10;
	Board.Stats[0].Cycle := 1;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $17;
	Board.Tiles[11][10].Element := E_EMPTY;
	Board.Tiles[11][10].Color := $46;
	World.Info.Health := 100;
	World.Info.Score := 0;
	Board.Info.TimeLimitSec := 0;
	TickSpeed := 0;
	TickTimeCounter := 0;
	TimerTicks := 0;
	SoundTimeCheckCounter := 0;
	UseSystemTimeForElapsed := false;
	SoundEnabled := false;
	SoundIsPlaying := false;
	SoundCurrentPriority := -1;
	SoundBlockQueueing := false;
	SoundBuffer := '';
	InputDeltaX := 0;
	InputDeltaY := 0;
	InputKeyPressed := #0;
	InputShiftPressed := false;
	InputShiftAccepted := false;
	GameStateElement := E_EMPTY;
	GamePaused := true;
	JustStarted := false;
	GamePlayExitRequested := false;
	InputProbeSetKeyBuffer('6');
	GameLoopProbeSeedPauseBlink := true;
	GameLoopProbeEnabled := true;
	GameLoopProbeStopAfter := 1;
	GameLoopProbeCycles := 0;
	GameLoopProbeCellCaptureEnabled := false;
	GameLoopProbeCellWriteCount := 0;
	GameLoopProbeCellWriteOverflow := false;
	Assign(output, 'INTEGPR.OUT');
	Rewrite(output);
	Close(output);
	eventCount := 0;
	eventOverflow := false;
	captureEnabled := true;
	stopAfterNewPlayerDraw := true;
	GamePlayLoop(false);
	stopAfterNewPlayerDraw := false;
	captureEnabled := false;
	GameLoopProbeEnabled := false;
	if GamePaused or (Board.Stats[0].X <> 11) or (Board.Stats[0].Y <> 10)
		or (Board.Tiles[10][10].Element <> E_EMPTY)
		or (Board.Tiles[11][10].Element <> E_PLAYER) then RunError(254);
	Assign(output, 'PAUSECE.OUT');
	Rewrite(output);
	WriteLn(output, eventCount, ' ', Ord(eventOverflow));
	for inputIndex := 1 to eventCount do
		with events[inputIndex] do
			WriteLn(output, X, ' ', Y, ' ', Color, ' ', Character);
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
