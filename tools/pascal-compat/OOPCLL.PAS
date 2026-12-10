program OopPlaceCellProbe;
uses Crt, Video, GameVars, Oop, Game;
const
	MAX_CELL_WRITES = 4;
var
	output: text;
	captureCellWrites: boolean;
	color: integer;
	writeCount: integer;
	writeOverflow: boolean;
	writeX, writeY, writeColor, writeLength, writeCharacter: array[1..MAX_CELL_WRITES] of integer;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;

procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
begin
	if captureCellWrites and (x = 9) and (y = 9) then begin
		writeCount := writeCount + 1;
		if writeCount <= MAX_CELL_WRITES then begin
			writeX[writeCount] := x;
			writeY[writeCount] := y;
			writeColor[writeCount] := color;
			writeLength[writeCount] := Length(text);
			if Length(text) > 0 then
				writeCharacter[writeCount] := Ord(text[1])
			else
				writeCharacter[writeCount] := -1;
		end else
			writeOverflow := true;
	end;
end;
{$F-}

procedure CaptureCase(caseId, targetElement, targetColor, tileElement, tileColor: integer);
var
	i: integer;
	tile: TTile;
begin
	BoardCreate;
	Board.Tiles[10][10].Element := targetElement;
	Board.Tiles[10][10].Color := targetColor;
	tile.Element := tileElement;
	tile.Color := tileColor;
	writeCount := 0;
	writeOverflow := false;
	captureCellWrites := true;
	VideoWriteText := CaptureWrite;
	OopPlaceTileProbe(10, 10, tile);
	VideoWriteText := QuietWrite;
	captureCellWrites := false;
	Write(output, caseId, ' ', writeCount, ' ', Ord(writeOverflow));
	for i := 1 to writeCount do
		if i <= MAX_CELL_WRITES then
			Write(output, ' ', writeX[i], ' ', writeY[i], ' ', writeColor[i], ' ', writeLength[i], ' ', writeCharacter[i]);
	WriteLn(output);
	Flush(output);
end;

begin
	VideoWriteText := QuietWrite;
	WorldCreate;
	Assign(output, 'OOPCLL.OUT');
	Rewrite(output);
	for color := 0 to 255 do
		CaptureCase(color + 1, E_EMPTY, color, E_DOOR, 0);
	CaptureCase(257, E_EMPTY, $2A, E_DOOR, 7);
	CaptureCase(258, E_EMPTY, $2A, E_SOLID, 0);
	CaptureCase(259, E_DOOR, 0, E_DOOR, 0);
	CaptureCase(260, E_DOOR, $2A, E_DOOR, 0);
	CaptureCase(261, E_PLAYER, $2A, E_DOOR, 0);
	Close(output);
end.
