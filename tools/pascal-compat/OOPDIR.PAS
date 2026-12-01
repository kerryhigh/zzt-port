program OopDirectionAliasProbe;
uses Crt, Video, GameVars, Oop, Game;
const caseCount = 28;
var
	position, caseId: integer;
	output: text;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}

procedure RunCase(caseId: integer; source: string; randomSeed: LongInt;
	stepX, stepY, playerX, playerY, energizerTicks: integer);
var
	script: string[40];
begin
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[0].X := playerX;
	Board.Stats[0].Y := playerY;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 1;
	Board.Stats[1].P2 := 0;
	Board.Stats[1].StepX := stepX;
	Board.Stats[1].StepY := stepY;
	Board.Stats[1].DataPos := 0;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $0F;
	World.Info.Health := 10;
	World.Info.EnergizerTicks := energizerTicks;
	script := source;
	GetMem(Board.Stats[1].Data, Length(script));
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
	RandSeed := randomSeed;
	position := 0;
	OopExecute(1, position, 'Direction alias probe');
	WriteLn(output, caseId, ' ', position, ' ', Board.Stats[1].DataPos,
		' ', Board.Stats[1].StepX, ' ', Board.Stats[1].StepY,
		' ', Board.Stats[1].Cycle, ' ', Board.Stats[1].P2,
		' ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' ', (RandSeed and $FFFF), ' ', ((RandSeed shr 16) and $FFFF),
		' ', World.Info.EnergizerTicks,
		' ', Board.Stats[0].X, ' ', Board.Stats[0].Y,
		' ', Board.Stats[1].DataLen);
end;

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	New(IoTmpBuf);
	Assign(output, 'OOPDIR.OUT');
	Rewrite(output);
	caseId := 0;

	Inc(caseId); RunCase(caseId, '#WALK N' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK NORTH' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK S' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK SOUTH' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK E' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK EAST' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK W' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK WEST' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK I' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK IDLE' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK FLOW' + #13, 0, 1, -1, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK SEEK' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK SEEK' + #13, 2, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK SEEK' + #13, 0, 0, 0, 5, 7, 1);
	Inc(caseId); RunCase(caseId, '#WALK RND' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK RND' + #13, 2, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK RNDNS' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK RNDNS' + #13, 2, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK RNDNE' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK RNDNE' + #13, 2, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK CW EAST' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK CCW EAST' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK RNDP EAST' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK RNDP EAST' + #13, 2, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK OPP EAST' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK CW OPP SOUTH' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK RNDP CW EAST' + #13, 0, 0, 0, 5, 7, 0);
	Inc(caseId); RunCase(caseId, '#WALK CCW NORTH' + #13, 0, 0, 0, 5, 7, 0);

	Close(output);
end.
