program StatPrepareProbe;
uses Crt, Video, GameVars, Game;
type
	PByte = ^Byte;
	TCellWrite = record
		X, Y, Color, Character: integer;
	end;
const
	CellWriteCapacity = 16;
var
	output: text;
	x, y, drawCount, cellWriteCount, cellWriteIndex: integer;
	modified: boolean;
	template: TStat;
	zeroSource, positiveSource, replacementSource: char;
	originalData: pointer;
	CellCaptureEnabled, CellWriteOverflow: boolean;
	CellWrites: array[1..CellWriteCapacity] of TCellWrite;
{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
begin
	drawCount := drawCount + 1;
	if CellCaptureEnabled then begin
		cellWriteCount := cellWriteCount + 1;
		if cellWriteCount > CellWriteCapacity then
			CellWriteOverflow := true
		else begin
			CellWrites[cellWriteCount].X := x;
			CellWrites[cellWriteCount].Y := y;
			CellWrites[cellWriteCount].Color := color;
			if Length(text) > 0 then
				CellWrites[cellWriteCount].Character := Ord(text[1])
			else
				CellWrites[cellWriteCount].Character := -1;
		end;
	end;
end;
{$F-}
procedure WriteCellWrites(var output: text);
begin
	if CellWriteOverflow then Halt(12);
	Write(output, ' ', cellWriteCount);
	for cellWriteIndex := 1 to cellWriteCount do
		Write(output, ' ', CellWrites[cellWriteIndex].X, ' ', CellWrites[cellWriteIndex].Y,
			' ', CellWrites[cellWriteIndex].Color, ' ', CellWrites[cellWriteIndex].Character);
end;
procedure ResetScenario;
begin
	CellCaptureEnabled := false;
	cellWriteCount := 0;
	CellWriteOverflow := false;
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
		WriteCellWrites(output);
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
	CellCaptureEnabled := true;
	modified := BoardPrepareTileForPlacement(x, y);
	CellCaptureEnabled := false;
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
	CellCaptureEnabled := true;
	modified := BoardPrepareTileForPlacement(x, y);
	CellCaptureEnabled := false;
	WriteSnapshot(output, 2, modified, x, y);

	{ A non-placeable solid is cleared, retaining the Pascal tile color byte. }
	ResetScenario;
	x := 25;
	y := 10;
	Board.Tiles[x][y].Element := E_SOLID;
	Board.Tiles[x][y].Color := $4E;
	CellCaptureEnabled := true;
	modified := BoardPrepareTileForPlacement(x, y);
	CellCaptureEnabled := false;
	WriteSnapshot(output, 3, modified, x, y);

	{ Water is placeable-on-top and remains intact. }
	ResetScenario;
	x := 26;
	y := 10;
	Board.Tiles[x][y].Element := E_WATER;
	Board.Tiles[x][y].Color := $2F;
	CellCaptureEnabled := true;
	modified := BoardPrepareTileForPlacement(x, y);
	CellCaptureEnabled := false;
	WriteSnapshot(output, 4, modified, x, y);

	{ BoardPrepare must remove a zero-length alias without freeing the surviving script. }
	ResetScenario;
	FillChar(template, SizeOf(template), 0);
	zeroSource := 'Z';
	template.Data := @zeroSource;
	template.DataLen := 0;
	AddStat(20, 10, E_OBJECT, $2B, 4, template);
	originalData := Board.Stats[1].Data;
	positiveSource := 'Q';
	template.Data := @positiveSource;
	template.DataLen := 1;
	AddStat(21, 10, E_OBJECT, $3C, 4, template);
	if (Board.StatCount <> 2) or (Board.Stats[1].DataLen <> 0) or
		(Board.Stats[2].DataLen <> 1) or (originalData = nil) or
		(Board.Stats[1].Data <> originalData) or
		(Board.Stats[2].Data <> originalData) then RunError(251);
	CurrentStatTicked := 2;
	drawCount := 0;
	cellWriteCount := 0;
	CellWriteOverflow := false;
	x := 20;
	y := 10;
	CellCaptureEnabled := true;
	modified := BoardPrepareTileForPlacement(x, y);
	CellCaptureEnabled := false;
	Write(output, ' 5 ', Ord(modified), ' ', Board.StatCount,
		' ', CurrentStatTicked, ' ', Board.Tiles[x][y].Element,
		' ', Board.Tiles[x][y].Color, ' ', drawCount,
		' ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' ', Board.Stats[1].DataLen,
		' ', Ord(Board.Stats[1].Data = originalData),
		' ', Ord(PByte(Board.Stats[1].Data)^));
	WriteCellWrites(output);
	replacementSource := 'R';
	template.Data := @replacementSource;
	template.DataLen := 1;
	AddStat(22, 10, E_OBJECT, $4D, 4, template);
	Write(output, ' ', Board.StatCount, ' ', CurrentStatTicked,
		' ', drawCount, ' ', Ord(Board.Stats[1].Data = originalData),
		' ', Board.Stats[1].DataLen,
		' ', Ord(PByte(Board.Stats[1].Data)^),
		' ', Board.Stats[2].X, ' ', Board.Stats[2].Y,
		' ', Ord(Board.Stats[2].Data = originalData),
		' ', Board.Stats[2].DataLen,
		' ', Ord(PByte(Board.Stats[2].Data)^));

	WriteLn(output);
	Close(output);
end.
