program WorldCreateForceDarknessProbe;
uses Crt, Video, GameVars, Game, Elements;
var
	outputFile: text;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	ForceDarknessOff := true;
	WorldCreate;
	Assign(outputFile, 'WCFORCE.OUT');
	Rewrite(outputFile);
	WriteLn(outputFile, Ord(ForceDarknessOff));
	Close(outputFile);
end.
