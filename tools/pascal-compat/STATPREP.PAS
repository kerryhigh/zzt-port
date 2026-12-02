program StatPrepareProbe;
uses Crt, Video, GameVars, Game;
var
	output: text;
	x, y, drawCount: integer;
	modified: boolean;
{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
begin
	drawCount := drawCount + 1;
end;
{$F-}
procedure ResetScenario;
begin
	WorldCreate;
	CurrentStatTicked := 0;
	drawCount := 0;
end;
procedure WriteSnapshot(var output: text; scenarioId: integer; modified: boolean; x, y: integer);
	var statX, statY, follower, leader: integer;
	begin
		statX := -1;
		statY := -1;
		follower := -1;
		leader := -1;
		if Board.StatCount > 0 then begin
			statX := Board.Stats[1].X;
			statY := Board.Stats[1].Y;
			follower := Board.Stats[1].Follower;
			leader := Board.Stats[1].Leader;
		end;
		Write(output, ' ', scenarioId, ' ', Ord(modified), ' ', Board.StatCount,
			' ', CurrentStatTicked, ' ', Board.Tiles[x][y].Element,
			' ', Board.Tiles[x][y].Color, ' ', drawCount, ' ', statX,
			' ', statY, ' ', follower, ' ', leader);
	end;
begin
	New(IoTmpBuf);
	VideoWriteText := CaptureWrite;
	Assign(output, 'STATPREP.OUT');
	Rewrite(output);
	Write(output, 'prepare');

	{ The player occupies stat 0: refusal still redraws the unchanged tile. }
	ResetScenario;
	x := Board.Stats[0].X;
	y := Board.Stats[0].Y;
	modified := BoardPrepareTileForPlacement(x, y);
	WriteSnapshot(output, 1, modified, x, y);

	{ Removing a stat restores its under-tile, adjusts links/tick order, and redraws twice. }
	ResetScenario;
	x := 20;
	y := 10;
	Board.StatCount := 2;
	FillChar(Board.Stats[1], SizeOf(TStat), 0);
	FillChar(Board.Stats[2], SizeOf(TStat), 0);
	with Board.Stats[1] do begin
		X := 20;
		Y := 10;
		Follower := -1;
		Leader := -1;
		Under.Element := E_WATER;
		Under.Color := $1F;
		Data := nil;
		DataLen := 0;
	end;
	with Board.Stats[2] do begin
		X := 22;
		Y := 10;
		Follower := 1;
		Leader := 1;
		Data := nil;
		DataLen := 0;
	end;
	Board.Tiles[x][y].Element := E_OBJECT;
	Board.Tiles[x][y].Color := $2B;
	Board.Tiles[22][10].Element := E_OBJECT;
	Board.Tiles[22][10].Color := $3C;
	CurrentStatTicked := 2;
	modified := BoardPrepareTileForPlacement(x, y);
	WriteSnapshot(output, 2, modified, x, y);

	{ A non-placeable solid is cleared, retaining the Pascal tile color byte. }
	ResetScenario;
	x := 25;
	y := 10;
	Board.Tiles[x][y].Element := E_SOLID;
	Board.Tiles[x][y].Color := $4E;
	modified := BoardPrepareTileForPlacement(x, y);
	WriteSnapshot(output, 3, modified, x, y);

	{ Water is placeable-on-top and remains intact. }
	ResetScenario;
	x := 26;
	y := 10;
	Board.Tiles[x][y].Element := E_WATER;
	Board.Tiles[x][y].Color := $2F;
	modified := BoardPrepareTileForPlacement(x, y);
	WriteSnapshot(output, 4, modified, x, y);

	WriteLn(output);
	Close(output);
end.
