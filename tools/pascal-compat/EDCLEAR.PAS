program EditorClearBoardProbe;
uses Crt, Video, GameVars, Game, Editor;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	i: integer;
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	WorldCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	World.Info.Score := 4321;
	Board.Name := 'OLD';
	Board.Info.Message := 'OLD';
	Board.Info.MaxShots := 12;
	Board.Info.IsDark := true;
	Board.Info.ReenterWhenZapped := true;
	Board.Info.TimeLimitSec := 77;
	Board.Info.NeighborBoards[0] := 1;
	Board.Info.NeighborBoards[1] := 2;
	Board.Info.NeighborBoards[2] := 3;
	Board.Info.NeighborBoards[3] := 4;
	Board.StatCount := 3;
	for i := 1 to 3 do begin
		FillChar(Board.Stats[i], SizeOf(TStat), 0);
		Board.Stats[i].X := 10 + i;
		Board.Stats[i].Y := 10;
		Board.Stats[i].Cycle := 10 + i;
		Board.Stats[i].P1 := 100 + i;
		Board.Stats[i].P2 := 200 + i;
		Board.Stats[i].P3 := 300 + i;
		Board.Stats[i].Under.Element := E_EMPTY;
		Board.Stats[i].Under.Color := i;
		Board.Tiles[10 + i][10].Element := E_OBJECT;
		Board.Tiles[10 + i][10].Color := $20 + i;
	end;
	EditorLoop;

	Assign(output, 'EDCLR.OUT');
	Rewrite(output);
	WriteLn(output,
		World.Info.CurrentBoard, ' ', World.BoardCount, ' ', World.Info.Score, ' ',
		Board.StatCount, ' ', CurrentTick, ' ',
		Board.Stats[0].X, ' ', Board.Stats[0].Y, ' ', Board.Stats[0].Cycle, ' ',
		Board.Tiles[30][12].Element, ' ', Board.Tiles[30][12].Color, ' ',
		Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color, ' ',
		Board.Tiles[12][10].Element, ' ', Board.Tiles[12][10].Color, ' ',
		Board.Tiles[13][10].Element, ' ', Board.Tiles[13][10].Color, ' ',
		Board.Tiles[1][1].Element, ' ', Board.Tiles[1][1].Color, ' ',
		Board.Info.MaxShots, ' ', Ord(Board.Info.IsDark), ' ',
		Ord(Board.Info.ReenterWhenZapped), ' ', Board.Info.TimeLimitSec, ' ',
		Board.Info.NeighborBoards[0], ' ', Board.Info.NeighborBoards[1], ' ',
		Board.Info.NeighborBoards[2], ' ', Board.Info.NeighborBoards[3], ' ',
		Length(Board.Name), ' ', Length(Board.Info.Message), ' ',
		Board.Stats[1].Cycle, ' ', Board.Stats[1].P1, ' ', Board.Stats[1].P2, ' ', Board.Stats[1].P3, ' ',
		Board.Stats[2].Cycle, ' ', Board.Stats[2].P1, ' ', Board.Stats[2].P2, ' ', Board.Stats[2].P3, ' ',
		Board.Stats[3].Cycle, ' ', Board.Stats[3].P1, ' ', Board.Stats[3].P2, ' ', Board.Stats[3].P3);
	Close(output);
end.
