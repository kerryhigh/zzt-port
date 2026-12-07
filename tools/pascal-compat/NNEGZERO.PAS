program NegativeNonNilZeroAliasProbe;
uses Crt, Video, GameVars, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
const
	zeroSource: char = 'Z';
var
	output: text;
	fixture: file;
	template: TStat;
	ref: integer;
	patchPtr: pointer;
	i: integer;
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	WorldCreate;
	FillChar(Board.Name, SizeOf(Board.Name), 0);
	Board.Name := 'NEGATIVE ZERO ALIAS';
	FillChar(Board.Info, SizeOf(Board.Info), 0);
	FillChar(Board.Stats[0], SizeOf(TStat), 0);
	Board.Stats[0].X := 30;
	Board.Stats[0].Y := 12;
	Board.Stats[0].Cycle := 1;
	FillChar(template, SizeOf(template), 0);
	for i := 1 to 3 do
		AddStat(9 + i, 10, E_OBJECT, $2B + i, 4, template);
	if (Board.StatCount <> 3) or (SizeOf(TStat) <> 33) then Halt(1);
	{ The source has a non-nil pointer; both alias records initially have nil. }
	Board.Stats[1].Data := @zeroSource;
	BoardClose;

	{ Convert the last two zero-length records into backward references.
	  The source stat is non-nil, and the second alias targets the first. }
	ref := -1;
	patchPtr := Ptr(Seg(World.BoardData[0]^),
		Ofs(World.BoardData[0]^) + World.BoardLen[0] - 2 * SizeOf(TStat) + 23);
	Move(ref, patchPtr^, SizeOf(ref));
	ref := -2;
	patchPtr := Ptr(Seg(World.BoardData[0]^),
		Ofs(World.BoardData[0]^) + World.BoardLen[0] - SizeOf(TStat) + 23);
	Move(ref, patchPtr^, SizeOf(ref));
	Assign(fixture, 'NNEGZERO.BRD');
	Rewrite(fixture, 1);
	BlockWrite(fixture, World.BoardLen[0], SizeOf(word));
	BlockWrite(fixture, World.BoardData[0]^, World.BoardLen[0]);
	Close(fixture);

	BoardOpen(0);
	Assign(output, 'NNEGZERO.OUT');
	Rewrite(output);
	Write(output, 'loaded ', World.Info.CurrentBoard, ' ', Board.StatCount);
	for i := 1 to 3 do
		Write(output, ' ', Board.Stats[i].X, ' ', Board.Stats[i].Y, ' ',
			Board.Stats[i].DataLen, ' ', Ord(Board.Stats[i].Data <> nil));
	WriteLn(output, ' ', Ord(Board.Stats[1].Data = Board.Stats[2].Data),
		' ', Ord(Board.Stats[2].Data = Board.Stats[3].Data));
	Close(output);
	{ Capture the original BoardClose after resolving both references. }
	BoardClose;
	Assign(fixture, 'NNEGCAN.BRD');
	Rewrite(fixture, 1);
	BlockWrite(fixture, World.BoardLen[0], SizeOf(word));
	BlockWrite(fixture, World.BoardData[0]^, World.BoardLen[0]);
	Close(fixture);
end.
