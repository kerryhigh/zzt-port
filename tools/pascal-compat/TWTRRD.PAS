program TextWindowTruncatedResourceRecordProbe;
uses Crt, TxtWind;

var
	dataFile, outputFile: file;
	state: TTextWindowState;
	captureBuffer: array[0..15] of byte;
	captureLength: integer;
	value, ioError, lineLength, firstByte, secondByte: integer;
	b: byte;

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
	b := Ord('A');
	BlockWrite(dataFile, b, 1);
	b := Ord('B');
	BlockWrite(dataFile, b, 1);
	Close(dataFile);

	TextWindowOpenFile('trunc.hlp', state);
	ioError := IOResult;
	lineLength := 0;
	firstByte := 0;
	secondByte := 0;
	if state.LineCount > 0 then begin
		lineLength := Length(state.Lines[1]^);
		if lineLength > 0 then firstByte := Ord(state.Lines[1]^[1]);
		if lineLength > 1 then secondByte := Ord(state.Lines[1]^[2]);
	end;

	captureLength := 0;
	CaptureWord(state.LineCount);
	CaptureWord(ResourceDataHeader.EntryCount);
	CaptureWord(ioError);
	CaptureByte(lineLength and $FF);
	CaptureByte(firstByte and $FF);
	CaptureByte(secondByte and $FF);
	Assign(outputFile, 'TWTRRD.OUT');
	Rewrite(outputFile, 1);
	BlockWrite(outputFile, captureBuffer, captureLength);
	Close(outputFile);
	TextWindowFree(state);
end.
