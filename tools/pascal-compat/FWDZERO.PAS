program NegativeZeroAliasProbe;
uses Crt, Video, GameVars, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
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
	BoardClose;

	{ A forward alias targets stat 2's controlled pre-existing nil state. }
	if (Board.Stats[2].Data <> nil) or (Board.Stats[2].DataLen <> 0) then Halt(2);
	ref := -2;
	patchPtr := Ptr(Seg(World.BoardData[0]^),
		Ofs(World.BoardData[0]^) + World.BoardLen[0] - 3 * SizeOf(TStat) + 23);
	Move(ref, patchPtr^, SizeOf(ref));
	Assign(fixture, 'FWDZERO.BRD');
	Rewrite(fixture, 1);
	BlockWrite(fixture, World.BoardLen[0], SizeOf(word));
	BlockWrite(fixture, World.BoardData[0]^, World.BoardLen[0]);
	Close(fixture);

	BoardOpen(0);
	Assign(output, 'FWDZERO.OUT');
	Rewrite(output);
	Write(output, 'loaded ', World.Info.CurrentBoard, ' ', Board.StatCount);
	for i := 1 to 3 do
		Write(output, ' ', Board.Stats[i].X, ' ', Board.Stats[i].Y, ' ',
			Board.Stats[i].DataLen, ' ', Ord(Board.Stats[i].Data <> nil));
	WriteLn(output, ' ', Ord(Board.Stats[1].Data = Board.Stats[2].Data),
		' ', Ord(Board.Stats[2].Data = Board.Stats[3].Data));
	Close(output);
end.
