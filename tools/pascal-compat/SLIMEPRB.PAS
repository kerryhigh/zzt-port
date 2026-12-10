program SlimeProbe;
uses Crt, Video, GameVars, Elements, Game;
const
	MAX_CELL_WRITES = 16;
var
	cellOutput: text;
	captureCellWrites: boolean;
	cellWriteCount: integer;
	cellWriteOverflow: boolean;
	cellWriteValues: array[1..MAX_CELL_WRITES, 1..5] of integer;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
	if captureCellWrites then begin
		cellWriteCount := cellWriteCount + 1;
		if cellWriteCount <= MAX_CELL_WRITES then begin
			cellWriteValues[cellWriteCount, 1] := x;
			cellWriteValues[cellWriteCount, 2] := y;
			cellWriteValues[cellWriteCount, 3] := color;
			cellWriteValues[cellWriteCount, 4] := Length(text);
			if Length(text) > 0 then
				cellWriteValues[cellWriteCount, 5] := Ord(text[1])
			else
				cellWriteValues[cellWriteCount, 5] := -1;
		end else
			cellWriteOverflow := true;
	end;
end;
{$F-}
var
	output: text;

procedure BeginCellCapture;
begin
	cellWriteCount := 0;
	cellWriteOverflow := false;
	captureCellWrites := true;
end;

procedure FinishCellCapture(routeId: integer);
var
	i: integer;
begin
	captureCellWrites := false;
	Write(cellOutput, routeId, ' ', cellWriteCount, ' ', Ord(cellWriteOverflow));
	for i := 1 to cellWriteCount do
		if i <= MAX_CELL_WRITES then
			Write(cellOutput, ' ', cellWriteValues[i, 1], ' ', cellWriteValues[i, 2],
				' ', cellWriteValues[i, 3], ' ', cellWriteValues[i, 4], ' ', cellWriteValues[i, 5]);
	WriteLn(cellOutput);
	Flush(cellOutput);
end;

procedure SetupSlime(p1, p2: integer; openMask: byte);
var
	dir, x, y, statId: integer;
begin
	BoardCreate;
	for statId := 1 to MAX_STAT + 1 do begin
		FillChar(Board.Stats[statId], SizeOf(Board.Stats[statId]), 0);
		Board.Stats[statId].Follower := -1;
		Board.Stats[statId].Leader := -1;
	end;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := ElementDefs[E_SLIME].Cycle;
	Board.Stats[1].P1 := p1;
	Board.Stats[1].P2 := p2;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[10][10].Element := E_SLIME;
	Board.Tiles[10][10].Color := $2A;
	for dir := 0 to 3 do begin
		case dir of
			0: begin x := 10; y := 9; end;
			1: begin x := 10; y := 11; end;
			2: begin x := 9; y := 10; end;
		else begin x := 11; y := 10; end;
		end;
		if (openMask and (1 shl dir)) <> 0 then begin
			Board.Tiles[x][y].Element := E_EMPTY;
			Board.Tiles[x][y].Color := $30 + dir;
		end else begin
			Board.Tiles[x][y].Element := E_SOLID;
			Board.Tiles[x][y].Color := $40 + dir;
		end;
	end;
end;

procedure WriteState(caseId: integer);
var
	i, x, y, dir: integer;
begin
	Write(output, caseId, ' ', Board.StatCount);
	for i := 1 to 4 do begin
		if i <= Board.StatCount then begin
			with Board.Stats[i] do
				Write(output, ' ', X, ' ', Y, ' ', Cycle, ' ', P1, ' ', P2,
					' ', Under.Element, ' ', Under.Color);
		end else
			Write(output, ' -1 -1 -1 -1 -1 -1 -1');
	end;
	for dir := -1 to 3 do begin
		case dir of
			-1: begin x := 10; y := 10; end;
			0: begin x := 10; y := 9; end;
			1: begin x := 10; y := 11; end;
			2: begin x := 9; y := 10; end;
		else begin x := 11; y := 10; end;
		end;
		Write(output, ' ', Board.Tiles[x][y].Element, ' ', Board.Tiles[x][y].Color);
	end;
	WriteLn(output);
	Flush(output);
end;

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	New(IoTmpBuf);
	WorldCreate;
	Assign(output, 'SLIMEPRB.OUT');
	Rewrite(output);
	Assign(cellOutput, 'SLIMCE.OUT');
	Rewrite(cellOutput);
	captureCellWrites := false;

	SetupSlime(1, 2, 15);
	BeginCellCapture;
	ElementDefs[E_SLIME].TickProc(1);
	FinishCellCapture(1);
	WriteState(1);

	SetupSlime(2, 2, 15);
	BeginCellCapture;
	ElementDefs[E_SLIME].TickProc(1);
	FinishCellCapture(2);
	WriteState(2);

	SetupSlime(3, 2, 8);
	BeginCellCapture;
	ElementDefs[E_SLIME].TickProc(1);
	FinishCellCapture(3);
	WriteState(3);

	SetupSlime(2, 2, 0);
	BeginCellCapture;
	ElementDefs[E_SLIME].TickProc(1);
	FinishCellCapture(4);
	WriteState(4);

	SetupSlime(2, 2, 3);
	BeginCellCapture;
	ElementDefs[E_SLIME].TickProc(1);
	FinishCellCapture(5);
	BeginCellCapture;
	ElementDefs[E_SLIME].TickProc(2);
	FinishCellCapture(6);
	WriteState(5);

	Close(output);
	Close(cellOutput);
	Dispose(IoTmpBuf);
end.
