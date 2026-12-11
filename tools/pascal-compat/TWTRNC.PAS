program TextWindowTruncatedResourceHeaderProbe;
uses Crt, TxtWind;

var
	dataFile, externalFile, outputFile: file;
	state: TTextWindowState;
	captureBuffer: array[0..511] of byte;
	captureLength: integer;
	value, ioError: integer;
	i, j: integer;
	b: byte;
	externalText: string[8];

procedure CaptureByte(item: byte);
begin
	captureBuffer[captureLength] := item;
	Inc(captureLength);
end;

begin
	ResourceDataFileName := 'ZZT.DAT';
	FillChar(ResourceDataHeader, SizeOf(ResourceDataHeader), 0);
	ResourceDataHeader.EntryCount := 0;

	Assign(dataFile, 'ZZT.DAT');
	Rewrite(dataFile, 1);
	b := 1;
	BlockWrite(dataFile, b, 1);
	Close(dataFile);

	Assign(externalFile, 'TRUNC.HLP');
	Rewrite(externalFile, 1);
	externalText := 'EXTERNAL';
	for i := 1 to 8 do begin
		value := Ord(externalText[i]);
		b := value;
		BlockWrite(externalFile, b, 1);
	end;
	Close(externalFile);

	TextWindowOpenFile('trunc.hlp', state);
	ioError := IOResult;
	captureLength := 0;
	CaptureByte(state.LineCount and $FF);
	CaptureByte((state.LineCount shr 8) and $FF);
	CaptureByte(ResourceDataHeader.EntryCount and $FF);
	CaptureByte((ResourceDataHeader.EntryCount shr 8) and $FF);
	CaptureByte(ioError and $FF);
	CaptureByte((ioError shr 8) and $FF);
	for i := 1 to state.LineCount do begin
		CaptureByte(Length(state.Lines[i]^) and $FF);
		for j := 1 to Length(state.Lines[i]^) do
			CaptureByte(Ord(state.Lines[i]^[j]));
	end;

	Assign(outputFile, 'TWTRNC.OUT');
	Rewrite(outputFile, 1);
	BlockWrite(outputFile, captureBuffer, captureLength);
	Close(outputFile);
	TextWindowFree(state);
end.
