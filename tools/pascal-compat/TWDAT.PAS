program TextWindowResourceDataProbe;
uses Crt, TxtWind;

var
	dataFile, outputFile: file;
	state: TTextWindowState;
	resourceLine: TTextWindowLine;
	captureBuffer: array[0..4095] of byte;
	captureLength: integer;
	i, j: integer;

procedure CaptureByte(value: byte);
begin
	captureBuffer[captureLength] := value;
	Inc(captureLength);
end;

procedure WriteResourceLine(value: TTextWindowLine);
begin
	BlockWrite(dataFile, value, Length(value) + 1);
end;

procedure CaptureResource(filename: TTextWindowLine);
begin
	TextWindowOpenFile(filename, state);
	captureLength := 0;
	CaptureByte(0);
	CaptureByte(state.LineCount and $FF);
	CaptureByte((state.LineCount shr 8) and $FF);
	CaptureByte(ResourceDataHeader.EntryCount and $FF);
	CaptureByte((ResourceDataHeader.EntryCount shr 8) and $FF);
	for i := 1 to state.LineCount do begin
		CaptureByte(Length(state.Lines[i]^));
		for j := 1 to Length(state.Lines[i]^) do
			CaptureByte(Ord(state.Lines[i]^[j]));
	end;
	BlockWrite(outputFile, captureBuffer, captureLength);
	TextWindowFree(state);
end;

begin
	ResourceDataFileName := 'ZZT.DAT';
	FillChar(ResourceDataHeader, SizeOf(ResourceDataHeader), 0);
	ResourceDataHeader.EntryCount := 2;
	ResourceDataHeader.Name[1] := 'RESOURCE.HLP';
	ResourceDataHeader.FileOffset[1] := SizeOf(ResourceDataHeader);
	ResourceDataHeader.Name[2] := 'RESOURCE.HLP';
	ResourceDataHeader.FileOffset[2] := SizeOf(ResourceDataHeader) + 14;
	Assign(dataFile, ResourceDataFileName);
	Rewrite(dataFile, 1);
	BlockWrite(dataFile, ResourceDataHeader, SizeOf(ResourceDataHeader));
	resourceLine := 'FIRST';
	WriteResourceLine(resourceLine);
	resourceLine := '';
	WriteResourceLine(resourceLine);
	resourceLine := 'LAST';
	WriteResourceLine(resourceLine);
	resourceLine := '@';
	WriteResourceLine(resourceLine);
	resourceLine := 'SECOND';
	WriteResourceLine(resourceLine);
	resourceLine := '';
	WriteResourceLine(resourceLine);
	resourceLine := '@';
	WriteResourceLine(resourceLine);
	Close(dataFile);

	ResourceDataHeader.EntryCount := 0;
	Assign(outputFile, 'TWDAT.OUT');
	Rewrite(outputFile, 1);
	CaptureResource('resource.hlp');
	Close(outputFile);
end.
