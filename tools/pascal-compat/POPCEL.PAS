program PopupPromptCellProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game, Input, Oop, TxtWind;

type
	TCellEvent = record
		x, y, color, character: integer;
	end;

const
	MAX_CAPTURED_EVENTS = 2048;

var
	output: text;
	captureCells: boolean;
	cellCount, restoreCount, ix, iy, i, tileKind: integer;
	cellEvents: array[1..MAX_CAPTURED_EVENTS] of TCellEvent;

{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
var
	charIndex: integer;
begin
	if not captureCells or (x >= 60) or (y >= 25) then exit;
	for charIndex := 1 to Length(text) do begin
		Inc(cellCount);
		if cellCount <= MAX_CAPTURED_EVENTS then begin
			cellEvents[cellCount].x := x + charIndex - 1;
			cellEvents[cellCount].y := y;
			cellEvents[cellCount].color := color;
			cellEvents[cellCount].character := Ord(text[charIndex]);
		end;
	end;
end;
{$F-}

begin
	captureCells := false;
	cellCount := 0;
	VideoWriteText := CaptureWrite;
	VideoMonochrome := false;
	New(IoTmpBuf);
	WorldCreate;
	TextWindowInit(5, 3, 50, 18);
	Board.Info.IsDark := false;
	for iy := 19 to 24 do
		for ix := 4 to 54 do begin
			tileKind := (ix + iy) mod 4;
			case tileKind of
				0: begin
					Board.Tiles[ix][iy].Element := E_EMPTY;
					Board.Tiles[ix][iy].Color := $62;
				end;
				1: begin
					Board.Tiles[ix][iy].Element := E_NORMAL;
					Board.Tiles[ix][iy].Color := $4E;
				end;
				2: begin
					Board.Tiles[ix][iy].Element := E_TEXT_RED;
					Board.Tiles[ix][iy].Color := Ord('A') + (ix mod 26);
				end;
				3: begin
					Board.Tiles[ix][iy].Element := E_TEXT_WHITE;
					Board.Tiles[ix][iy].Color := Ord('a') + (iy mod 26);
				end;
			end;
		end;

	cellCount := 0;
	captureCells := true;
	GameDebugPromptSetProbeInput('N');
	PopupPromptString('New title for board:', Board.Name);
	captureCells := false;
	restoreCount := 6 * (TextWindowWidth + 1);
	Assign(output, 'POPCEL.OUT');
	Rewrite(output);
	Write(output, 'trace ', cellCount, ' restore ', restoreCount);
	for i := 1 to cellCount do
		if i <= MAX_CAPTURED_EVENTS then
			Write(output, ' ', cellEvents[i].x,
				' ', cellEvents[i].y,
				' ', cellEvents[i].color,
				' ', cellEvents[i].character);
	WriteLn(output);
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
