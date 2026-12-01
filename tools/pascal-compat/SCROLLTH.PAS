program ScrollTouchTitleProbe;
{$M 32768,0,655360}
uses Crt, Video, GameVars, Elements, Game, Sounds, TxtWind;
var
	output: text;
	cellOutput: text;
	screenOutput: text;
	capturedTitle: string[50];
	capturedLines: array[1 .. 2] of string[50];
	titleWriteCount: integer;
	lineCaptureCount: integer;
	cellCaptureCount: integer;
	cellCaptureOverflow: boolean;
	cellCaptureEnabled: boolean;
	screenRestoreMismatch: boolean;
	captureCaseLabel: string[10];
	initialScreen: array[0 .. 3999] of byte;
	deltaX, deltaY: integer;
	script: string[255];
{$F+}
procedure CaptureCell(x, y, color, ch: byte);
var
	offset: integer;
begin
	if (x < 80) and (y < 25) then begin
		offset := (y * 80 + x) * 2;
		VideoProbeScreen[offset] := ch;
		VideoProbeScreen[offset + 1] := color;
	end;
	if cellCaptureEnabled
		and (x >= TextWindowX) and (x < TextWindowX + TextWindowWidth)
		and (y >= TextWindowY) and (y <= TextWindowY + TextWindowHeight) then begin
		if cellCaptureCount < 8192 then begin
			cellCaptureCount := cellCaptureCount + 1;
			WriteLn(cellOutput, captureCaseLabel, ' ', x, ' ', y, ' ', color, ' ', ch);
		end else
			cellCaptureOverflow := true;
	end;
end;

procedure CaptureWrite(x, y, color: byte; text: TVideoLine);
var
	i: integer;
begin
	for i := 1 to Length(text) do
		CaptureCell(x + i - 1, y, color, Ord(text[i]));
	if (y = TextWindowY + 1) and (color = $1E) and (Length(text) <> 0) then begin
		capturedTitle := text;
		titleWriteCount := titleWriteCount + 1;
	end;
	if (x = TextWindowX + 4) and (y > TextWindowY + 3)
		and (color = $1E) and (Length(text) <> 0) then begin
		lineCaptureCount := lineCaptureCount + 1;
		if lineCaptureCount <= 2 then
			capturedLines[lineCaptureCount] := text;
	end;
end;

procedure ResetVirtualScreen;
var
	x, y, offset: integer;
begin
	for y := 0 to 24 do
		for x := 0 to 79 do begin
			offset := (y * 80 + x) * 2;
			VideoProbeScreen[offset] := (x * 17 + y * 7) mod 256;
			VideoProbeScreen[offset + 1] := (x * 3 + y * 5) mod 256;
		end;
	Move(VideoProbeScreen, initialScreen, SizeOf(VideoProbeScreen));
end;

procedure WriteCaptureFiles(labelText: string);
var
	x, y, offset: integer;
begin
	if cellCaptureOverflow then Halt(5);
	WriteLn(cellOutput, 'END ', labelText, ' ', cellCaptureCount);
	for y := 0 to 24 do begin
		Write(screenOutput, labelText, ' ', y);
		for x := 0 to 79 do begin
			offset := (y * 80 + x) * 2;
			Write(screenOutput, ' ', VideoProbeScreen[offset], ' ', VideoProbeScreen[offset + 1]);
		end;
		WriteLn(screenOutput);
	end;
	for y := TextWindowY to TextWindowY + TextWindowHeight do
		for x := TextWindowX to TextWindowX + TextWindowWidth - 1 do begin
			offset := (y * 80 + x) * 2;
			if (VideoProbeScreen[offset] <> initialScreen[offset])
				or (VideoProbeScreen[offset + 1] <> initialScreen[offset + 1]) then
				screenRestoreMismatch := true;
		end;
end;
{$F-}
procedure RunCase(labelText: string; scriptText: string);
var
	charIndex: integer;
	lineIndex: integer;
	soundIndex: integer;
	capturedSoundPriority: integer;
	capturedSoundPlaying: integer;
	capturedSoundBufferPos: integer;
	capturedSoundDurationMultiplier: integer;
	capturedSoundDurationCounter: integer;
	capturedSoundLength: integer;
	capturedSoundBytes: array[1 .. 255] of integer;
