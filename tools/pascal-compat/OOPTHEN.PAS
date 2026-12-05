program OopThenSeparatorProbe;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;

procedure RunCase(id, energized: integer);
	var
		script: string[255];
	begin
		WorldCreate;
		BoardCreate;
		Board.Tiles[BOARD_WIDTH div 2][BOARD_HEIGHT div 2].Element := E_EMPTY;
		Board.StatCount := 1;
		Board.Stats[0].X := 5;
		Board.Stats[0].Y := 5;
		Board.Stats[1].X := 10;
		Board.Stats[1].Y := 10;
		Board.Stats[1].Cycle := 3;
		Board.Stats[1].P1 := 77;
		Board.Stats[1].P2 := 2;
		Board.Stats[1].P3 := 0;
		Board.Stats[1].StepX := 0;
		Board.Stats[1].StepY := 0;
		Board.Stats[1].DataPos := 0;
		Board.Tiles[10][10].Element := E_OBJECT;
		Board.Tiles[10][10].Color := $0F;
		World.Info.EnergizerTicks := energized;
		script := '#IF ENERGIZED THEN #CYCLE 7' + #13;
		GetMem(Board.Stats[1].Data, Length(script));
		Move(script[1], Board.Stats[1].Data^, Length(script));
		Board.Stats[1].DataLen := Length(script);
		OopExecute(1, Board.Stats[1].DataPos, 'THEN separator probe');
		WriteLn(output, id,
			' ', energized,
			' ', Board.Stats[1].Cycle,
			' ', Board.Stats[1].DataPos,
			' ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
			' ', Board.Stats[1].P1, ' ', Board.Stats[1].P2, ' ', Board.Stats[1].P3,
			' ', Board.Stats[1].StepX, ' ', Board.Stats[1].StepY,
			' ', Board.Stats[1].DataLen,
			' ', World.Info.Health, ' ', World.Info.Ammo, ' ', World.Info.Gems,
			' ', World.Info.Torches, ' ', World.Info.TorchTicks,
			' ', World.Info.EnergizerTicks, ' ', World.Info.Score,
			' ', World.Info.BoardTimeSec, ' ', World.Info.BoardTimeHsec,
			' ', World.Info.CurrentBoard, ' ', Board.StatCount,
			' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
			' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
			' ', Board.Tiles[5][5].Element, ' ', Board.Tiles[5][5].Color);
	end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	Assign(output, 'OOPTHEN.OUT');
	Rewrite(output);
	RunCase(1, 1);
	RunCase(2, 0);
	Close(output);
	Dispose(IoTmpBuf);
end.
