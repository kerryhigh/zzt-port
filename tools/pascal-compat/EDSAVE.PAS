program EditorAskSaveChangedProbe;
uses Crt, Video, GameVars, Game, Editor;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	mode, i, fileNameLength: integer;
begin
	VideoWriteText := QuietWrite;
	New(IoTmpBuf);
	RandSeed := 0;
	GenerateTransitionTable;
	WorldCreate;
	BoardCreate;
	World.BoardCount := 1;
	World.Info.CurrentBoard := 0;
	Assign(output, 'EDSAVE.OUT');
	Rewrite(output);
	for mode := 0 to 4 do begin
		EditorSaveProbeMode := mode;
		EditorSaveProbePromptCalls := 0;
		EditorSaveProbeSaveCalls := 0;
		World.Info.Name := 'ABCDEFGHIJKLMNOPQRST';
		LoadedGameFileName := 'ORIGINAL';
		EditorLoop;
		fileNameLength := Length(LoadedGameFileName);
		Write(output, mode, ' ', EditorSaveProbePromptCalls, ' ',
			EditorSaveProbeSaveCalls, ' ', Length(World.Info.Name));
		for i := 1 to 20 do
			Write(output, ' ', Ord(World.Info.Name[i]));
		Write(output, ' ', fileNameLength);
		for i := 1 to 8 do begin
			if i <= fileNameLength then
				Write(output, ' ', Ord(LoadedGameFileName[i]))
			else
				Write(output, ' 0');
		end;
		WriteLn(output);
	end;
	Close(output);
end.
