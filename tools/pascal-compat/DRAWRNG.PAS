program DrawSurroundingsRandomProbe;
uses Crt, Video, GameVars, Elements, Game;

const
	CellEventCapacity = 512;

type
	TCellEvent = record
		X, Y, Color, Character: integer;
	end;

var
	cellOutput: text;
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
	initialSeed: longint;
	previewDraw: integer;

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
	Close(output);
	Close(cellOutput);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
