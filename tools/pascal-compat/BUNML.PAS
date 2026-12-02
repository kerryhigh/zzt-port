{$M 49152,163840,655360}
program BindWorldUnloadMultiBoardProbe;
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
	x, y: integer;

procedure OutValue(value: integer);
begin
	if fieldIndex > 0 then Write(output, ' ');
	Write(output, value);
	fieldIndex := fieldIndex + 1;
end;

procedure CaptureCurrentBoard;
begin
	x := Board.Stats[0].X;
	y := Board.Stats[0].Y;
	OutValue(World.BoardCount);
	OutValue(World.Info.CurrentBoard);
	OutValue(ReturnBoardId);
	OutValue(World.Info.Health);
	OutValue(World.Info.Ammo);
	OutValue(Ord(World.Info.IsSave));
	OutValue(Board.StatCount);
	OutValue(x);
	OutValue(y);
	OutValue(Board.Stats[0].Cycle);
	OutValue(Board.Stats[0].Under.Element);
	OutValue(Board.Stats[0].Under.Color);
	OutValue(Board.Tiles[x][y].Element);
	OutValue(Board.Tiles[x][y].Color);
	OutValue(Length(Board.Name));
	OutValue(Ord(Board.Name[1]));
	OutValue(Ord(Board.Name[5]));
	OutValue(Ord(Board.Name[12]));
	OutValue(Length(Board.Info.Message));
	OutValue(Board.Info.MaxShots);
	OutValue(Ord(Board.Info.IsDark));
	OutValue(Board.Info.TimeLimitSec);
	OutValue(Board.Info.NeighborBoards[0]);
	OutValue(Board.Info.NeighborBoards[1]);
	OutValue(Board.Info.NeighborBoards[2]);
	OutValue(Board.Info.NeighborBoards[3]);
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
	Board.Name := 'First board';
	Board.Info.Message := 'inactive marker';
	Board.Tiles[7][8].Element := E_WATER;
	Board.Tiles[7][8].Color := $34;
	BoardClose;

	World.Info.CurrentBoard := 1;
	BoardCreate;
	Board.Name := 'Second board 1';
	Board.Info.Message := 'active marker 1';
	Board.Info.TimeLimitSec := 31;
	Board.Tiles[8][8].Element := E_WATER;
	Board.Tiles[8][8].Color := $51;
	World.Info.Health := 87;
	World.Info.Ammo := 23;
	World.Info.IsSave := true;
	WorldSave('UNML', '.ZZT');

	{ Load the two-board fixture, bind aliases on its active second board, then
	  load it again so WorldUnload closes one live alias and frees both boards. }
	if not WorldLoad('UNML', '.ZZT', false) then RunError(254);
	sourceText := '#BIND TARGET'#13'#CYCLE 5'#13'#END'#13;
	FillChar(template, SizeOf(template), 0);
	template := StatTemplateDefault;
	template.Follower := -1;
	template.Leader := -1;
	template.Data := @sourceText[1];
	template.DataLen := Length(sourceText);
	AddStat(10, 10, E_OBJECT, $0F, 5, template);
	targetText := '@TARGET'#13'#CYCLE 9'#13'#END'#13;
	template.Data := @targetText[1];
	template.DataLen := Length(targetText);
	AddStat(12, 10, E_OBJECT, $0B, 7, template);
	position := 0;
	OopExecute(1, position, 'WorldUnload multi-board alias setup');

	Assign(output, 'BUNML.OUT');
	Rewrite(output);
	fieldIndex := 0;
	OutValue(Board.StatCount);
	OutValue(Board.Stats[1].X);
	OutValue(Board.Stats[1].Y);
	OutValue(Board.Stats[1].Cycle);
	OutValue(Board.Stats[1].DataPos);
	OutValue(Board.Stats[1].DataLen);
	OutValue(Ord(Board.Stats[1].Data = Board.Stats[2].Data));
	OutValue(Board.Stats[2].DataPos);
	OutValue(Board.Stats[2].DataLen);
	OutValue(Ord(Board.Stats[1].Data^[1]));
	OutValue(Ord(Board.Stats[1].Data^[2]));
	OutValue(Ord(Board.Stats[1].Data^[13]));
	OutValue(Ord(Board.Tiles[10][10].Element));
	OutValue(Board.Tiles[10][10].Color);
	OutValue(Ord(Board.Tiles[12][10].Element));
	OutValue(Board.Tiles[12][10].Color);
	OutValue(World.BoardCount);
	OutValue(World.Info.CurrentBoard);
	OutValue(World.BoardLen[0]);
	OutValue(World.BoardLen[1]);
	OutValue(Ord(World.BoardData[0] <> nil));
	OutValue(Ord(World.BoardData[1] <> nil));

	if not WorldLoad('UNML', '.ZZT', false) then RunError(254);
	CaptureCurrentBoard;
	OutValue(World.BoardLen[0]);
	OutValue(World.BoardLen[1]);
	OutValue(Ord(World.BoardData[0] <> nil));
	OutValue(Ord(World.BoardData[1] <> nil));
	OutValue(Ord(Board.Tiles[8][8].Element));
	OutValue(Board.Tiles[8][8].Color);

	BoardChange(0);
	OutValue(World.Info.CurrentBoard);
	OutValue(Board.StatCount);
	OutValue(Board.Stats[0].X);
	OutValue(Board.Stats[0].Y);
	OutValue(Length(Board.Name));
	OutValue(Length(Board.Info.Message));
	OutValue(Ord(Board.Tiles[7][8].Element));
	OutValue(Board.Tiles[7][8].Color);

	BoardChange(1);
	OutValue(World.Info.CurrentBoard);
	OutValue(Board.StatCount);
	OutValue(Board.Stats[0].X);
	OutValue(Board.Stats[0].Y);
	OutValue(Length(Board.Name));
	OutValue(Ord(Board.Tiles[8][8].Element));
	OutValue(Board.Tiles[8][8].Color);

	if fieldIndex <> 69 then RunError(253);
	WriteLn(output);
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
