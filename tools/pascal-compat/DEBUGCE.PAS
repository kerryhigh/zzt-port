program GameDebugPromptCellProbe;
uses Crt, Video, GameVars, Elements, Sounds, Game, Input, Oop;

type
	TCellEvent = record
		x, y, color, character: integer;
	end;

var
	output: text;
	i, cellCount: integer;
	captureCells: boolean;
	cellEvents: array[1..16] of TCellEvent;

{$F+}
procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
var
	charIndex: integer;
begin
	if not captureCells or (x >= 60) or (y >= 25) then exit;
	for charIndex := 1 to Length(text) do begin
		Inc(cellCount);
		if cellCount <= 16 then begin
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
	WorldCreate;
	Board.StatCount := 0;
	Board.Stats[0].X := 30;
	Board.Stats[0].Y := 12;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := 0;
	Board.Tiles[30][12].Element := E_PLAYER;
	Board.Tiles[30][12].Color := ElementDefs[E_PLAYER].Color;
	Board.Tiles[30][11].Element := E_SOLID;
	Board.Tiles[30][11].Color := $1E;
	Board.Tiles[30][13].Element := E_BREAKABLE;
	Board.Tiles[30][13].Color := $2D;
	Board.Tiles[29][12].Element := E_WATER;
	Board.Tiles[29][12].Color := $3C;
	Board.Tiles[31][12].Element := E_NORMAL;
	Board.Tiles[31][12].Color := $4B;
	Board.Info.IsDark := false;
	DebugEnabled := false;
	SoundEnabled := false;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';
	SoundBufferPos := 1;
	New(IoTmpBuf);
	cellCount := 0;
	captureCells := true;
	GameDebugPromptSetProbeInput('ZAP');
	GameDebugPrompt;
	captureCells := false;
	Assign(output, 'DEBUGCE.OUT');
	Rewrite(output);
	Write(output, 'events ', cellCount);
	for i := 1 to cellCount do
		if i <= 16 then
			Write(output, ' ', cellEvents[i].x,
				' ', cellEvents[i].y,
				' ', cellEvents[i].color,
				' ', cellEvents[i].character);
	WriteLn(output);
	Close(output);
	WorldUnload;
	Dispose(IoTmpBuf);
end.
