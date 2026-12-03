program TextWindowSaveFileProbe;
{$I-}
uses Crt, TxtWind;

var
	outputFile: file;
	savedFile: file;
	state: TTextWindowState;
	captureBuffer: array[0..1023] of byte;
	captureLength, fileLength, bytesRead, ioError: integer;
	i: integer;

procedure Capture(caseId: integer; filename: TTextWindowLine);
begin
	TextWindowInitState(state);
	case caseId of
		1: TextWindowAppend(state, 'A');
		2: begin
			TextWindowAppend(state, '');
			TextWindowAppend(state, 'B');
		end;
		3: TextWindowAppend(state, #$80 + #0 + #$FF);
		4: TextWindowAppend(state, 'XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX');
		5: TextWindowAppend(state, 'A' + #13 + #10 + 'B');
	end;

	{ The probe invokes the untouched Pascal save routine, then reads the
	  resulting file as bytes so the platform-independent writer can be
	  compared without text-mode translation. }
	TextWindowSaveFile(filename, state);
	Assign(savedFile, filename);
	Reset(savedFile, 1);
	ioError := IOResult;
	fileLength := 0;
	captureBuffer[0] := caseId;
	if ioError = 0 then captureBuffer[1] := 1 else captureBuffer[1] := 0;
	if ioError = 0 then fileLength := FileSize(savedFile);
	captureBuffer[2] := fileLength and $FF;
	captureBuffer[3] := (fileLength shr 8) and $FF;
	captureLength := 4 + fileLength;
	if ioError = 0 then begin
		if fileLength > 0 then begin
		BlockRead(savedFile, captureBuffer[4], fileLength, bytesRead);
		if bytesRead <> fileLength then captureBuffer[1] := 0;
		end;
		Close(savedFile);
	end;
	BlockWrite(outputFile, captureBuffer, captureLength);
	TextWindowFree(state);
end;

begin
	Assign(outputFile, 'TWSAVF.OUT');
	Rewrite(outputFile, 1);
	for i := 0 to 5 do
		Capture(i, 'TWSAV' + Chr(Ord('0') + i) + '.HLP');
	Capture(6, 'NOPE\EMPTY.HLP');
	Close(outputFile);
end.
