{$M 49152,163840,655360}
program BindWorldUnloadProbe;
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

procedure CaptureLoadedState;
var
	x, y: integer;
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
	WorldSave('UNLD', '.ZZT');

	{ Controlled live-board state: two stats share one script allocation. }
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
	OopExecute(1, position, 'WorldUnload alias setup');

	Assign(output, 'BUNLD.OUT');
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

	if not WorldLoad('UNLD', '.ZZT', false) then RunError(254);
	CaptureLoadedState;
	WriteLn(output);
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
