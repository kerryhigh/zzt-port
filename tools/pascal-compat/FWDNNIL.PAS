program ForwardNonNilAliasProbe;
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
	patchLen: pointer;
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	WorldCreate;
	FillChar(Board.Name, SizeOf(Board.Name), 0);
	Board.Name := 'FORWARD NONNIL ALIAS';
	FillChar(Board.Info, SizeOf(Board.Info), 0);
	FillChar(Board.Stats[0], SizeOf(TStat), 0);
	Board.Stats[0].X := 30;
	Board.Stats[0].Y := 12;
	Board.Stats[0].Cycle := 1;
	FillChar(template, SizeOf(template), 0);
	AddStat(10, 10, E_OBJECT, $2B, 4, template);
	AddStat(11, 10, E_OBJECT, $2C, 4, template);
	AddStat(12, 10, E_OBJECT, $2D, 4, template);
	if (Board.StatCount <> 3) or (SizeOf(TStat) <> 33) then Halt(1);

	{ Keep the future target's zero-length allocation live while loading stat 1. }
	GetMem(Board.Stats[2].Data, 1);
	template.Data := Board.Stats[2].Data;
	Board.Stats[2].DataLen := 0;
	BoardClose;

	{ Stat 1 points forward to stat 2. BoardOpen reads stat 1 first, while the
	  original live Board.Stats[2] still contains the controlled allocation. }
	ref := -2;
	patchLen := Ptr(Seg(World.BoardData[0]^),
		Ofs(World.BoardData[0]^) + World.BoardLen[0] - Board.StatCount * SizeOf(TStat) + 23);
	Move(ref, patchLen^, SizeOf(ref));
	Assign(fixture, 'FWDNNIL.BRD');
	Rewrite(fixture, 1);
	BlockWrite(fixture, World.BoardLen[0], SizeOf(word));
	BlockWrite(fixture, World.BoardData[0]^, World.BoardLen[0]);
	Close(fixture);

	BoardOpen(0);
	if (Board.Stats[1].Data <> template.Data) or (Board.Stats[2].Data <> template.Data) or
		(Board.Stats[1].DataLen <> 0) or (Board.Stats[2].DataLen <> 0) then Halt(2);
	Assign(output, 'FWDNNIL.OUT');
	Rewrite(output);
	WriteLn(output, 'loaded ', World.Info.CurrentBoard, ' ', Board.StatCount, ' ',
		Board.Stats[1].X, ' ', Board.Stats[1].Y, ' ', Board.Stats[1].DataLen, ' ',
		Board.Stats[2].X, ' ', Board.Stats[2].Y, ' ', Board.Stats[2].DataLen, ' ',
		Ord(Board.Stats[1].Data <> nil), ' ', Ord(Board.Stats[2].Data <> nil), ' ',
		Ord(Board.Stats[1].Data = Board.Stats[2].Data), ' ',
		Ord(Board.Stats[2].Data = template.Data));
	Close(output);
	FreeMem(template.Data, 1);
end.
