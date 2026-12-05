program OopValueEdgeProbe;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
const
	scripts: array[1..4] of string[255] = (
		'#GIVE HEALTH -5'#13'#CYCLE 5'#13,
		'#TAKE HEALTH -5'#13'#CYCLE 5'#13,
		'#GIVE HEALTH 32768'#13'#CYCLE 5'#13,
		'#TAKE HEALTH 32768'#13'#CYCLE 5'#13
	);
var
	output: text;
	caseId: integer;
	script: string[255];
begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	New(IoTmpBuf);
	WorldCreate;
	Assign(output, 'OOPGIVX.OUT');
	Rewrite(output);
	for caseId := 1 to 4 do begin
		BoardCreate;
		Board.StatCount := 1;
		Board.Stats[1].X := 10;
		Board.Stats[1].Y := 10;
		Board.Stats[1].Cycle := 0;
		Board.Stats[1].P1 := 0;
		Board.Stats[1].P2 := 0;
		Board.Stats[1].P3 := 0;
		Board.Tiles[10][10].Element := E_OBJECT;
		Board.Tiles[10][10].Color := $0F;
		World.Info.Health := 91;
		World.Info.Ammo := 92;
		World.Info.Gems := 93;
		World.Info.Torches := 94;
		World.Info.Score := 95;
		World.Info.BoardTimeSec := 96;
		script := scripts[caseId];
		GetMem(Board.Stats[1].Data, Length(script));
		Move(script[1], Board.Stats[1].Data^, Length(script));
		Board.Stats[1].DataLen := Length(script);
		Board.Stats[1].DataPos := 0;
		OopValue := 321;
		OopExecute(1, Board.Stats[1].DataPos, 'Value edge');
		WriteLn(output, caseId, ' ', World.Info.Health, ' ', World.Info.Ammo,
			' ', World.Info.Gems, ' ', World.Info.Torches, ' ', World.Info.Score,
			' ', World.Info.BoardTimeSec, ' ', Board.Stats[1].Cycle,
			' ', Board.Stats[1].DataPos, ' ', Board.Stats[1].DataLen,
			' ', OopValue);
	end;
	Close(output);
end.
