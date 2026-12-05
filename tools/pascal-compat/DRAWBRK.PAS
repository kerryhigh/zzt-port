program DrawSurroundingsBreakableProbe;
uses Crt, Video, GameVars, Elements, Game, Sounds;

const
	CellEventCapacity = 512;

type
	TCellEvent = record
		X, Y, Color, Character: integer;
	end;

var
	output, cellOutput: text;
	cellWriteEvents: array[1 .. CellEventCapacity] of TCellEvent;
	cellWriteCount: integer;
	cellWriteOverflow: boolean;
	cellCaptureEnabled: boolean;
	i, iy: integer;
	initialSeed: longint;
	previewDraw: integer;

{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
var
	charIndex, cellX: integer;
begin
	if not cellCaptureEnabled then Exit;
	for charIndex := 1 to Length(text) do begin
		cellX := x + charIndex - 1;
		if (cellX >= 0) and (cellX < 60) and (y < 25) then begin
			if cellWriteCount < CellEventCapacity then begin
				cellWriteCount := cellWriteCount + 1;
				cellWriteEvents[cellWriteCount].X := cellX;
				cellWriteEvents[cellWriteCount].Y := y;
				cellWriteEvents[cellWriteCount].Color := color;
				cellWriteEvents[cellWriteCount].Character := Ord(text[charIndex]);
			end else
				cellWriteOverflow := true;
		end;
	end;
end;
{$F-}

procedure SetupBoard;
begin
	BoardCreate;
	for i := 1 to BOARD_WIDTH do begin
		for iy := 1 to BOARD_HEIGHT do begin
			Board.Tiles[i][iy].Element := E_SOLID;
			Board.Tiles[i][iy].Color := $17;
		end;
	end;
	Board.Tiles[31][13].Color := $5A;
	Board.StatCount := 0;
	Board.Stats[0].X := 30;
	Board.Stats[0].Y := 12;
	Board.Stats[0].Cycle := 1;
	Board.Stats[0].StepX := -2;
	Board.Stats[0].StepY := 3;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $70;
	Board.Tiles[30][12].Element := E_PLAYER;
	Board.Tiles[30][12].Color := ElementDefs[E_PLAYER].Color;
	Board.Tiles[31][12].Element := E_BREAKABLE;
	Board.Tiles[31][12].Color := $44;
	CurrentStatTicked := 0;
	World.Info.Health := 0;
	RandSeed := 7;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundBuffer := '';
	SoundBufferPos := 0;
	SoundIsPlaying := false;
end;

begin
	New(IoTmpBuf);
	VideoWriteText := CaptureWrite;
	cellCaptureEnabled := false;
	TickSpeed := 4;
	WorldCreate;
	{ Freeze the physical timer driver so the logical sound state is stable. }
	SoundUninstall;
	SetupBoard;
	initialSeed := RandSeed;
	previewDraw := Random(7);
	RandSeed := initialSeed;
	Assign(output, 'DRAWBRK.OUT');
	Rewrite(output);
	Assign(cellOutput, 'DRWBCEL.OUT');
	Rewrite(cellOutput);
	cellWriteCount := 0;
	cellWriteOverflow := false;
	cellCaptureEnabled := true;
	DrawPlayerSurroundings(30, 12, 1);
	cellCaptureEnabled := false;

	Write(output, 'break 7 ', previewDraw, ' ', (RandSeed and $FFFF), ' ', ((RandSeed shr 16) and $FFFF),
		' ', Board.StatCount, ' ', CurrentStatTicked, ' ', World.Info.Health,
		' ', Board.Stats[0].X, ' ', Board.Stats[0].Y, ' ', Board.Stats[0].Cycle,
		' ', Board.Stats[0].StepX, ' ', Board.Stats[0].StepY,
		' ', Board.Stats[0].Under.Element, ' ', Board.Stats[0].Under.Color,
		' ', Board.Tiles[31][12].Element, ' ', Board.Tiles[31][12].Color,
		' ', Board.Tiles[32][12].Element, ' ', Board.Tiles[32][12].Color,
		' ', SoundCurrentPriority, ' ', Ord(SoundIsPlaying), ' ', SoundBufferPos - 1,
		' ', Length(SoundBuffer));
	for i := 1 to 8 do begin
		if i <= Length(SoundBuffer) then
			Write(output, ' ', Ord(SoundBuffer[i]))
		else
			Write(output, ' -1');
	end;
	WriteLn(output);

	Write(cellOutput, 'break ', cellWriteCount, ' ', Ord(cellWriteOverflow));
	for i := 1 to cellWriteCount do
		with cellWriteEvents[i] do
			Write(cellOutput, ' ', X, ' ', Y, ' ', Color, ' ', Character);
	WriteLn(cellOutput);
	Close(output);
	Close(cellOutput);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
