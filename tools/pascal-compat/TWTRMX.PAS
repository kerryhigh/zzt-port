program TextWindowTruncatedResourceRecordMatrixProbe;
uses Crt, TxtWind;

var
	dataFile, outputFile: file;
	state: TTextWindowState;
	captureBuffer: array[0..63] of byte;
	captureLength: integer;
	available, i, ioError, lineLength: integer;
	b: byte;
	payload: array[1..5] of char;

procedure CaptureByte(item: byte);
begin
	captureBuffer[captureLength] := item;
	Inc(captureLength);
end;

procedure CaptureWord(item: integer);
begin
	CaptureByte(item and $FF);
	CaptureByte((item shr 8) and $FF);
end;

begin
	payload[1] := 'A';
	payload[2] := 'B';
	payload[3] := 'C';
	payload[4] := 'D';
	payload[5] := 'E';
	captureLength := 0;
	for available := 0 to 4 do begin
		ResourceDataFileName := 'ZZT.DAT';
		FillChar(ResourceDataHeader, SizeOf(ResourceDataHeader), 0);
		ResourceDataHeader.EntryCount := 1;
		ResourceDataHeader.Name[1] := 'TRUNC.HLP';
		ResourceDataHeader.FileOffset[1] := SizeOf(ResourceDataHeader);

		Assign(dataFile, 'ZZT.DAT');
		Rewrite(dataFile, 1);
		BlockWrite(dataFile, ResourceDataHeader, SizeOf(ResourceDataHeader));
		b := 5;
		BlockWrite(dataFile, b, 1);
		for i := 1 to available do begin
			b := Ord(payload[i]);
			BlockWrite(dataFile, b, 1);
		end;
		Close(dataFile);

		TextWindowOpenFile('trunc.hlp', state);
		ioError := IOResult;
		lineLength := 0;
		if state.LineCount > 0 then
			lineLength := Length(state.Lines[1]^);

		CaptureByte(available);
		CaptureWord(state.LineCount);
		CaptureWord(ResourceDataHeader.EntryCount);
		CaptureWord(ioError);
		CaptureByte(lineLength and $FF);
		for i := 1 to available do
			CaptureByte(Ord(state.Lines[1]^[i]));
		TextWindowFree(state);
	end;

	Assign(outputFile, 'TWTRMX.OUT');
	Rewrite(outputFile, 1);
	BlockWrite(outputFile, captureBuffer, captureLength);
	Close(outputFile);
end.
