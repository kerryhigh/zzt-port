program WorldCreateEditorDefaultsProbe;
uses Crt, Video, GameVars, Game, Elements;
var
	outputFile: text;
	i: integer;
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
	PlayerDirX := 7;
	PlayerDirY := -3;
	for i := 0 to MAX_ELEMENT do begin
		World.EditorStatSettings[i].P1 := 91;
		World.EditorStatSettings[i].P2 := 92;
		World.EditorStatSettings[i].P3 := 93;
		World.EditorStatSettings[i].StepX := 94;
		World.EditorStatSettings[i].StepY := 95;
	end;
	WorldCreate;
	Assign(outputFile, 'WCDIR.OUT');
	Rewrite(outputFile);
	Write(outputFile, PlayerDirX, ' ', PlayerDirY);
	for i := 0 to MAX_ELEMENT do
		with World.EditorStatSettings[i] do
			Write(outputFile, ' ', P1, ' ', P2, ' ', P3, ' ', StepX, ' ', StepY);
	WriteLn(outputFile);
	Close(outputFile);
end.
