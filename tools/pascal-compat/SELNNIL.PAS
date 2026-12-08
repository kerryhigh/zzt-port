program SelfNonNilAliasProbe;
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
	i: integer;
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	WorldCreate;
	FillChar(Board.Name, SizeOf(Board.Name), 0);
	Board.Name := 'SELF NONNIL ALIAS';
	FillChar(Board.Info, SizeOf(Board.Info), 0);
	FillChar(Board.Stats[0], SizeOf(TStat), 0);
	Board.Stats[0].X := 30;
	Board.Stats[0].Y := 12;
	Board.Stats[0].Cycle := 1;
	FillChar(template, SizeOf(template), 0);
	AddStat(10, 10, E_OBJECT, $2B, 4, template);
	if (Board.StatCount <> 1) or (SizeOf(TStat) <> 33) then Halt(1);

	{ Keep an actual allocation alive while creating a non-nil self alias. }
	GetMem(Board.Stats[1].Data, 1);
	template.Data := Board.Stats[1].Data;
	Board.Stats[1].DataLen := 0;
	BoardClose;

	{ BoardClose serialized the controlled DOS pointer but no payload. Turn the
	  stat into Pascal's signed self-reference while leaving that allocation live. }
	ref := -1;
	patchLen := Ptr(Seg(World.BoardData[0]^),
		Ofs(World.BoardData[0]^) + World.BoardLen[0] - Board.StatCount * SizeOf(TStat) + 23);
	Move(ref, patchLen^, SizeOf(ref));
	Assign(fixture, 'SELNNIL.BRD');
	Rewrite(fixture, 1);
	BlockWrite(fixture, World.BoardLen[0], SizeOf(word));
	BlockWrite(fixture, World.BoardData[0]^, World.BoardLen[0]);
	Close(fixture);

	BoardOpen(0);
	if (Board.Stats[1].Data <> template.Data) or (Board.Stats[1].DataLen <> -1) then Halt(2);
	Assign(output, 'SELNNIL.OUT');
	Rewrite(output);
	WriteLn(output, 'loaded ', World.Info.CurrentBoard, ' ', Board.StatCount, ' ',
		Board.Stats[1].X, ' ', Board.Stats[1].Y, ' ', Board.Stats[1].DataLen, ' ',
		Ord(Board.Stats[1].Data <> nil), ' ', Ord(Board.Stats[1].Data = template.Data));
	Close(output);
	FreeMem(template.Data, 1);
end.
