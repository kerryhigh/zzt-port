program EditorBoardSelectProbe;
uses Crt, Video, GameVars, Game, Input, Editor;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	WorldCreate;
	World.Info.Score := 4321;
	World.Info.unk1 := 0;
	Board.Name := 'FIRST';
	Board.Info.Message := 'SOURCE';
	Board.Stats[0].X := 22;
	Board.Stats[0].Y := 11;
	Board.Tiles[22][11].Element := E_PLAYER;
	Board.Tiles[22][11].Color := ElementDefs[E_PLAYER].Color;
	Board.Tiles[9][8].Element := E_WATER;
	Board.Tiles[9][8].Color := $17;
	BoardClose;

	World.BoardCount := 1;
	World.Info.CurrentBoard := 1;
	World.BoardLen[1] := 0;
	BoardCreate;
	Board.Name := 'SECOND';
	Board.Info.Message := 'DESTINATION';
	Board.Info.MaxShots := 17;
	Board.Info.IsDark := true;
	Board.Info.ReenterWhenZapped := true;
	Board.Info.TimeLimitSec := 99;
	Board.Info.NeighborBoards[0] := 0;
	Board.Info.NeighborBoards[1] := 2;
	Board.Info.NeighborBoards[2] := 3;
	Board.Info.NeighborBoards[3] := 4;
	Board.StatCount := 1;
	Board.Stats[1].X := 11;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 7;
	Board.Stats[1].P1 := 101;
	Board.Stats[1].P2 := 202;
	Board.Stats[1].P3 := 203;
	Board.Stats[1].Data := nil;
	Board.Stats[1].DataLen := 0;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := 0;
	Board.Tiles[11][10].Element := E_OBJECT;
	Board.Tiles[11][10].Color := $2E;
	Board.Tiles[21][14].Element := E_WATER;
	Board.Tiles[21][14].Color := $17;
	BoardClose;

	World.Info.CurrentBoard := 0;
	BoardOpen(0);
	InputProbeSetEditorTape('B' + KEY_DOWN + KEY_ENTER);
	EditorLoop;

	Assign(output, 'EDBSEL.OUT');
	Rewrite(output);
	WriteLn(output,
		World.Info.CurrentBoard, ' ', World.BoardCount, ' ', World.Info.Score, ' ',
		Board.StatCount, ' ', CurrentTick, ' ',
		Board.Stats[0].X, ' ', Board.Stats[0].Y, ' ', Board.Stats[0].Cycle, ' ',
		Board.Tiles[30][12].Element, ' ', Board.Tiles[30][12].Color, ' ',
		Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color, ' ',
		Board.Tiles[21][14].Element, ' ', Board.Tiles[21][14].Color, ' ',
		Board.Info.MaxShots, ' ', Ord(Board.Info.IsDark), ' ',
		Ord(Board.Info.ReenterWhenZapped), ' ', Board.Info.TimeLimitSec, ' ',
		Board.Info.NeighborBoards[0], ' ', Board.Info.NeighborBoards[1], ' ',
		Board.Info.NeighborBoards[2], ' ', Board.Info.NeighborBoards[3], ' ',
		Length(Board.Name), ' ', Length(Board.Info.Message), ' ',
		Board.Stats[1].Cycle, ' ', Board.Stats[1].P1, ' ', Board.Stats[1].P2, ' ', Board.Stats[1].P3, ' ',
		Length(InputProbeGetEditorTape), ' ', Ord(InputKeyPressed), ' ', InputDeltaX, ' ', InputDeltaY);
	Close(output);
end.
