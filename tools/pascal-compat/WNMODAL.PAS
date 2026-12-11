program TextWindowModalProbe;
{$M 32768,0,655360}
uses Crt, Video, Input, TxtWind;
var
	output: text;
	cellOutput: text;
	screenOutput: text;
	cellCaptureEnabled: boolean;
	cellCaptureCount: integer;
	cellCaptureOverflow: boolean;
	captureCaseLabel: string[10];
	x, y, offset: integer;
	state: TTextWindowState;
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
		if cellCaptureCount < 20000 then begin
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

procedure WriteScreen(labelText: string);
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
{$F-}

procedure RunCase(labelText, hyperlinkLine: string; hyperlinkAsSelect: boolean);
begin
	TextWindowInitState(state);
	state.Title := 'Label test';
	TextWindowAppend(state, hyperlinkLine);
	TextWindowAppend(state, ':MiXeD;Target');
	TextWindowAppend(state, ':PrefixRoom;Prefix target');
	TextWindowInit(5, 3, 50, 18);
	VideoWriteText := CaptureWrite;
	VideoProbeEnabled := false;
	ResetVirtualScreen;
	VideoProbeEnabled := true;
	TextWindowProbeInputEnabled := true;
	TextWindowProbeInputStep := 0;
	cellCaptureCount := 0;
	cellCaptureOverflow := false;
	captureCaseLabel := labelText;
	cellCaptureEnabled := true;
	TextWindowDrawOpen(state);
	TextWindowSelect(state, hyperlinkAsSelect, false);
	TextWindowDrawClose(state);
	cellCaptureEnabled := false;
	VideoProbeEnabled := false;
	TextWindowProbeInputEnabled := false;
	if cellCaptureOverflow then Halt(5);
	Write(output, labelText, ' ', state.LinePos, ' ', Ord(TextWindowRejected), ' ',
		Ord(InputKeyPressed), ' ', Length(state.Hyperlink), ' ');
	if state.Hyperlink = '' then
		WriteLn(output, '-')
	else
		WriteLn(output, state.Hyperlink);
	WriteLn(cellOutput, 'END ', labelText, ' ', cellCaptureCount);
	WriteScreen(labelText);
	TextWindowFree(state);
end;

begin
	VideoWriteText := CaptureWrite;
	VideoProbeEnabled := false;
	Assign(output, 'MODAL.OUT');
	Assign(cellOutput, 'MODALCE.OUT');
	Assign(screenOutput, 'MODALSC.OUT');
	Rewrite(output);
	Rewrite(cellOutput);
	Rewrite(screenOutput);
	RunCase('mixed', '!mIxEd;Open section', false);
	RunCase('prefix', '!prefix;Open section', false);
	RunCase('missing', '!absent;Open section', false);
	RunCase('select', '!mIxEd;Open section', true);
	Close(output);
	Close(cellOutput);
	Close(screenOutput);
end.
