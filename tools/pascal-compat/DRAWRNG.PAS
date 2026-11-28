program DrawSurroundingsRandomProbe;
uses Crt, Video, GameVars, Elements, Game;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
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
	Board.StatCount := 1;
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
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	Assign(output, 'DRAWRNG.OUT');
	Rewrite(output);
	for caseIndex := 1 to 7 do begin
		SetupBoard;
		initialSeed := Seeds[caseIndex];
		RandSeed := initialSeed;
		previewDraw := Random(7);
		RandSeed := initialSeed;
		DrawPlayerSurroundings(30, 12, 1);
		WriteLn(output, 'seed-', initialSeed,
			' ', (initialSeed and $FFFF), ' ', ((initialSeed shr 16) and $FFFF),
			' 1 7 ', previewDraw,
			' ', (RandSeed and $FFFF), ' ', ((RandSeed shr 16) and $FFFF),
			' ', Board.Tiles[31][12].Element, ' ', Board.Tiles[31][12].Color,
			' ', Board.Tiles[31][13].Element, ' ', Board.Tiles[31][13].Color);
	end;
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
