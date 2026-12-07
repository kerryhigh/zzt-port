program EditorAppendBoardProbe;
uses Crt, Video, GameVars, Game, Editor;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	maxOutput: text;
	dataPtr: pointer;
	dataByte: byte;
	i: integer;

procedure WriteMaxBoardSnapshot(row: integer);
	begin
		WriteLn(maxOutput, row, ' ', World.BoardCount, ' ', World.Info.CurrentBoard, ' ',
			World.BoardLen[1], ' ', Ord(World.BoardData[1] <> nil), ' ',
			World.BoardLen[MAX_BOARD], ' ', Ord(World.BoardData[MAX_BOARD] <> nil), ' ',
			Length(Board.Name), ' ', Ord(Board.Name[1]), ' ', Ord(Board.Name[2]), ' ', Ord(Board.Name[3]), ' ',
			Board.StatCount, ' ', Board.Stats[0].X, ' ', Board.Stats[0].Y, ' ', Board.Stats[0].Cycle, ' ',
			Board.Tiles[30][12].Element, ' ', Board.Tiles[30][12].Color, ' ',
			Board.Tiles[1][1].Element, ' ', Board.Tiles[1][1].Color, ' ',
			Board.Info.MaxShots, ' ', Ord(Board.Info.IsDark), ' ',
			Ord(Board.Info.ReenterWhenZapped), ' ', Board.Info.TimeLimitSec, ' ',
			Board.Info.NeighborBoards[0], ' ', Board.Info.NeighborBoards[1], ' ',
			Board.Info.NeighborBoards[2], ' ', Board.Info.NeighborBoards[3], ' ',
			Length(Board.Info.Message), ' ', Board.Tiles[0][0].Element);
	end;
begin
	VideoWriteText := QuietWrite;
	FillChar(World.BoardData, SizeOf(World.BoardData), 0);
	FillChar(World.BoardLen, SizeOf(World.BoardLen), 0);
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	WorldCreate;
	EditorLoop;

	Assign(output, 'EDAPPEND.OUT');
	Rewrite(output);
	WriteLn(output,
		World.Info.CurrentBoard, ' ', World.BoardCount, ' ',
		World.Info.CurrentBoard, ' ', World.BoardLen[1], ' ',
		Ord(World.BoardData[1] <> nil), ' ', 0, ' ',
		Length(Board.Name), ' ',
		Ord(Board.Name[1]), ' ', Ord(Board.Name[2]), ' ', Ord(Board.Name[3]), ' ',
		Board.StatCount, ' ', Board.Stats[0].X, ' ', Board.Stats[0].Y, ' ',
		Board.Stats[0].Cycle, ' ',
		Board.Tiles[30][12].Element, ' ', Board.Tiles[30][12].Color, ' ',
		Board.Tiles[1][1].Element, ' ', Board.Tiles[1][1].Color, ' ',
		Board.Info.MaxShots, ' ', Ord(Board.Info.IsDark), ' ',
		Ord(Board.Info.ReenterWhenZapped), ' ', Board.Info.TimeLimitSec, ' ',
		Board.Info.NeighborBoards[0], ' ', Board.Info.NeighborBoards[1], ' ',
		Board.Info.NeighborBoards[2], ' ', Board.Info.NeighborBoards[3], ' ',
		Length(Board.Info.Message), ' ', Board.Tiles[0][0].Element);
	Close(output);

	{ Seed the existing short-string payload before BoardCreate assigns an
	  empty title. The Pascal assignment changes the length byte while leaving
	  the unused title tail intact; the subsequent append title changes only its
	  prefix. The complete save is compared against shared production output. }
	WorldUnload;
	FillChar(World.BoardData, SizeOf(World.BoardData), 0);
	FillChar(World.BoardLen, SizeOf(World.BoardLen), 0);
	WorldCreate;
	for i := 1 to 50 do
		Board.Name[i] := Chr($C7);
	Board.Name[0] := #50;
	EditorLoop;
	WorldSave('EDAPTASV', '.ZZT');

	{ Release the tail-seeded world before the existing zero-tail probe. }
	WorldUnload;
	FillChar(World.BoardData, SizeOf(World.BoardData), 0);
	FillChar(World.BoardLen, SizeOf(World.BoardLen), 0);
	FillChar(Board.Name, SizeOf(Board.Name), 0);
	WorldCreate;
	EditorLoop;

	{ At MAX_BOARD the original routine silently does nothing, including no
	  BoardClose. Compare stable board state before and after the direct call. }
	BoardCreate;
	Board.Name := 'NEW';
	World.BoardCount := MAX_BOARD;
	World.Info.CurrentBoard := 0;
	World.BoardLen[1] := 0;
	World.BoardData[1] := nil;
	World.BoardLen[MAX_BOARD] := 0;
	World.BoardData[MAX_BOARD] := nil;
	Assign(maxOutput, 'EDAPPMX.OUT');
	Rewrite(maxOutput);
	WriteMaxBoardSnapshot(0);
	EditorLoop;
	WriteMaxBoardSnapshot(1);
	Close(maxOutput);
	World.BoardCount := 1;
	World.Info.CurrentBoard := 1;

	{ Exercise the real Pascal BoardClose/WorldSave/BoardOpen save path. }
	WorldSave('EDAPPSAV', '.ZZT');

	{ Clean descriptor control after WorldSave has reopened the active board. }
	BoardClose;
	Assign(output, 'EDAPCLOS.OUT');
	Rewrite(output);
	Write(output, 'post ', World.Info.CurrentBoard, ' ', World.BoardCount, ' ',
		World.BoardLen[0], ' ', Ord(World.BoardData[0] <> nil), ' ',
		World.BoardLen[1], ' ', Ord(World.BoardData[1] <> nil), ' ',
		Ord(World.BoardData[0] = World.BoardData[1]));
	dataPtr := World.BoardData[1];
	for i := 1 to World.BoardLen[1] do begin
		Move(dataPtr^, dataByte, SizeOf(dataByte));
		Write(output, ' ', dataByte);
		dataPtr := Ptr(Seg(dataPtr^), Ofs(dataPtr^) + SizeOf(dataByte));
	end;
	WriteLn(output);
	Close(output);

end.
