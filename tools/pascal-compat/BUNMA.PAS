{$M 49152,163840,655360}
program BindWorldUnloadInactiveBoardAliasProbe;
uses Crt, Video, GameVars, Game, Oop;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}

var
	output: text;
	template: TStat;
	sourceText: string[64];
	targetText: string[64];
	position: integer;
	fieldIndex: integer;

procedure OutValue(value: integer);
begin
	if fieldIndex > 0 then Write(output, ' ');
	Write(output, value);
	fieldIndex := fieldIndex + 1;
end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	RandSeed := 0;
	WorldCreate;
	World.Info.unk1 := 0;
	World.BoardCount := 1;
	World.BoardData[1] := nil;
	World.BoardLen[1] := 0;

	World.Info.CurrentBoard := 0;
	BoardCreate;
	Board.Name := 'Aliased first';
	Board.Info.Message := 'inactive alias';
	Board.Tiles[7][8].Element := E_WATER;
	Board.Tiles[7][8].Color := $34;
	sourceText := '#BIND TARGET0'#13'#CYCLE 5'#13'#END'#13;
	FillChar(template, SizeOf(template), 0);
	template := StatTemplateDefault;
	template.Follower := -1;
	template.Leader := -1;
	template.Data := @sourceText[1];
	template.DataLen := Length(sourceText);
	AddStat(10, 10, E_OBJECT, $0F, 5, template);
	targetText := '@TARGET0'#13'#CYCLE 19'#13'#END'#13;
	template.Data := @targetText[1];
	template.DataLen := Length(targetText);
	AddStat(12, 10, E_OBJECT, $0B, 7, template);
	position := 0;
	OopExecute(1, position, 'Inactive board alias setup');
	if (Board.StatCount <> 2) or
		(Board.Stats[1].Data <> Board.Stats[2].Data) then RunError(251);
	BoardClose;

	World.Info.CurrentBoard := 1;
	BoardCreate;
	Board.Name := 'Second board';
	Board.Info.Message := 'active marker';
	Board.Info.TimeLimitSec := 31;
	Board.Tiles[8][8].Element := E_WATER;
	Board.Tiles[8][8].Color := $51;
	World.Info.Health := 87;
	World.Info.Ammo := 23;
	World.Info.IsSave := true;
	WorldSave('UNMA', '.ZZT');

	{ This load runs WorldUnload: BoardClose stores board 1, then all saved
	  records are freed, including the inactive board's shared #BIND script. }
	ReturnBoardId := 55;
	if not WorldLoad('UNMA', '.ZZT', false) then RunError(254);

	Assign(output, 'BUNMA.OUT');
	Rewrite(output);
	fieldIndex := 0;
	OutValue(World.BoardCount);
	OutValue(World.Info.CurrentBoard);
	OutValue(ReturnBoardId);
	OutValue(World.BoardLen[0]);
	OutValue(World.BoardLen[1]);
	OutValue(Ord(World.BoardData[0] <> nil));
	OutValue(Ord(World.BoardData[1] <> nil));

	BoardChange(0);
	OutValue(World.Info.CurrentBoard);
	OutValue(ReturnBoardId);
	OutValue(Board.StatCount);
	OutValue(Board.Stats[1].X);
	OutValue(Board.Stats[1].Y);
	OutValue(Board.Stats[1].Cycle);
	OutValue(Board.Stats[1].DataPos);
	OutValue(Board.Stats[1].DataLen);
	OutValue(Board.Stats[2].X);
	OutValue(Board.Stats[2].Y);
	OutValue(Board.Stats[2].Cycle);
	OutValue(Board.Stats[2].DataPos);
	OutValue(Board.Stats[2].DataLen);
	OutValue(Ord(Board.Stats[1].Data = Board.Stats[2].Data));
	OutValue(Ord(Board.Stats[1].Data^[1]));
	OutValue(Ord(Board.Stats[1].Data^[2]));
	OutValue(Ord(Board.Stats[1].Data^[8]));
	OutValue(Ord(Board.Stats[1].Data^[10]));
	OutValue(Ord(Board.Stats[1].Data^[17]));
	OutValue(Ord(Board.Stats[1].Data^[18]));
	OutValue(Ord(Board.Stats[1].Data^[22]));
	OutValue(Ord(Board.Stats[1].Data^[23]));
	OutValue(Ord(Board.Tiles[10][10].Element));
	OutValue(Board.Tiles[10][10].Color);
	OutValue(Ord(Board.Tiles[12][10].Element));
	OutValue(Board.Tiles[12][10].Color);
	OutValue(Length(Board.Name));

	BoardChange(1);
	OutValue(World.Info.CurrentBoard);
	OutValue(ReturnBoardId);
	OutValue(Board.StatCount);
	OutValue(Board.Stats[0].X);
	OutValue(Board.Stats[0].Y);
	OutValue(Length(Board.Name));
	OutValue(Ord(Board.Tiles[8][8].Element));
	OutValue(Board.Tiles[8][8].Color);

	if fieldIndex <> 42 then RunError(253);
	WriteLn(output);
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
