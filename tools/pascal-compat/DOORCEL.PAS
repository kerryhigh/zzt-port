program DoorCellProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game;
const
	MAX_DOOR_CELL_WRITES = 4;
var
	doorCellOutput: text;
	captureDoorCellWrites: boolean;
	doorCellCase: integer;
	doorCellWriteCount: integer;
	doorCellWriteOverflow: boolean;
	doorCellWriteValues: array[1..MAX_DOOR_CELL_WRITES, 1..5] of integer;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
	{ BoardDrawTile(10, 10) emits the controlled cell at screen coordinate (9, 9). }
	if captureDoorCellWrites and (x = 9) and (y = 9) then begin
		doorCellWriteCount := doorCellWriteCount + 1;
		if doorCellWriteCount <= MAX_DOOR_CELL_WRITES then begin
			doorCellWriteValues[doorCellWriteCount, 1] := x;
			doorCellWriteValues[doorCellWriteCount, 2] := y;
			doorCellWriteValues[doorCellWriteCount, 3] := color;
			doorCellWriteValues[doorCellWriteCount, 4] := Length(text);
			if Length(text) > 0 then
				doorCellWriteValues[doorCellWriteCount, 5] := Ord(text[1])
			else
				doorCellWriteValues[doorCellWriteCount, 5] := -1;
		end else
			doorCellWriteOverflow := true;
	end;
end;
{$F-}
var
	key, wrongKey, deltaX, deltaY: integer;

procedure BeginDoorCellCapture;
begin
	Inc(doorCellCase);
	doorCellWriteCount := 0;
	doorCellWriteOverflow := false;
	captureDoorCellWrites := true;
end;

procedure FinishDoorCellCapture;
var
	i: integer;
begin
	captureDoorCellWrites := false;
	Write(doorCellOutput, doorCellCase, ' ', doorCellWriteCount, ' ', Ord(doorCellWriteOverflow));
	for i := 1 to doorCellWriteCount do
		if i <= MAX_DOOR_CELL_WRITES then
			Write(doorCellOutput, ' ', doorCellWriteValues[i, 1], ' ', doorCellWriteValues[i, 2],
				' ', doorCellWriteValues[i, 3], ' ', doorCellWriteValues[i, 4], ' ', doorCellWriteValues[i, 5]);
	WriteLn(doorCellOutput);
	Flush(doorCellOutput);
end;

procedure ResetDoorSound;
begin
	SoundEnabled := false;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';
end;

procedure RunBlackCase(gems, expectedElement: integer);
begin
	WorldCreate;
	World.Info.Gems := gems;
	Board.Tiles[10][10].Element := E_DOOR;
	Board.Tiles[10][10].Color := $00;
	deltaX := 0;
	deltaY := 0;
	ResetDoorSound;
	BeginDoorCellCapture;
	ElementDefs[E_DOOR].TouchProc(10, 10, 0, deltaX, deltaY);
	FinishDoorCellCapture;
	if Board.Tiles[10][10].Element <> expectedElement then Halt(1);
end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	TickTimeDuration := 4;
	Assign(doorCellOutput, 'DOORCE.OUT');
	Rewrite(doorCellOutput);
	doorCellCase := 0;
	captureDoorCellWrites := false;

	RunBlackCase(1, E_DOOR);
	RunBlackCase(257, E_EMPTY);
	RunBlackCase(513, E_EMPTY);

	for key := 1 to 7 do begin
		wrongKey := (key mod 7) + 1;
		WorldCreate;
		World.Info.Gems := 1;
		World.Info.Keys[wrongKey] := true;
		Board.Tiles[10][10].Element := E_DOOR;
		Board.Tiles[10][10].Color := key * 16;
		deltaX := 0;
		deltaY := 0;
		ResetDoorSound;
		BeginDoorCellCapture;
		ElementDefs[E_DOOR].TouchProc(10, 10, 0, deltaX, deltaY);
		FinishDoorCellCapture;
		if Board.Tiles[10][10].Element <> E_DOOR then Halt(2);
		if not World.Info.Keys[wrongKey] then Halt(3);

		World.Info.Keys[key] := true;
		ResetDoorSound;
		BeginDoorCellCapture;
		ElementDefs[E_DOOR].TouchProc(10, 10, 0, deltaX, deltaY);
		FinishDoorCellCapture;
		if Board.Tiles[10][10].Element <> E_EMPTY then Halt(4);
		if World.Info.Keys[key] then Halt(5);
		if not World.Info.Keys[wrongKey] then Halt(6);
		if World.Info.Gems <> 1 then Halt(7);
	end;

	Close(doorCellOutput);
end.
