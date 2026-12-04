program EditorAppendBoardOomProbe;
{$M 16384,1,20400}
uses Crt, Video, GameVars, Game, Editor;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	dataPtr: pointer;
	dataByte: byte;
	i: integer;
	heapReserve: pointer;
	reserveSize: word;
begin
	VideoWriteText := QuietWrite;
	FillChar(World.BoardData, SizeOf(World.BoardData), 0);
	FillChar(World.BoardLen, SizeOf(World.BoardLen), 0);
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	WorldCreate;
	Assign(output, 'OOMPRE.OUT');
	Rewrite(output);
	WriteLn(output, 'BEFORE ', MaxAvail);
	Close(output);
	if MaxAvail > 256 then begin
		reserveSize := MaxAvail - 256;
		GetMem(heapReserve, reserveSize);
	end;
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

	Assign(output, 'OOMPRE.OUT');
	Append(output);
	WriteLn(output, 'BEFORE SAVE ', MaxAvail);
	Close(output);

	{ BoardClose's original GetMem fails during the actual WorldSave path. }
	WorldSave('EDAPPSAV', '.ZZT');

	{ A successful return would be unexpected under this constrained heap. }
	Assign(output, 'OOMRET.OUT');
	Rewrite(output);
	WriteLn(output, 'UNEXPECTED RETURN');
	Close(output);
end.
