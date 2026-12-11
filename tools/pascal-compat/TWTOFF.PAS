program TextWindowOffsetPastEofProbe;
uses Crt, TxtWind;

var
	dataFile, outputFile: file;
	state: TTextWindowState;
	captureBuffer: array[0..15] of byte;
	captureLength: integer;
	ioError: integer;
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
	ResourceDataHeader.FileOffset[1] := SizeOf(ResourceDataHeader) + 16;

	Assign(dataFile, 'ZZT.DAT');
	Rewrite(dataFile, 1);
	BlockWrite(dataFile, ResourceDataHeader, SizeOf(ResourceDataHeader));
	Close(dataFile);

	TextWindowOpenFile('trunc.hlp', state);
	ioError := IOResult;
	captureLength := 0;
	if state.LineCount > 0 then b := 1 else b := 0;
	CaptureByte(b);
	CaptureWord(state.LineCount);
	CaptureWord(ResourceDataHeader.EntryCount);
	CaptureWord(ioError);
	Assign(outputFile, 'TWTOFF.OUT');
	Rewrite(outputFile, 1);
	BlockWrite(outputFile, captureBuffer, captureLength);
	Close(outputFile);
	TextWindowFree(state);
end.
