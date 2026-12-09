{ Synthetic, redistributable serialization fixtures from original Pascal. }
{ This probe calls the reconstructed WorldCreate, BoardClose, and WorldSave. }
program SYNTHFIX;
uses Crt, Video, GameVars, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	boardFile: file;
	boardLength: word;
	i, ix, iy, tag: integer;
	byteValues: array[0..3] of byte;
	neighborValues: array[0..3] of byte;
	startXValues, startYValues: array[0..3] of byte;
	timeValues: array[0..3] of integer;
	worldName: string[8];
	byteText: string[58];
begin
	{ Match ordinary ZZT startup and suppress only captured display output. }
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	New(IoTmpBuf);
	WorldCreate;

	{ Replace indeterminate reserved/pointer bytes with controlled values. }
	World.Info.unk1 := 0;
	for i := 0 to 13 do World.Info.unkPad[i] := 0;
	Board.Info.StartPlayerX := 0;
	Board.Info.StartPlayerY := 0;
	for i := 70 to 85 do Board.Info.unkPad[i] := 0;
	for i := 0 to Board.StatCount do
		with Board.Stats[i] do begin
			P1 := 0;
			P2 := 0;
			P3 := 0;
			StepX := 0;
			StepY := 0;
			Follower := 0;
			Leader := 0;
			Data := nil;
			DataPos := 0;
			DataLen := 0;
			unk1 := nil;
			unk2 := nil;
		end;

	World.Info.Name := 'SYNTH';
	Board.Name := 'Synthetic verification board';
	Board.Info.Message := 'Synthetic engine compatibility fixture.';
	Board.Info.StartPlayerX := Board.Stats[0].X;
	Board.Info.StartPlayerY := Board.Stats[0].Y;

	{ .BRD export is the original DOS length word plus BoardClose payload. }
	BoardClose;
	boardLength := World.BoardLen[World.Info.CurrentBoard];
	Assign(boardFile, 'SYNTH.BRD');
	Rewrite(boardFile, 1);
	BlockWrite(boardFile, boardLength, SizeOf(boardLength));
	BlockWrite(boardFile, World.BoardData[World.Info.CurrentBoard]^, boardLength);
	Close(boardFile);

	{ Generate the paired world and saved-game records through WorldSave. }
	World.Info.IsSave := false;
	WorldSave('SYNTH', '.ZZT');
	World.Info.IsSave := true;
	WorldSave('SYNTH', '.SAV');

	{ Raw .BRD fixture: every byte value in both serialized TTile fields. }
	for i := 0 to (BOARD_WIDTH * BOARD_HEIGHT) - 1 do begin
		ix := (i div BOARD_HEIGHT) + 1;
		iy := (i mod BOARD_HEIGHT) + 1;
		Board.Tiles[ix][iy].Element := i mod 256;
		Board.Tiles[ix][iy].Color := (i * 73 + 19) mod 256;
	end;
	Board.Name := 'All tile byte values';
	BoardClose;
	boardLength := World.BoardLen[World.Info.CurrentBoard];
	Assign(boardFile, 'TILEBYTE.BRD');
	Rewrite(boardFile, 1);
	BlockWrite(boardFile, boardLength, SizeOf(boardLength));
	BlockWrite(boardFile, World.BoardData[World.Info.CurrentBoard]^, boardLength);
	Close(boardFile);

	{ World files use every defined element ID and all 256 colour bytes. }
	for i := 0 to (BOARD_WIDTH * BOARD_HEIGHT) - 1 do begin
		ix := (i div BOARD_HEIGHT) + 1;
		iy := (i mod BOARD_HEIGHT) + 1;
		Board.Tiles[ix][iy].Element := i mod (MAX_ELEMENT + 1);
		Board.Tiles[ix][iy].Color := i mod 256;
	end;
	Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Element := E_PLAYER;
	Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Color := ElementDefs[E_PLAYER].Color;
	Board.Name := 'Tile value boundary board';
	Board.Info.StartPlayerX := Board.Stats[0].X;
	Board.Info.StartPlayerY := Board.Stats[0].Y;
	World.Info.Name := 'TILEBYTE';
	World.Info.IsSave := false;
	WorldSave('TILEBYTE', '.ZZT');
	World.Info.IsSave := true;
	WorldSave('TILEBYTE', '.SAV');

	{ Board.Info byte fields: source-produced boundary records for .BRD plus
	  one matching .ZZT/.SAV pair. Boolean and reserved bytes retain raw values. }
	byteValues[0] := 0;
	byteValues[1] := 1;
	byteValues[2] := 2;
	byteValues[3] := 255;
	neighborValues[0] := 0;
	neighborValues[1] := 1;
	neighborValues[2] := MAX_BOARD - 1;
	neighborValues[3] := MAX_BOARD;
	startXValues[0] := 0;
	startXValues[1] := 1;
	startXValues[2] := BOARD_WIDTH;
	startXValues[3] := 255;
	startYValues[0] := 1;
	startYValues[1] := BOARD_HEIGHT;
	startYValues[2] := 0;
	startYValues[3] := 255;
	timeValues[0] := -32768;
	timeValues[1] := -1;
	timeValues[2] := 0;
	timeValues[3] := 1;
	byteText := Chr(0) + Chr($80) + Chr($82) + Chr($FF);
	for tag := 0 to 3 do begin
		worldName := 'BINFO' + Chr(Ord('0') + tag);
		Board.Info.MaxShots := byteValues[tag];
		Move(byteValues[tag], Board.Info.IsDark, SizeOf(Board.Info.IsDark));
		Board.Info.NeighborBoards[0] := neighborValues[tag];
		Board.Info.NeighborBoards[1] := neighborValues[(tag + 1) mod 4];
		Board.Info.NeighborBoards[2] := neighborValues[(tag + 2) mod 4];
		Board.Info.NeighborBoards[3] := neighborValues[(tag + 3) mod 4];
		if tag = 3 then Board.Info.NeighborBoards[3] := 255;
		Move(byteValues[tag], Board.Info.ReenterWhenZapped, SizeOf(Board.Info.ReenterWhenZapped));
		Board.Info.Message := byteText;
		Board.Info.StartPlayerX := startXValues[tag];
		Board.Info.StartPlayerY := startYValues[tag];
		Board.Info.TimeLimitSec := timeValues[tag];
		for i := 0 to 15 do
			Board.Info.unkPad[70 + i] := byteValues[(i + tag) mod 4];
		Board.Name := 'Board.Info byte boundary';
		BoardClose;
		boardLength := World.BoardLen[World.Info.CurrentBoard];
		Assign(boardFile, worldName + '.BRD');
		Rewrite(boardFile, 1);
		BlockWrite(boardFile, boardLength, SizeOf(boardLength));
		BlockWrite(boardFile, World.BoardData[World.Info.CurrentBoard]^, boardLength);
		Close(boardFile);
		if tag = 3 then begin
			World.Info.Name := worldName;
			World.Info.IsSave := false;
			WorldSave(worldName, '.ZZT');
			World.Info.IsSave := true;
			WorldSave(worldName, '.SAV');
		end;
	end;
end.
