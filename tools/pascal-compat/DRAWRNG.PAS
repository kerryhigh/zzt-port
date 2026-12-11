program DrawSurroundingsRandomProbe;
uses Crt, Video, GameVars, Elements, Game, Sounds;

const
	CellEventCapacity = 512;
	BombDamageStateFieldCount = 37;

type
	TCellEvent = record
		X, Y, Color, Character: integer;
	end;

var
	cellOutput: text;
	positionOutput: file of integer;
	cellWriteEvents: array[1 .. CellEventCapacity] of TCellEvent;
	cellWriteCount: integer;
	cellWriteOverflow: boolean;
	cellCaptureEnabled: boolean;

{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
var
	charIndex, cellX: integer;
begin
	if not cellCaptureEnabled then Exit;
	for charIndex := 1 to Length(text) do begin
		cellX := x + charIndex - 1;
		if (cellX >= 0) and (cellX < 60) and (y < 25) then begin
			if cellWriteCount < CellEventCapacity then begin
				cellWriteCount := cellWriteCount + 1;
				cellWriteEvents[cellWriteCount].X := cellX;
				cellWriteEvents[cellWriteCount].Y := y;
				cellWriteEvents[cellWriteCount].Color := color;
				cellWriteEvents[cellWriteCount].Character := Ord(text[charIndex]);
			end else
				cellWriteOverflow := true;
		end;
	end;
end;
{$F-}

const
	Seeds: array[1..7] of longint = (0, 1, 2, 3, 4, 5, 7);

var
	output: text;
	caseIndex: integer;
	ix, iy: integer;
	positionX, positionY, eventIndex: integer;
	phaseTwoMinX, phaseTwoMaxX, phaseTwoMinY, phaseTwoMaxY: integer;
	initialSeed: longint;
	previewDraw: integer;
	bombPositionOutput: file of integer;
	phaseTwoMatrixOutput: file of integer;

procedure WritePositionInteger(value: integer);
var
	recordValue: integer;
begin
	recordValue := value;
	Write(positionOutput, recordValue);
end;

procedure WriteBombPositionInteger(value: integer);
var
	recordValue: integer;
begin
	recordValue := value;
	Write(bombPositionOutput, recordValue);
end;

procedure WritePhaseTwoInteger(value: integer);
var
	recordValue: integer;
begin
	recordValue := value;
	Write(phaseTwoMatrixOutput, recordValue);
end;

procedure WriteBombDamageState(x, y: integer);
var
	stateIndex, stateMessageLength, stateSoundLength: integer;
begin
	WriteBombPositionInteger(World.Info.Health);
	WriteBombPositionInteger(World.Info.BoardTimeSec);
	WriteBombPositionInteger(Board.StatCount);
	stateMessageLength := Length(Board.Info.Message);
	WriteBombPositionInteger(stateMessageLength);
	for stateIndex := 1 to 5 do
		if stateIndex <= stateMessageLength then
			WriteBombPositionInteger(Ord(Board.Info.Message[stateIndex]))
		else
			WriteBombPositionInteger(-1);
	WriteBombPositionInteger(Board.Stats[0].X);
	WriteBombPositionInteger(Board.Stats[0].Y);
	WriteBombPositionInteger(Board.Tiles[x][y].Element);
	WriteBombPositionInteger(Board.Tiles[x][y].Color);
	WriteBombPositionInteger(Board.Tiles[0][0].Element);
	WriteBombPositionInteger(Board.Tiles[0][0].Color);
	if Board.StatCount >= 1 then begin
		WriteBombPositionInteger(Board.Stats[Board.StatCount].X);
		WriteBombPositionInteger(Board.Stats[Board.StatCount].Y);
		WriteBombPositionInteger(Board.Stats[Board.StatCount].Cycle);
		WriteBombPositionInteger(Board.Stats[Board.StatCount].P1);
		WriteBombPositionInteger(Board.Stats[Board.StatCount].P2);
		WriteBombPositionInteger(Board.Stats[Board.StatCount].P3);
		WriteBombPositionInteger(Board.Stats[Board.StatCount].StepX);
		WriteBombPositionInteger(Board.Stats[Board.StatCount].StepY);
		WriteBombPositionInteger(Board.Stats[Board.StatCount].Follower);
		WriteBombPositionInteger(Board.Stats[Board.StatCount].Leader);
		WriteBombPositionInteger(Board.Stats[Board.StatCount].Under.Element);
		WriteBombPositionInteger(Board.Stats[Board.StatCount].Under.Color);
	end else
		for stateIndex := 1 to 12 do WriteBombPositionInteger(-1);
	WriteBombPositionInteger(SoundCurrentPriority);
	stateSoundLength := Length(SoundBuffer);
	WriteBombPositionInteger(stateSoundLength);
	for stateIndex := 1 to 8 do
		if stateIndex <= stateSoundLength then
			WriteBombPositionInteger(Ord(SoundBuffer[stateIndex]))
		else
			WriteBombPositionInteger(-1);
end;

procedure SetupBoard;
begin
	BoardCreate;
	for ix := 1 to BOARD_WIDTH do
		for iy := 1 to BOARD_HEIGHT do begin
			Board.Tiles[ix][iy].Element := E_SOLID;
			Board.Tiles[ix][iy].Color := $17;
		end;
	Board.StatCount := 0;
	Board.Stats[0].X := 30;
	Board.Stats[0].Y := 12;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $70;
	Board.Tiles[30][12].Element := E_PLAYER;
	Board.Tiles[30][12].Color := ElementDefs[E_PLAYER].Color;
	Board.Tiles[31][12].Element := E_EMPTY;
	Board.Tiles[31][12].Color := $70;
	Board.Tiles[31][13].Element := E_SOLID;
	Board.Tiles[31][13].Color := $5A;
end;

procedure SetupPhaseTwoBoard(originX, originY: integer);
var
	cellKind: integer;
begin
	BoardCreate;
	for ix := 1 to BOARD_WIDTH do
		for iy := 1 to BOARD_HEIGHT do begin
			cellKind := (ix * 3 + iy * 5) mod 4;
			if cellKind = 0 then
				Board.Tiles[ix][iy].Element := E_BREAKABLE
			else if cellKind = 1 then
				Board.Tiles[ix][iy].Element := E_EMPTY
			else
				Board.Tiles[ix][iy].Element := E_SOLID;
			Board.Tiles[ix][iy].Color := (ix * 13 + iy * 7) mod 256;
		end;
	Board.StatCount := 0;
	Board.Stats[0].X := originX;
	Board.Stats[0].Y := originY;
	Board.Stats[0].Under.Element := Board.Tiles[originX][originY].Element;
	Board.Stats[0].Under.Color := Board.Tiles[originX][originY].Color;
	Board.Tiles[originX][originY].Element := E_PLAYER;
	Board.Tiles[originX][originY].Color := ElementDefs[E_PLAYER].Color;
end;

begin
	New(IoTmpBuf);
	VideoWriteText := CaptureWrite;
	cellCaptureEnabled := false;
	TickSpeed := 4;
	WorldCreate;
	Assign(output, 'DRAWRNG.OUT');
	Rewrite(output);
	Assign(cellOutput, 'DRAWCEL.OUT');
	Rewrite(cellOutput);
	Assign(positionOutput, 'DRAWPOS.BIN');
	Rewrite(positionOutput);
	Assign(bombPositionOutput, 'DRAWBOM.BIN');
	Rewrite(bombPositionOutput);
	Assign(phaseTwoMatrixOutput, 'DRAWPH2M.BIN');
	Rewrite(phaseTwoMatrixOutput);
	for caseIndex := 1 to 7 do begin
		SetupBoard;
		initialSeed := Seeds[caseIndex];
		RandSeed := initialSeed;
		previewDraw := Random(7);
		RandSeed := initialSeed;
		cellWriteCount := 0;
		cellWriteOverflow := false;
		cellCaptureEnabled := true;
		DrawPlayerSurroundings(30, 12, 1);
		cellCaptureEnabled := false;
		WriteLn(output, 'seed-', initialSeed,
			' ', (initialSeed and $FFFF), ' ', ((initialSeed shr 16) and $FFFF),
			' 1 7 ', previewDraw,
			' ', (RandSeed and $FFFF), ' ', ((RandSeed shr 16) and $FFFF),
			' ', Board.Tiles[31][12].Element, ' ', Board.Tiles[31][12].Color,
			' ', Board.Tiles[31][13].Element, ' ', Board.Tiles[31][13].Color);
		Write(cellOutput, 'seed-', initialSeed, ' ', cellWriteCount,
			' ', Ord(cellWriteOverflow));
		for ix := 1 to cellWriteCount do
			with cellWriteEvents[ix] do
				Write(cellOutput, ' ', X, ' ', Y, ' ', Color, ' ', Character);
		WriteLn(cellOutput);
	end;
	for positionX := 1 to BOARD_WIDTH do
		for positionY := 1 to BOARD_HEIGHT do begin
			SetupBoard;
			Board.Tiles[30][12].Element := E_SOLID;
			Board.Tiles[30][12].Color := $17;
			Board.Stats[0].X := positionX;
			Board.Stats[0].Y := positionY;
			Board.Tiles[positionX][positionY].Element := E_PLAYER;
			Board.Tiles[positionX][positionY].Color := ElementDefs[E_PLAYER].Color;
			cellWriteCount := 0;
			cellWriteOverflow := false;
			cellCaptureEnabled := true;
			DrawPlayerSurroundings(positionX, positionY, 0);
			cellCaptureEnabled := false;
			WritePositionInteger(positionX);
			WritePositionInteger(positionY);
			WritePositionInteger(cellWriteCount);
			WritePositionInteger(Ord(cellWriteOverflow));
			for eventIndex := 1 to cellWriteCount do
				with cellWriteEvents[eventIndex] do begin
					WritePositionInteger(X);
					WritePositionInteger(Y);
					WritePositionInteger(Color);
					WritePositionInteger(Character);
				end;
		end;
	for positionX := 1 to BOARD_WIDTH do
		for positionY := 1 to BOARD_HEIGHT do begin
			SetupBoard;
			Board.Tiles[30][12].Element := E_SOLID;
			Board.Tiles[30][12].Color := $17;
			Board.Stats[0].X := positionX;
			Board.Stats[0].Y := positionY;
			Board.Tiles[positionX][positionY].Element := E_PLAYER;
			Board.Tiles[positionX][positionY].Color := ElementDefs[E_PLAYER].Color;
			World.Info.Health := 100;
			RandSeed := 0;
			cellWriteCount := 0;
			cellWriteOverflow := false;
			cellCaptureEnabled := true;
			DrawPlayerSurroundings(positionX, positionY, 1);
			cellCaptureEnabled := false;
			WriteBombPositionInteger(positionX);
			WriteBombPositionInteger(positionY);
			WriteBombPositionInteger(cellWriteCount);
			WriteBombPositionInteger(Ord(cellWriteOverflow));
			WriteBombPositionInteger(RandSeed and $FFFF);
			WriteBombPositionInteger((RandSeed shr 16) and $FFFF);
			WriteBombPositionInteger(Board.Tiles[31][12].Element);
			WriteBombPositionInteger(Board.Tiles[31][12].Color);
			for eventIndex := 1 to cellWriteCount do
				with cellWriteEvents[eventIndex] do begin
					WriteBombPositionInteger(X);
					WriteBombPositionInteger(Y);
					WriteBombPositionInteger(Color);
					WriteBombPositionInteger(Character);
				end;
			WriteBombDamageState(positionX, positionY);
		end;
	for positionX := 1 to BOARD_WIDTH do
		for positionY := 1 to BOARD_HEIGHT do begin
			SetupPhaseTwoBoard(positionX, positionY);
			RandSeed := 0;
			cellWriteCount := 0;
			cellWriteOverflow := false;
			cellCaptureEnabled := true;
			DrawPlayerSurroundings(positionX, positionY, 2);
			cellCaptureEnabled := false;
			phaseTwoMinX := positionX - TORCH_DX - 1;
			phaseTwoMaxX := positionX + TORCH_DX + 1;
			phaseTwoMinY := positionY - TORCH_DY - 1;
			phaseTwoMaxY := positionY + TORCH_DY + 1;
			if phaseTwoMinX < 1 then phaseTwoMinX := 1;
			if phaseTwoMaxX > BOARD_WIDTH then phaseTwoMaxX := BOARD_WIDTH;
			if phaseTwoMinY < 1 then phaseTwoMinY := 1;
			if phaseTwoMaxY > BOARD_HEIGHT then phaseTwoMaxY := BOARD_HEIGHT;
			WritePhaseTwoInteger(positionX);
			WritePhaseTwoInteger(positionY);
			WritePhaseTwoInteger(cellWriteCount);
			WritePhaseTwoInteger(Ord(cellWriteOverflow));
			WritePhaseTwoInteger(RandSeed and $FFFF);
			WritePhaseTwoInteger((RandSeed shr 16) and $FFFF);
			WritePhaseTwoInteger((phaseTwoMaxX - phaseTwoMinX + 1) * (phaseTwoMaxY - phaseTwoMinY + 1));
			for eventIndex := 1 to cellWriteCount do
				with cellWriteEvents[eventIndex] do begin
					WritePhaseTwoInteger(X);
					WritePhaseTwoInteger(Y);
					WritePhaseTwoInteger(Color);
					WritePhaseTwoInteger(Character);
				end;
			for ix := phaseTwoMinX to phaseTwoMaxX do
				for iy := phaseTwoMinY to phaseTwoMaxY do begin
					WritePhaseTwoInteger(Board.Tiles[ix][iy].Element);
					WritePhaseTwoInteger(Board.Tiles[ix][iy].Color);
				end;
		end;
	Close(output);
	Close(cellOutput);
	Close(positionOutput);
	Close(bombPositionOutput);
	Close(phaseTwoMatrixOutput);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
