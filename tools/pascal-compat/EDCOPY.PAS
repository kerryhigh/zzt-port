program EditorSetAndCopyTileProbe;
uses Crt, Video, GameVars, Game, Editor;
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
	WorldCreate;
	BoardCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	Board.StatCount := 0;
	Board.Stats[0].X := 31;
	Board.Stats[0].Y := 12;
	Board.Tiles[30][12].Element := E_SOLID;
	Board.Tiles[30][12].Color := $0F;
	Board.Tiles[31][12].Element := E_PLAYER;
	Board.Tiles[31][12].Color := $0F;
	Board.Tiles[32][12].Element := E_SOLID;
	Board.Tiles[32][12].Color := $0F;
	EditorLoop;

	Assign(output, 'EDCOPY.OUT');
	Rewrite(output);
	WriteLn(output, 'S ', Board.Tiles[30][12].Element, ' ',
		Board.Tiles[30][12].Color, ' ', Board.Stats[0].Cycle, ' ',
		Board.Stats[0].P1, ' ', Board.Stats[0].P2, ' ', Board.Stats[0].P3, ' ',
		Board.Tiles[32][12].Element, ' ', Board.Tiles[32][12].Color, ' ',
		Board.StatCount);
	WriteLn(output, 'U ', Board.Stats[0].StepX, ' ', Board.Stats[0].StepY);
	Close(output);
end.
