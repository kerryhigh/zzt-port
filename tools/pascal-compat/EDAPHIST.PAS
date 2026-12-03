program EditorAppendHistoryProbe;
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
begin
	VideoWriteText := QuietWrite;
	FillChar(World.BoardData, SizeOf(World.BoardData), 0);
	FillChar(World.BoardLen, SizeOf(World.BoardLen), 0);
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	WorldCreate;

	{ EditorLoop's real save-editor route unloads this second board. }
	GetMem(World.BoardData[1], 17);
	FillChar(World.BoardData[1]^, 17, $A5);
	World.BoardLen[1] := 17;
	World.BoardCount := 1;
	World.Info.IsSave := true;
	EditorLoop;

	Assign(output, 'EDAHIST.OUT');
	Rewrite(output);
	WriteLn(output, 'pre ', World.Info.CurrentBoard, ' ', World.BoardCount, ' ',
		World.BoardLen[0], ' ', Ord(World.BoardData[0] <> nil), ' ',
		World.BoardLen[1], ' ', Ord(World.BoardData[1] <> nil), ' ',
		Ord(World.BoardData[0] = World.BoardData[1]), ' ',
		Length(Board.Name), ' ', Ord(Board.Name[1]), ' ', Ord(Board.Name[2]), ' ', Ord(Board.Name[3]), ' ',
		Board.StatCount, ' ', Board.Stats[0].X, ' ', Board.Stats[0].Y, ' ',
		Board.Tiles[30][12].Element, ' ', Board.Tiles[30][12].Color);
	Close(output);

	{ Exercise the real source BoardClose with the stale zero-length slot. }
	BoardClose;
	Assign(output, 'EDAHIST.OUT');
	Append(output);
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
