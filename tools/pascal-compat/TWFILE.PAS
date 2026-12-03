program TextWindowOpenFileProbe;
uses Crt, TxtWind;

var
	outputFile: file;
	state: TTextWindowState;
	captureBuffer: array[0..4095] of byte;
	captureLength: integer;
	i, j, lineCount: integer;

procedure CaptureByte(value: byte);
begin
	captureBuffer[captureLength] := value;
	Inc(captureLength);
end;

procedure Capture(caseId: integer; filename: TTextWindowLine);
begin
	TextWindowOpenFile(filename, state);
	captureLength := 0;
	CaptureByte(caseId);
	lineCount := state.LineCount;
	CaptureByte(lineCount and $FF);
	CaptureByte((lineCount shr 8) and $FF);
	for i := 1 to state.LineCount do begin
		CaptureByte(Length(state.Lines[i]^));
		for j := 1 to Length(state.Lines[i]^) do
			CaptureByte(Ord(state.Lines[i]^[j]));
	end;
	BlockWrite(outputFile, captureBuffer, captureLength);
	TextWindowFree(state);
end;

begin
	{ Force the external-file route. The editor's '*' prefix makes this choice
	  in the untouched source; the missing resource file otherwise has the same
	  result but adds an unrelated failed-open call to this focused probe. }
	ResourceDataHeader.EntryCount := -1;
	Assign(outputFile, 'TWFILE.OUT');
	Rewrite(outputFile, 1);
	Capture(0, '*TW0.HLP');
	Capture(1, '*TW1.HLP');
	Capture(2, '*TW2.HLP');
	Capture(3, '*TW3.HLP');
	Capture(4, '*TW4.HLP');
	Capture(5, '*TW5.HLP');
	Capture(6, 'TW0');
	Capture(7, '*TW8.HLP');
	Capture(8, '*TW9.HLP');
	Capture(9, 'tw1');
	Close(outputFile);
end.
