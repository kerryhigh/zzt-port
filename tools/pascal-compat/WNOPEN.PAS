program TextWindowOpenProbe;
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
		if cellCaptureCount < 4096 then begin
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

procedure WriteScreen(var screenOutput: text);
begin
	for y := 0 to 24 do begin
		Write(screenOutput, 'open ', y);
		for x := 0 to 79 do begin
			offset := (y * 80 + x) * 2;
			Write(screenOutput, ' ', VideoProbeScreen[offset], ' ', VideoProbeScreen[offset + 1]);
		end;
		WriteLn(screenOutput);
	end;
end;
{$F-}

begin
	TextWindowInitState(state);
	state.Title := 'Restore test';
	TextWindowInit(5, 3, 50, 18);
	VideoWriteText := CaptureWrite;
	VideoProbeEnabled := false;
	cellCaptureEnabled := false;
	ResetVirtualScreen;
	VideoProbeEnabled := true;

	Assign(output, 'WNOPEN.OUT');
	Assign(cellOutput, 'WNOPECE.OUT');
	Assign(screenOutput, 'WNOPESC.OUT');
	Rewrite(output);
	Rewrite(cellOutput);
	Rewrite(screenOutput);
	cellCaptureCount := 0;
	cellCaptureOverflow := false;
	captureCaseLabel := 'open';
	cellCaptureEnabled := true;
	TextWindowDrawOpen(state);
	cellCaptureEnabled := false;
	if cellCaptureOverflow then Halt(5);
	WriteLn(output, 'open ', cellCaptureCount);
	WriteLn(cellOutput, 'END open ', cellCaptureCount);
	WriteScreen(screenOutput);
	Close(output);
	Close(cellOutput);
	Close(screenOutput);
	TextWindowFree(state);
end.