begin
	WorldCreate;
	SoundEnabled := false;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';
	SoundBufferPos := 1;
	SoundDurationMultiplier := 1;
	SoundDurationCounter := 1;
	VideoWriteText := CaptureWrite;
	VideoProbeEnabled := true;
	TextWindowInit(5, 3, 50, 18);
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 0;
	Board.Stats[1].DataPos := 0;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	script := scriptText;
	GetMem(Board.Stats[1].Data, Length(script));
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
	Board.Tiles[10][10].Element := E_SCROLL;
	Board.Tiles[10][10].Color := $1F;
	CurrentStatTicked := 0;
	TextWindowProbeAutoEscape := true;
	capturedTitle := '';
	titleWriteCount := 0;
	lineCaptureCount := 0;
	capturedLines[1] := '';
	capturedLines[2] := '';
	deltaX := 2;
	deltaY := -1;
	ResetVirtualScreen;
	cellCaptureCount := 0;
	cellCaptureOverflow := false;
	captureCaseLabel := labelText;
	cellCaptureEnabled := true;
	ElementDefs[E_SCROLL].TouchProc(10, 10, 0, deltaX, deltaY);
	capturedSoundPriority := SoundCurrentPriority;
	capturedSoundPlaying := Ord(SoundIsPlaying);
	capturedSoundBufferPos := SoundBufferPos;
	capturedSoundDurationMultiplier := SoundDurationMultiplier;
	capturedSoundDurationCounter := SoundDurationCounter;
	capturedSoundLength := Length(SoundBuffer);
	for soundIndex := 1 to 255 do begin
		if soundIndex <= capturedSoundLength then
			capturedSoundBytes[soundIndex] := Ord(SoundBuffer[soundIndex])
		else
			capturedSoundBytes[soundIndex] := -1;
	end;
	cellCaptureEnabled := false;
	VideoProbeEnabled := false;
	if titleWriteCount = 0 then Halt(2);
	if lineCaptureCount <> 2 then Halt(3);
	Write(output, labelText, ' ', Length(capturedTitle));
	for charIndex := 1 to Length(capturedTitle) do
		Write(output, ' ', Ord(capturedTitle[charIndex]));
	Write(output, ' ', lineCaptureCount);
	for lineIndex := 1 to lineCaptureCount do begin
		Write(output, ' ', Length(capturedLines[lineIndex]));
		for charIndex := 1 to Length(capturedLines[lineIndex]) do
			Write(output, ' ', Ord(capturedLines[lineIndex][charIndex]));
	end;
	Write(output, ' ', titleWriteCount, ' ', Board.StatCount, ' ',
		Board.Tiles[10][10].Element, ' ', deltaX, ' ', deltaY, ' ',
		capturedSoundPriority, ' ', capturedSoundPlaying, ' ', capturedSoundBufferPos, ' ',
		capturedSoundDurationMultiplier, ' ', capturedSoundDurationCounter, ' ', capturedSoundLength);
	for soundIndex := 1 to 255 do begin
		Write(output, ' ', capturedSoundBytes[soundIndex]);
	end;
	WriteLn(output);
	WriteCaptureFiles(labelText);
end;

begin
	VideoWriteText := CaptureWrite;
	VideoProbeEnabled := false;
	TextWindowInit(14, 4, 50, 16);
	TickSpeed := 4;
	New(IoTmpBuf);
	SoundEnabled := false;
	SoundBlockQueueing := false;
	SoundCurrentPriority := -1;
	SoundIsPlaying := false;
	SoundBuffer := '';
	SoundBufferPos := 1;
	SoundDurationMultiplier := 1;
	SoundDurationCounter := 1;
	{ Keep DOS timer input from racing direct callback-queue captures. }
	SoundUninstall;
	screenRestoreMismatch := false;
	Assign(output, 'SCROLLTH.OUT');
	Assign(cellOutput, 'SCROLLCE.OUT');
	Assign(screenOutput, 'SCROLLSC.OUT');
	Rewrite(output);
	Rewrite(cellOutput);
	Rewrite(screenOutput);
	RunCase('default', 'First line'#13'Second line'#13);
	RunCase('override', '@Scroll custom title'#13'First line'#13'Second line'#13);
	Close(output);
	Close(cellOutput);
	Close(screenOutput);
	if screenRestoreMismatch then Halt(6);
	Dispose(IoTmpBuf);
end.
