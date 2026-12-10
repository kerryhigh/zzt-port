program ScrollCellProbe;
uses Crt, Video, GameVars, Elements, Game;
const
	MAX_SCROLL_CELL_WRITES = 4;
var
	scrollCellOutput: text;
	captureScrollCellWrites: boolean;
	scrollCellCase: integer;
	scrollCellWriteCount: integer;
	scrollCellWriteOverflow: boolean;
	scrollCellWriteValues: array[1..MAX_SCROLL_CELL_WRITES, 1..5] of integer;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
	{ BoardDrawTile(10, 10) writes the game cell at screen coordinate (9, 9). }
	if captureScrollCellWrites and (x = 9) and (y = 9) then begin
		scrollCellWriteCount := scrollCellWriteCount + 1;
		if scrollCellWriteCount <= MAX_SCROLL_CELL_WRITES then begin
			scrollCellWriteValues[scrollCellWriteCount, 1] := x;
			scrollCellWriteValues[scrollCellWriteCount, 2] := y;
			scrollCellWriteValues[scrollCellWriteCount, 3] := color;
			scrollCellWriteValues[scrollCellWriteCount, 4] := Length(text);
			if Length(text) > 0 then
				scrollCellWriteValues[scrollCellWriteCount, 5] := Ord(text[1])
			else
				scrollCellWriteValues[scrollCellWriteCount, 5] := -1;
		end else
			scrollCellWriteOverflow := true;
	end;
end;
{$F-}
var
	output: text;
	colorValue: integer;

procedure BeginScrollCellCapture;
begin
	Inc(scrollCellCase);
	scrollCellWriteCount := 0;
	scrollCellWriteOverflow := false;
	captureScrollCellWrites := true;
end;

procedure FinishScrollCellCapture;
var
	i: integer;
begin
	captureScrollCellWrites := false;
	Write(scrollCellOutput, scrollCellCase, ' ', scrollCellWriteCount, ' ', Ord(scrollCellWriteOverflow));
	for i := 1 to scrollCellWriteCount do
		if i <= MAX_SCROLL_CELL_WRITES then
			Write(scrollCellOutput, ' ', scrollCellWriteValues[i, 1], ' ', scrollCellWriteValues[i, 2],
				' ', scrollCellWriteValues[i, 3], ' ', scrollCellWriteValues[i, 4], ' ', scrollCellWriteValues[i, 5]);
	WriteLn(scrollCellOutput);
	Flush(scrollCellOutput);
end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	TickTimeDuration := TickSpeed * 2;
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Tiles[10][10].Element := E_SCROLL;
	Assign(output, 'SCROLLTK.OUT');
	Rewrite(output);
	Assign(scrollCellOutput, 'SCRLCE.OUT');
	Rewrite(scrollCellOutput);
	scrollCellCase := 0;
	captureScrollCellWrites := false;
	for colorValue := 0 to 255 do begin
		Board.Tiles[10][10].Color := colorValue;
		BeginScrollCellCapture;
		ElementDefs[E_SCROLL].TickProc(1);
		FinishScrollCellCapture;
		WriteLn(output, colorValue, ' ', Board.Tiles[10][10].Color);
	end;
	Close(output);
	Close(scrollCellOutput);
end.
