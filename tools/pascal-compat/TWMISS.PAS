program TextWindowMissingFileProbe;
uses Crt, TxtWind;

var
	outputFile: file;
	state: TTextWindowState;
	capture: array[0..3] of byte;
	ioError: integer;

begin
	ResourceDataHeader.EntryCount := -1;
	Assign(outputFile, 'TWMISS.OUT');
	Rewrite(outputFile, 1);
	TextWindowOpenFile('*TWMISS.HLP', state);
	ioError := IOResult;
	capture[0] := state.LineCount and $FF;
	capture[1] := (state.LineCount shr 8) and $FF;
	capture[2] := ioError and $FF;
	capture[3] := (ioError shr 8) and $FF;
	BlockWrite(outputFile, capture, SizeOf(capture));
	Close(outputFile);
	TextWindowFree(state);
end.
