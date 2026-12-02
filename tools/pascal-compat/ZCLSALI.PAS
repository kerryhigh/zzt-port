program ZeroLengthBoardCloseAliasProbe;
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
	template: TStat;
	zeroStat, cloneStat: integer;
procedure WriteStat(labelText: string; statId: integer);
begin
	WriteLn(output, labelText, ' ', Board.StatCount, ' ',
		Board.Stats[statId].DataLen, ' ',
		Ord(Board.Stats[statId].Data <> nil));
end;
procedure WriteAliasSnapshot(labelText: string);
begin
	Write(output, labelText, ' ', World.Info.CurrentBoard, ' ', Board.StatCount, ' ',
		Board.Stats[zeroStat].DataLen, ' ',
		Ord(Board.Stats[zeroStat].Data <> nil), ' ',
		Board.Stats[cloneStat].DataLen, ' ',
		Ord(Board.Stats[cloneStat].Data <> nil), ' ',
		Ord(Board.Stats[zeroStat].Data = Board.Stats[cloneStat].Data));
	WriteLn(output);
end;
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	Assign(output, 'ZCLSALI.OUT');
	Rewrite(output);
	WorldCreate;
	FillChar(template, SizeOf(template), 0);
	template.Data := @zeroSource;
	template.DataLen := 0;
	AddStat(10, 10, E_OBJECT, $2B, 4, template);
	zeroStat := Board.StatCount;
	if (Board.StatCount <> 1) or (Board.Stats[zeroStat].Data = nil) or
		(Board.Stats[zeroStat].DataLen <> 0) then Halt(1);
	WriteStat('created', zeroStat);

	BoardClose;
	WriteStat('closed', zeroStat);
	BoardOpen(0);
	WriteStat('opened', zeroStat);
	if (Board.Stats[zeroStat].Data = nil) or
		(Board.Stats[zeroStat].DataLen <> 0) then Halt(2);

	template := Board.Stats[zeroStat];
	AddStat(11, 10, E_OBJECT, $3C, 4, template);
	cloneStat := Board.StatCount;
	Write(output, 'clone ', Board.StatCount, ' ',
		Board.Stats[zeroStat].DataLen, ' ',
		Ord(Board.Stats[zeroStat].Data <> nil), ' ',
		Board.Stats[cloneStat].DataLen, ' ',
		Ord(Board.Stats[cloneStat].Data <> nil), ' ',
		Ord(Board.Stats[zeroStat].Data = Board.Stats[cloneStat].Data));
	WriteLn(output);

	BoardClose;
	BoardOpen(0);
	Write(output, 'reopened ', Board.StatCount, ' ',
		Board.Stats[zeroStat].DataLen, ' ',
		Ord(Board.Stats[zeroStat].Data <> nil), ' ',
		Board.Stats[cloneStat].DataLen, ' ',
		Ord(Board.Stats[cloneStat].Data <> nil), ' ',
		Ord(Board.Stats[zeroStat].Data = Board.Stats[cloneStat].Data));
	WriteLn(output);

	World.BoardCount := 1;
	World.BoardData[1] := nil;
	World.BoardLen[1] := 0;
	BoardClose;
	World.Info.CurrentBoard := 1;
	BoardCreate;
	BoardClose;
	BoardChange(0);
	WriteAliasSnapshot('switch0');
	BoardChange(1);
	BoardChange(0);
	WriteAliasSnapshot('switch0back');
	Close(output);
end.
