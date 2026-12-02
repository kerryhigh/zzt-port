{$M 49152,163840,655360}
program EditorBoardTransferProbe;
uses Crt, Video, GameVars, Game, Input, Elements, Editor;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	boardCapture: file;
	rawCapture: file;
	outputName: string;
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	WorldCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	World.Info.Name := ParamStr(1);
	Board.Name := 'BEFORE';
	Board.Info.MaxShots := 41;
	Board.Info.NeighborBoards[0] := 1;
	Board.Info.NeighborBoards[1] := 2;
	Board.Info.NeighborBoards[2] := 3;
	Board.Info.NeighborBoards[3] := 4;
	Board.Tiles[30][12].Element := E_SOLID;
	Board.Tiles[30][12].Color := $2F;
	if (World.Info.Name = 'SHORTHD') or (World.Info.Name = 'EMPTY') then
		GetMem(World.BoardData[1], 60000);
	GetMem(World.BoardData[0], 1);
	World.BoardLen[0] := 1;
	BoardClose;

	InputKeyPressed := #0;
	EditorLoop;

	outputName := ParamStr(2);
	Assign(output, outputName);
	Rewrite(output);
	WriteLn(output, 'board ', Length(Board.Name), ' ', Board.Info.MaxShots, ' ',
		Board.StatCount, ' ', Board.Tiles[30][12].Element, ' ',
		Board.Tiles[30][12].Color, ' ', Board.Stats[0].X, ' ',
		Board.Stats[0].Y, ' ', World.BoardLen[0], ' ',
		Board.Info.NeighborBoards[0], ' ', Board.Info.NeighborBoards[1], ' ',
		Board.Info.NeighborBoards[2], ' ', Board.Info.NeighborBoards[3]);
	Close(output);
	{ Preserve the raw BoardData record before BoardClose rewrites it. }
	Assign(rawCapture, ParamStr(1) + '.RAW');
	Rewrite(rawCapture, 1);
	BlockWrite(rawCapture, World.BoardLen[World.Info.CurrentBoard], SizeOf(word));
	if World.BoardLen[World.Info.CurrentBoard] > 0 then
		BlockWrite(rawCapture, World.BoardData[World.Info.CurrentBoard]^,
			World.BoardLen[World.Info.CurrentBoard]);
	Close(rawCapture);
	{ Capture the original BoardClose bytes after the observed transfer state.
	  This is output capture only; the editor transfer routine above is unchanged. }
	BoardClose;
	Assign(boardCapture, ParamStr(1) + '.DAT');
	Rewrite(boardCapture, 1);
	BlockWrite(boardCapture, World.BoardLen[World.Info.CurrentBoard], SizeOf(word));
	BlockWrite(boardCapture, World.BoardData[World.Info.CurrentBoard]^,
		World.BoardLen[World.Info.CurrentBoard]);
	Close(boardCapture);
	{ For the valid trailing-data fixture, exercise the original world save and
	  reload path after the imported board has been closed. The named files are
	  staged test output; no reference gameplay routine is instrumented here. }
	if outputName = 'EXTRATRL.OUT' then begin
		World.BoardCount := 0;
		WorldSave('RNDTRP', '.ZZT');
		if not WorldLoad('RNDTRP', '.ZZT', false) then Halt(8);
		Assign(output, 'RNDTRP.OUT');
		Rewrite(output);
		WriteLn(output, 'board ', Length(Board.Name), ' ', Board.Info.MaxShots, ' ',
			Board.StatCount, ' ', Board.Tiles[30][12].Element, ' ',
			Board.Tiles[30][12].Color, ' ', Board.Stats[0].X, ' ',
			Board.Stats[0].Y, ' ', World.BoardLen[0], ' ',
			Board.Info.NeighborBoards[0], ' ', Board.Info.NeighborBoards[1], ' ',
			Board.Info.NeighborBoards[2], ' ', Board.Info.NeighborBoards[3]);
		Close(output);
		Assign(rawCapture, 'RNDTRP.RAW');
		Rewrite(rawCapture, 1);
		BlockWrite(rawCapture, World.BoardLen[0], SizeOf(word));
		if World.BoardLen[0] > 0 then
			BlockWrite(rawCapture, World.BoardData[0]^, World.BoardLen[0]);
		Close(rawCapture);
		BoardClose;
		Assign(boardCapture, 'RNDTRP.DAT');
		Rewrite(boardCapture, 1);
		BlockWrite(boardCapture, World.BoardLen[0], SizeOf(word));
		BlockWrite(boardCapture, World.BoardData[0]^, World.BoardLen[0]);
		Close(boardCapture);
	end;
end.
