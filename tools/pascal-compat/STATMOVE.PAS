program StatMoveProbe;
uses Crt, Video, GameVars, Game;
const
	scriptData: char = 'X';
var
	output: text;
	x, moveDrawCount: integer;
	dataPtr: pointer;
	dataChar: char;
{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
begin
	MoveDrawCount := MoveDrawCount + 1;
end;
{$F-}
procedure WriteSnapshot(var output: text; snapshotId: integer);
begin
	with Board.Stats[1] do begin
		Write(output, ' ', snapshotId, ' ', X, ' ', Y, ' ', StepX, ' ', StepY,
			' ', Cycle, ' ', Follower, ' ', Leader, ' ', Under.Element, ' ', Under.Color,
			' ', DataPos, ' ', DataLen, ' ', Ord(Data <> nil));
		dataPtr := Data;
		Move(dataPtr^, dataChar, 1);
		Write(output, ' ', Ord(dataChar));
	end;
	for x := 10 to 13 do
		Write(output, ' ', Board.Tiles[x][10].Element, ' ', Board.Tiles[x][10].Color);
	Write(output, ' ', moveDrawCount);
end;
begin
	New(IoTmpBuf);
	VideoWriteText := CaptureWrite;
	WorldCreate;
	BoardCreate;
	FillChar(Board.Stats[1], SizeOf(TStat), 0);
	Board.StatCount := 1;
	with Board.Stats[1] do begin
		X := 10;
		Y := 10;
		StepX := -2;
		StepY := 3;
		Cycle := 7;
		Follower := 2;
		Leader := 3;
		Under.Element := E_EMPTY;
		Under.Color := $70;
		Data := @scriptData;
		DataPos := 1;
		DataLen := 1;
	end;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $2B;
	Board.Tiles[11][10].Element := E_EMPTY;
	Board.Tiles[11][10].Color := $34;
	Board.Tiles[12][10].Element := E_WATER;
	Board.Tiles[12][10].Color := $1F;
	Board.Tiles[13][10].Element := E_WATER;
	Board.Tiles[13][10].Color := $4E;
	CurrentStatTicked := 5;
	moveDrawCount := 0;
	Assign(output, 'STATMOVE.OUT');
	Rewrite(output);
	Write(output, 'move');
	MoveStat(1, 11, 10);
	WriteSnapshot(output, 1);
	MoveStat(1, 12, 10);
	WriteSnapshot(output, 2);
	MoveStat(1, 13, 10);
	WriteSnapshot(output, 3);
	WriteLn(output);
	Close(output);
end.
