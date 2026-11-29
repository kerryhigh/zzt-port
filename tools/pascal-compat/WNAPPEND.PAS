program TextWindowAppendProbe;
{$M 32768,0,655360}
uses Crt, Video, TxtWind;
var
	output: text;
	cellOutput: text;
	screenOutput: text;
	cellCaptureEnabled: boolean;
	cellCaptureCount: integer;
	cellCaptureOverflow: boolean;
	captureCaseLabel: string[10];
	x, y, offset: integer;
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
end;

procedure ResetVirtualScreen;
begin
	for y := 0 to 24 do
		for x := 0 to 79 do begin
			offset := (y * 80 + x) * 2;
			VideoProbeScreen[offset] := (x * 17 + y * 7) mod 256;
			VideoProbeScreen[offset + 1] := (x * 3 + y * 5) mod 256;
		end;
end;
{$F-}

procedure RunCase(labelText: string; scenario: integer);
var
	state: TTextWindowState;
	line: TTextWindowLine;
	i, lastByte: integer;
begin
	TextWindowInitState(state);
	state.Title := 'Append test';
	case scenario of
		1: TextWindowAppend(state, '');
		2, 3: begin
			line := '';
			for i := 1 to 48 do
				line := line + Chr(65 + (i mod 26));
			line := line + Chr(128) + Chr(255);
			TextWindowAppend(state, line);
		end;
		4: begin
			TextWindowAppend(state, 'First line');
			TextWindowAppend(state, '$Centered');
			TextWindowAppend(state, 'Last line');
			state.LinePos := 2;
		end;
	end;
	TextWindowInit(5, 3, 50, 18);
	VideoWriteText := CaptureWrite;
	VideoProbeEnabled := true;
	ResetVirtualScreen;
	cellCaptureCount := 0;
	cellCaptureOverflow := false;
	captureCaseLabel := labelText;
	cellCaptureEnabled := true;
	TextWindowDraw(state, false, false);
	cellCaptureEnabled := false;
	VideoProbeEnabled := false;
	if cellCaptureOverflow then Halt(5);
	lastByte := 0;
	if (state.LineCount > 0) and (Length(state.Lines[state.LineCount]^) > 0) then
		lastByte := Ord(state.Lines[state.LineCount]^[Length(state.Lines[state.LineCount]^)]);
	WriteLn(output, labelText, ' ', state.LineCount, ' ', state.LinePos, ' ',
		Length(state.Lines[state.LineCount]^), ' ', lastByte);
	WriteLn(cellOutput, 'END ', labelText, ' ', cellCaptureCount);
	for y := 0 to 24 do begin
		Write(screenOutput, labelText, ' ', y);
		for x := 0 to 79 do begin
			offset := (y * 80 + x) * 2;
			Write(screenOutput, ' ', VideoProbeScreen[offset], ' ', VideoProbeScreen[offset + 1]);
		end;
		WriteLn(screenOutput);
	end;
	TextWindowFree(state);
end;

begin
	VideoWriteText := CaptureWrite;
	VideoProbeEnabled := false;
	Assign(output, 'APPEND.OUT');
	Assign(cellOutput, 'APPENDCE.OUT');
	Assign(screenOutput, 'APPENDSC.OUT');
	Rewrite(output);
	Rewrite(cellOutput);
	Rewrite(screenOutput);
	RunCase('empty', 1);
	RunCase('full50', 2);
	RunCase('over50', 3);
	RunCase('multiple', 4);
	Close(output);
	Close(cellOutput);
	Close(screenOutput);
end.
