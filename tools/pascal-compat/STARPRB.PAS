program StarPrb;
uses Crt, Video, GameVars, Elements, Game;
var
	output: text;
	captureCell: boolean;
	cellWriteCount, cellWriteStoredCount: integer;
	cellWriteOverflow: boolean;
	cellWriteX, cellWriteY, cellWriteColor, cellWriteCharacter: array[1..8] of byte;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
	if captureCell then begin
		cellWriteCount := cellWriteCount + 1;
		if cellWriteStoredCount < 8 then begin
			cellWriteStoredCount := cellWriteStoredCount + 1;
			cellWriteX[cellWriteStoredCount] := x;
			cellWriteY[cellWriteStoredCount] := y;
			cellWriteColor[cellWriteStoredCount] := color;
			if Length(text) > 0 then
				cellWriteCharacter[cellWriteStoredCount] := Ord(text[1])
			else
				cellWriteCharacter[cellWriteStoredCount] := 0;
		end else
			cellWriteOverflow := true;
	end;
end;
{$F-}

procedure WriteCellEvents(caseName: string);
var
	i: integer;
begin
	Write(output, caseName, ' ', cellWriteCount, ' ', Ord(cellWriteOverflow));
	for i := 1 to cellWriteStoredCount do
		Write(output, ' ', cellWriteX[i], ' ', cellWriteY[i], ' ',
			cellWriteColor[i], ' ', cellWriteCharacter[i]);
	WriteLn(output);
end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	captureCell := false;
	TickSpeed := 4;
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[0].X := 13;
	Board.Stats[0].Y := 10;
	Board.Tiles[13][10].Element := E_PLAYER;
	Board.Tiles[13][10].Color := ElementDefs[E_PLAYER].Color;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].P2 := 4;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[10][10].Element := E_STAR;
	Board.Tiles[10][10].Color := ElementDefs[E_STAR].Color;
	Board.Tiles[11][10].Element := E_WATER;
	Board.Tiles[11][10].Color := $13;
	World.Info.EnergizerTicks := 0;
	RandSeed := 0;
	Assign(output, 'STARPRB.OUT');
	Rewrite(output);
	captureCell := true;
	cellWriteCount := 0;
	cellWriteStoredCount := 0;
	cellWriteOverflow := false;
	ElementDefs[E_STAR].TickProc(1);
	captureCell := false;
	WriteLn(output, 'tick1 p2 ', Board.Stats[1].P2,
		' pos ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' step ', Board.Stats[1].StepX, ' ', Board.Stats[1].StepY,
		' under ', Board.Stats[1].Under.Element, ' ', Board.Stats[1].Under.Color,
		' tiles ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' count ', Board.StatCount, ' seed ', RandSeed);
	WriteCellEvents('star-tick1-cell');
	ElementDefs[E_STAR].TickProc(1);
	WriteLn(output, 'tick2 p2 ', Board.Stats[1].P2,
		' pos ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' step ', Board.Stats[1].StepX, ' ', Board.Stats[1].StepY,
		' under ', Board.Stats[1].Under.Element, ' ', Board.Stats[1].Under.Color,
		' tiles ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' count ', Board.StatCount, ' seed ', RandSeed);
	captureCell := true;
	cellWriteCount := 0;
	cellWriteStoredCount := 0;
	cellWriteOverflow := false;
	ElementDefs[E_STAR].TickProc(1);
	captureCell := false;
	WriteLn(output, 'tick3 p2 ', Board.Stats[1].P2,
		' pos ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' step ', Board.Stats[1].StepX, ' ', Board.Stats[1].StepY,
		' under ', Board.Stats[1].Under.Element, ' ', Board.Stats[1].Under.Color,
		' tiles ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' count ', Board.StatCount, ' seed ', RandSeed);
	WriteCellEvents('star-tick3-cell');
	ElementDefs[E_STAR].TickProc(1);
	WriteLn(output, 'tick4 count ', Board.StatCount,
		' tiles ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' seed ', RandSeed);
	Close(output);
end.
