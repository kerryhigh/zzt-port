program TextWindowLineBranchesProbe;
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

procedure WriteScreen(var screenOutput: text; labelText: string);
begin
	for y := 0 to 24 do begin
		Write(screenOutput, labelText, ' ', y);
		for x := 0 to 79 do begin
			offset := (y * 80 + x) * 2;
			Write(screenOutput, ' ', VideoProbeScreen[offset], ' ', VideoProbeScreen[offset + 1]);
		end;
		WriteLn(screenOutput);
	end;
end;

procedure RunCase(labelText: string; scenario: integer);
var
	state: TTextWindowState;
	withoutFormatting, viewingFile: boolean;
begin
	TextWindowInitState(state);
	state.Title := 'Line test';
	TextWindowAppend(state, '!Open;Leave');
	TextWindowAppend(state, ':Topic;Explanation');
	TextWindowInit(5, 3, 50, 18);
	withoutFormatting := scenario = 0;
	viewingFile := scenario = 2;
	if scenario = 1 then state.LinePos := 1;
	VideoWriteText := CaptureWrite;
	VideoProbeEnabled := false;
	ResetVirtualScreen;
	VideoProbeEnabled := true;
	cellCaptureCount := 0;
	cellCaptureOverflow := false;
	captureCaseLabel := labelText;
	cellCaptureEnabled := true;
	TextWindowDraw(state, withoutFormatting, viewingFile);
	cellCaptureEnabled := false;
	if cellCaptureOverflow then Halt(5);
	WriteLn(output, labelText, ' ', state.LineCount, ' ', state.LinePos,
		' ', Ord(withoutFormatting), ' ', Ord(viewingFile), ' ', cellCaptureCount);
	WriteLn(cellOutput, 'END ', labelText, ' ', cellCaptureCount);
	WriteScreen(screenOutput, labelText);
	TextWindowFree(state);
end;
{$F-}

begin
	VideoWriteText := CaptureWrite;
	VideoProbeEnabled := false;
	Assign(output, 'WNLINE.OUT');
	Assign(cellOutput, 'WNLICE.OUT');
	Assign(screenOutput, 'WNLISC.OUT');
	Rewrite(output);
	Rewrite(cellOutput);
	Rewrite(screenOutput);
	RunCase('raw', 0);
	RunCase('formatted', 1);
	RunCase('view', 2);
	Close(output);
	Close(cellOutput);
	Close(screenOutput);
end.
